# frozen_string_literal: true

require "cgi"
require "fileutils"
require "json"
require "set"
require "uri"
require "yaml"

root = File.expand_path(ARGV.fetch(0, "_site"))
base = ENV.fetch("BASE_PATH", "").delete_suffix("/")
files = Dir.glob("**/*.html", base: root)
ids = {}
links = []
failures = []
files.each do |file|
  html = File.read(File.join(root, file))
  anchors = html.scan(/\sid="([^"]+)"/).flatten
  ids[file] = anchors.to_set
  failures << "#{file}: duplicate id" if anchors.size != ids[file].size
  failures << "#{file}: unexpanded wikilink" if html.match?(/\[\[[a-z\d-]+[|\]]/)
  html.scan(/\s(?:href|src|data-manifest)="([^"]+)"/).flatten.each do |href|
    next unless href.start_with?("#", "/") && !href.start_with?("//")
    path, fragment = CGI.unescapeHTML(href).split("#", 2)
    path = path.split("?").first.to_s
    if path.empty?
      target = file
    else
      unless path.start_with?("#{base}/")
        failures << "#{file}: outside Pages prefix: #{href}"
        next
      end
      target = URI::DEFAULT_PARSER.unescape(path.delete_prefix("#{base}/"))
      target += "index.html" if target.empty? || target.end_with?("/")
    end
    links << [file, target, fragment]
  end
end
links.each do |file, target, fragment|
  if !ids.key?(target) && !File.file?(File.join(root, target))
    failures << "#{file}: missing #{target}"
  elsif fragment && ids.key?(target) && !ids[target].include?(URI::DEFAULT_PARSER.unescape(fragment))
    failures << "#{file}: missing #{target}##{fragment}"
  end
end

plates = JSON.parse(File.read(File.join(root, "assets/views.json")))
keys = Dir["_entities/*.md"].map { |file| File.basename(file, ".md") }
abort "Incorrect plate index" unless plates.size == 105 && plates.map { |p| p.fetch("id") }.uniq.size == plates.size
areas = YAML.safe_load_file("_data/areas.yml")
unless areas.values.flatten.sort == plates.map { |plate| plate.fetch("id") }.sort
  failures << "Each plate must belong to exactly one historical area"
end
%w[edition en/edition registers].each do |section|
  failures << "Unexpected section: #{section}" if files.any? { |file| file.start_with?("#{section}/") }
end
essay = File.read(File.join(root, "essay/index.html"))
essay_notes = essay.scan(/role="doc-endnote"/).size
unless essay_notes.positive? && !essay.include?('class="se-note-label"') &&
       essay.scan(%r{class="footnote" rel="footnote" aria-label="Note (\d+)">\1</a>}).size == essay_notes
  failures << "Expected plain numbered footnotes in the essay"
end
about = File.read(File.join(root, "about/index.html"))
unless ids.fetch("about/index.html").include?("edition") && %w[engraved printed].all? { |page| about.include?(%Q(src="#{base}/assets/images/title-pages/#{page}.jpg")) }
  failures << "Missing title pages on About"
end

manifest = "/assets/images/sheets/manifest.json"
canvases = JSON.parse(File.read(File.join(root, manifest))).fetch("items")
sheets = YAML.safe_load_file("_data/sheets.yml")
abort "Incorrect sheet count" unless sheets.size == 53 && canvases.size == sheets.size
Dir["assets/images/{sheets,sheet-thumbs,spiker,spiker-thumbs}/*.jpg"].each do |file|
  copy = File.join(root, file)
  failures << "Missing or stale image: #{file}" unless File.file?(copy) && FileUtils.compare_file(file, copy)
