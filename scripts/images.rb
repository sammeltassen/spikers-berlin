# frozen_string_literal: true

# Rebuild the static images from the local SBB masters with ImageMagick 7.
require "fileutils"
require "tmpdir"
require "yaml"

def thumbnail_crop(width, height, position)
  # Take the largest 3:2 rectangle from the upright engraving, without stretching it.
  abort "Invalid thumb_y: #{position}" unless (0..100).cover?(position)
  unit = [width / 3, height / 2].min
  x = (width - 3 * unit) / 2
  y = ((height - 2 * unit) * position / 100.0).round
  "#{3 * unit}x#{2 * unit}+#{x}+#{y}"
end

def render_thumbnail(source, output)
  # Measure the actual crop at gallery scale so fine hatching doesn't dominate
  # the contrast estimate. ImageMagick reports these values on a 0–1 scale.
  stats = "%[fx:mean.r] %[fx:mean.g] %[fx:mean.b] %[fx:standard_deviation]"
  values = IO.popen(["magick", source, "-resize", "180x120", "-format", stats, "info:"], &:read)
  abort "Cannot measure #{source}" unless $?.success?
  rgb = values.split.map { |value| Float(value) }
  contrast = rgb.pop
  weights = [0.299, 0.587, 0.114]
  mean = rgb.zip(weights).sum { |channel, weight| channel * weight }

  # Partially match midtones, contrast and the typical warm tint of the set.
  # Limit the correction so a dark interior still reads differently from a sky.
  midtone = mean + 0.65 * (0.54 - mean)
  gain = (0.32 + 0.68 * 0.16 / contrast).clamp(0.9, 1.55)
  saturation = (0.2 + 0.8 * 0.058 / (rgb.max - rgb.min)).clamp(0.52, 1.3)
  tint = [0.013, 0.002, -0.045]

  # Apply the levels to luma and saturation to colour differences in one pass
  # in the scan's RGB profile. The last column holds the channel offsets.
  matrix = rgb.each_index.map do |i|
    row = weights.map { |weight| weight * (gain - saturation) }
    row[i] += saturation
    correction = 0.6 * (tint[i] - saturation * (rgb[i] - mean))
    row + [0, 0, midtone - gain * mean + correction]
  end
  matrix.concat([[0, 0, 0, 1, 0, 0], [0, 0, 0, 0, 1, 0], [0, 0, 0, 0, 0, 1]])
  unless system("magick", source, "-color-matrix", matrix.flatten.join(" "), "-quality", "86", output)
    abort "Failed to make #{output}"
  end
end

def render_sheet(sheet, images, thumbs_only)
  id = sheet.fetch("id")
  leaf = id == "00" ? "Titelblatt" : "Seite #{id.to_i}"
  master = "_source_data/JPG/SBB_IIIC_Kart_Y 44237_#{leaf} (400,00 dpi).jpg"
  abort "Missing #{master}" unless File.file?(master)
  size = IO.popen(["magick", "identify", "-ping", "-format", "%w %h", master], &:read)
  abort "Unexpected dimensions for #{master}" unless size.split.map(&:to_i) == sheet.values_at("width", "height")

  # Preserve the original JPEG and its colour profile. Only the smaller files
  # are re-encoded. Decode once per sheet and keep the ICC profile on previews.
  args = ["magick", "-respect-parentheses", master, "+profile", "!icc,*"]
  unless thumbs_only
    FileUtils.cp(master, "#{images}/sheets/#{id}.jpg")
    args.concat ["(", "+clone", "-thumbnail", "320x", "-quality", "85",
                 "-write", "#{images}/sheet-thumbs/#{id}.jpg", "+delete", ")"]
  end
  sheet.fetch("plates").each do |plate, view|
    x, y, w, h = view.fetch("region")
    # Allow for the corners when levelling the engraving before the final crop.
    skew = view.fetch("skew")
    pad = ([w, h].max * Math.sin(skew.abs * Math::PI / 180) / 2).ceil + 2
    args.concat ["(", "+clone", "-crop", "#{w + 2 * pad}x#{h + 2 * pad}+#{x - pad}+#{y - pad}", "+repage",
                 "-rotate", (-skew).to_s, "+repage", "-gravity", "center", "-crop", "#{w}x#{h}+0+0", "+repage"]
    if sheet["turn"] == "right"
      args.concat ["-rotate", "90", "+repage"]
      w, h = h, w
    end
    unless thumbs_only
      args.concat ["(", "+clone", "-resize", "1600x1600>", "-quality", "90",
                   "-write", "#{images}/spiker/#{plate}.jpg", "+delete", ")"]
    end
    # Keep a lossless intermediate for measurement and encode the JPEG once.
    crop = thumbnail_crop(w, h, view.fetch("thumb_y", 50))
    args.concat ["-gravity", "NorthWest", "-crop", crop, "+repage", "-resize", "720x480",
                 "-depth", "16", "-compress", "None", "-write", "#{images}/#{plate}.miff", "+delete", ")"]
  end
  abort "Failed to make previews for #{leaf}" unless system(*args, "null:")
  sheet.fetch("plates").each_key do |plate|
    intermediate = "#{images}/#{plate}.miff"
    render_thumbnail(intermediate, "#{images}/spiker-thumbs/#{plate}.jpg")
    File.unlink(intermediate)
  end
  puts leaf
end

Dir.chdir(File.expand_path("..", __dir__))
sheets = YAML.safe_load_file("_data/sheets.yml")
thumbs_only = ARGV.delete("--thumbs")
unknown = ARGV - sheets.map { |sheet| sheet.fetch("id") }
abort "Unknown sheet numbers: #{unknown.join(', ')} (use 00 to 52)" unless unknown.empty?
abort "Missing local SBB masters in _source_data/JPG" unless Dir.exist?("_source_data/JPG")

# Jekyll's watcher can pick up an incomplete JPEG during a long export.
# Render outside its input tree and move only finished files into place.
Dir.mktmpdir("previews-", "_source_data") do |tmp|
  %w[sheets sheet-thumbs spiker spiker-thumbs].each { |dir| FileUtils.mkdir_p("#{tmp}/#{dir}") }
  sheets.each do |sheet|
    render_sheet(sheet, tmp, thumbs_only) if ARGV.empty? || ARGV.include?(sheet.fetch("id"))
  end
  Dir.glob("*/*.jpg", base: tmp).each do |file|
    target = File.join("assets/images", file)
    FileUtils.mkdir_p(File.dirname(target))
    File.rename(File.join(tmp, file), target)
  end
end