end
sheets.each_with_index do |sheet, index|
  id = format("%02d", index)
  abort "Sheet #{id} out of order" unless sheet.fetch("id") == id
  canvas = canvases.fetch(index)
  image = canvas.dig("items", 0, "items", 0, "body")
  thumbnail = canvas.fetch("thumbnail").first
  size = sheet.values_at("width", "height")
  unless canvas.values_at("width", "height") == size && image.values_at("width", "height") == size
    failures << "Incorrect dimensions for sheet #{id}"
  end
  { "sheets" => image, "sheet-thumbs" => thumbnail }.each do |dir, asset|
    path = "/assets/images/#{dir}/#{id}.jpg"
    failures << "Incorrect or missing #{path}" unless URI(asset.fetch("id")).path == base + path && File.file?(File.join(root, path))
  end
end

plates.each_with_index do |plate, index|
  id = plate.fetch("id")
  area = plate.fetch("facets").fetch("area")
  failures << "Incorrect area for #{id}" unless area.size == 1 && areas.fetch(area.first).include?(id)
  failures << "Incorrect thumbnail for #{id}" unless plate.fetch("thumb") == "/assets/images/spiker-thumbs/#{id}.jpg"
  number = id[0, 2].to_i
  sheet = sheets.fetch(number)
  x, y, w, h = sheet.fetch("plates").fetch(id).fetch("region")
  unless x >= 0 && y >= 0 && w > 0 && h > 0 && x + w <= sheet["width"] && y + h <= sheet["height"]
    failures << "Region outside sheet for #{id}"
  end
  if number.positive? && (y + h / 2 < sheet["height"] / 2) != id.end_with?("a")
    failures << "Wrong half of sheet for #{id}"
  end
  unless plate.fetch("url") == "/en/#{id}/" && plate.fetch("url_de") == "/#{id}/"
    failures << "Incorrect English or German URL for #{id}"
  end
  original = Dir["_posts/*-#{id}.md"].fetch(0)
  german_title = YAML.safe_load_file(original).values_at("title", "subtitle").compact.map { |s| CGI.escapeHTML(s) }.join("<br>")
  # Verify the rendered links independently against the public catalogue.
  nearby = plates.each_index.reject { |i| i == index }.sort_by { |i| [(i - index).abs, i] }
  same_subject = nearby.select { |i| plates[i].dig("facets", "subject").intersect?(plate.dig("facets", "subject")) }
  same_type = nearby.select { |i| plates[i].dig("facets", "type").intersect?(plate.dig("facets", "type")) }
  same_area = nearby.select { |i| plates[i].dig("facets", "area") == area }
  ranked = same_subject | (same_type & same_area) | same_type | same_area
  related = plates.values_at(*ranked.first(3))
  %w[url url_de].each do |key|
    path = File.join(root, plate.fetch(key), "index.html")
    html = File.read(path)
    failures << "#{path}: missing record controls" unless %w[se-reader se-record-tools data-se-viewer hreflang].all? { |s| html.include?(s) }
    lang = key == "url_de" ? "de" : "en"
    section = html[%r{<section id="related">(.*?)</section>}m, 1].to_s
    cards = section.scan(%r{<a href="([^"]+)"><img [^>]*src="([^"]+)"[^>]*>([^<]+)</a>})
    expected_cards = related.map do |view|
      [base + view.fetch(key), base + view.fetch("thumb"), CGI.escapeHTML(view.fetch(lang == "de" ? "title_de" : "title"))]
    end
    failures << "#{path}: incorrect related views" unless cards.size == 3 && cards == expected_cards
    unless html.include?(%Q(<a href="#{base}/en/#{id}/" hreflang="en")) &&
           html.include?(%Q(<a href="#{base}/#{id}/" hreflang="de")) &&
           html.include?(%Q(hreflang="#{lang}" aria-current="page"))
      failures << "#{path}: wrong language links"
    end
    source = lang == "de" ? original : "_translations/#{id}.md"
    title = CGI.escapeHTML(YAML.safe_load_file(source).fetch("title"))
    failures << "#{path}: incorrect plate title" unless html.include?("<h1>#{title}</h1>")
    notes = File.read(source).scan(/^\[\^([^\]]+)\]:/).flatten.map { |note| "fn:#{note}" }
    failures << "#{path}: incorrect footnotes" unless html.scan(/id="(fn:[^"]+)"/).flatten.sort == notes.sort
    language = key == "url_de" ? "&amp;lang=de" : ""
    back_link = %Q(href="#{base}/?view=list#{language}#plate-#{id}">All plates</a>)
    failures << "#{path}: wrong return link" unless html.include?(back_link)
    metadata = html[%r{<table class="se-metadata" aria-labelledby="evidence-heading">(.*?)</table>}m, 1].to_s
    titles = metadata.scan(%r{<th scope="row">German title</th>\s*<td lang="de">(.*?)</td>}m).flatten
    failures << "#{path}: incorrect German title in plate information" unless titles == (lang == "en" ? [german_title] : [])
    failures << "#{path}: missing plate number" unless metadata.include?("<td>#{id}</td>") &&
      !html.match?(%r{<header id="heading">\s*<p class="label">})
    filters = metadata.scan(%r{href="([^"]+)" aria-describedby="([^"]+)">[^<]+</a><span id="\2" role="tooltip">([^<]+)</span>})
    expected = plate.fetch("facets").except("type").flat_map { |name, values| values.map { |value| [name, value] } }
    linked = filters.map do |href, _, tip|
      uri = URI.parse(CGI.unescapeHTML(href))
      query = URI.decode_www_form(uri.query).to_h
      failures << "#{path}: wrong catalogue language" unless query.delete("lang") == (key == "url_de" ? "de" : nil)
      field, value = query.first
      count = plates.count { |record| record.dig("facets", field)&.include?(value) }
      failures << "#{path}: invalid search link #{href}" unless uri.path == "#{base}/" && query.size == 1 &&
        count.positive? && tip.match?(/\b#{count} (?:plate|Bl)/)
      [field, value]
    end
    failures << "#{path}: wrong plate filters" unless linked.sort == expected.sort && !linked.empty?
    head = html.partition("</head>").first
    preview = "#{base}/assets/images/spiker/#{id}.jpg"
    images = head.scan(/<meta (?:property="og:image"|name="twitter:image") content="([^"]+)"/).flatten
    title = CGI.escapeHTML(plate.fetch(lang == "de" ? "title_de" : "title"))
    failures << "#{path}: wrong social preview" unless images.size == 2 && images.uniq.one? &&
      URI.parse(images.first).path == preview && head.include?(%Q(property="og:title" content="#{title}")) &&
      head.include?(%Q(name="twitter:title" content="#{title}")) &&
      head.scan(/(?:og|twitter):image:alt" content="[^"]+"/).size == 2 && !head.include?("[[")
    failures << "#{path}: missing preview" unless html.include?(%Q(<img src="#{base}/assets/images/spiker/#{id}.jpg"))
    viewer = html[/<a [^>]*data-se-viewer=[^>]*>/].to_s.scan(/([\w-]+)="([^"]*)"/).to_h
    unless viewer["href"] == "#{base}/assets/images/sheets/#{sheet['id']}.jpg" &&
           viewer["data-manifest"] == base + manifest && viewer["data-scan"] == (number + 1).to_s &&
           viewer["data-region"] == [x, y, w, h].join(",") && viewer["data-turn"] == sheet["turn"]
      failures << "#{path}: wrong sheet or focus for #{id}"
    end
  end
end
sources = ids.fetch("sources/index.html")
source_html = File.read(File.join(root, "sources/index.html"))
%w[css js].each do |ext|
  path = "assets/sammeltassen/sources.#{ext}"
  failures << "Check shared source #{ext}" unless source_html.scan("/#{path}").one? && File.file?(File.join(root, path))
end
literature = source_html[%r{<section class="source-group" id="literature">(.*?)</section>}m, 1].to_s
works = literature.scan(%r{<details class="source" id="source-([^"]+)">(.*?)</details>}m).to_h
cited = Set.new
plates.each do |plate|
  id = plate.fetch("id")
  citations = ["", "en/"].map do |prefix|
    page = "#{prefix}#{id}/index.html"
    ids.fetch(page).grep(/\Acite-/).sort.each do |anchor|
      key = anchor.delete_prefix("cite-")
      cited << key
      unless works.fetch(key, "").include?(%Q(href="#{base}/#{prefix}#{id}/##{anchor}"))
        failures << "Missing bibliography link back to #{page}##{anchor}"
      end
    end
  end
  failures << "Different cited works in the two texts of #{id}" unless citations.first == citations.last
end
failures << "Missing or uncited literature entries" if works.empty? || cited != works.keys.to_set
unless source_html.include?('class="se-viewer"') && source_html.include?('data-manifest="https://digital.zlb.de/viewer/api/v2/records/15818591/manifest/"')
  failures << "Missing viewer for the ZLB edition on Sources"
end
works.each do |key, html|
  record = YAML.safe_load_file("_entities/#{key}.md")
  failures << "Missing citation for #{key}" unless html.include?(CGI.escapeHTML(record.fetch("citation")))
  editions = Array(record["editions"])
  expected = editions.filter_map do |edition|
    url = CGI.escapeHTML(edition.fetch("url"))
    failures << "Missing library link for #{key}" unless html.include?(%Q(<a href="#{url}">))
    next unless (manifest = edition["manifest"])

    scan = edition["scan"]
    if scan && (!scan.is_a?(Integer) || scan < 1 || edition["collection"])
      failures << "Invalid opening scan for #{key}"
    end
    manifest = base + manifest if manifest.start_with?("/")
    [url, CGI.escapeHTML(manifest), scan&.to_s, !!edition["collection"]]
  end
  viewers = html.scan(/<a [^>]*data-se-viewer="[^"]+"[^>]*>/).map do |tag|
    attrs = tag.scan(/([\w-]+)="([^"]*)"/).to_h
    [*attrs.values_at("href", "data-manifest", "data-scan"), tag.include?("data-collection")]
  end
  failures << "Incorrect publication viewer links for #{key}" unless expected == viewers
end
weekly = JSON.parse(File.read(File.join(root, "iiif/wochenblatt.json")))
unless weekly.fetch("items").all? { |item| item.fetch("id").end_with?("_#{item.dig("label", "none", 0)}/manifest/") }
  failures << "Weekly collection volume labels do not match their ZLB records"
end

failures << "Unexpected printed-order block" if source_html.include?('class="register-text"')
branch = source_html[%r{<a href="#subscribers">Subscribers</a>\s*<ul>(.*?)</ul>}m, 1].to_s
(1..4).each do |n|
  key = "register-#{n}"
  failures << "Missing subscriber list #{n}" unless sources.include?(key) && branch.include?(%Q(href="##{key}"))
  list = YAML.safe_load_file("_registers/de/subscribenten-#{n}.md")
  expected = list.fetch("source_canvases").map { |url| url[%r{/pages/(\d+)/}, 1] }
  scan_links = source_html[%r{<h3 id="#{key}-text">List #{n}</h3>\s*<p class="reference-links register-scans">(.*?)</p>}m, 1]
  scans = scan_links.to_s.scan(%r{href="https://digital\.zlb\.de/viewer/image/15818591/(\d+)/">Scan \1</a>}).flatten
  failures << "Incorrect subscriber scans for list #{n}" unless scans == expected
end
keys.each do |key|
  failures << "Missing source #{key}" unless sources.include?("source-#{key}")
  ["", "en/"].each do |prefix|
    page = File.read(File.join(root, prefix, "entities", key, "index.html"))
    dest = "#{base}/sources/#{prefix.empty? ? '?lang=de' : ''}#source-#{key}"
    failures << "Missing redirect to #{dest}" unless page.include?(%Q(content="0;url=#{dest}"))
  end
end
%w[assets/pdf/15818591.pdf _data _source_data tools vendor .git].each do |file|
  failures << "Local file in build: #{file}" if File.exist?(File.join(root, file))
end
abort failures.uniq.take(20).join("\n") unless failures.empty?
puts "Checked #{plates.size} bilingual plates on #{sheets.size} sheets, #{keys.size} source entries and #{links.size} local links on #{files.size} pages."
