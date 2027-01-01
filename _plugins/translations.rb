# frozen_string_literal: true

module SpikerEdition
  module Translations
    # The German document owns the evidence and plate metadata. The English
    # file supplies only the translated prose, headings and caption.
    SHARED = %w[layout image thumb tags author plate_id source_canvases
                printed_pages plate_canvas source_range subjects contributor
                artist engraver engraving_director printer].freeze

    def self.pair(german, english)
      urls = { "de_url" => german.url, "en_url" => english.url }
      german.data.update(urls).update("en_title" => english.data.fetch("title"))
      english.data.update(urls).update("lang" => "en")
    end

    def self.prepare(site, originals, entities, registers)
      sources = originals.to_h { |doc| ["/en#{doc.url}", doc] }
      site.collections.fetch("translations").docs.each do |english|
        german = sources.delete(english.url) or raise "No unique German source for #{english.path}"
        check_translation(german, english)
        english.data.update(german.data.slice(*SHARED))
        english.data["de_title"] = german.data.fetch("title")
        english.data["de_subtitle"] = german.data["subtitle"]
        pair(german, english)
      end
      raise "Missing translations: #{sources.keys.join(', ')}" unless sources.empty?

      entries = {}
      lists = registers.fetch("de").to_h { |list| [list.data.fetch("register"), list] }
      registers.fetch("en").each do |list|
        original = lists.delete(list.data.fetch("register")) or raise "No unique German source for #{list.path}"
        check_translation(original, list)
        collect_entries(list, entries)
      end
      raise "Missing translated registers: #{lists.keys.join(', ')}" unless lists.empty?

      # Derive the parallel pages from the same authority records, so an
      # identifier, attribution or biographical date is maintained only once.
      entities.to_h do |key, german|
        page = Jekyll::PageWithoutAFile.new(site, site.source, "en/entities/#{key}", "index.md")
        title = german.data["title_en"] || german.data["title"]
        page.content = german.data.fetch("description_en", "")
        if german.data["register"]
          entry = entries.fetch(key) { raise "Missing translated subscriber #{key}" }
          title = german.data["title_en"] || entry
        end
        page.data.update(german.data).update("layout" => "entity", "title" => title,
                                             "permalink" => "/en#{german.url}")
        pair(german, page)
        site.pages << page
        [key, page]
      end
    end

    def self.check_translation(german, english)
      %w[title subtitle plate_caption source_heading].each do |field|
        next unless german.data[field] && english.data[field].to_s.strip.empty?
        raise "Missing #{field} in #{english.path}"
      end
      original = german.content.scan(/^\[\^([^\]]+)\]:/).flatten
      translated = english.content.scan(/^\[\^([^\]]+)\]: (.*)$/)
      translated.each do |key, text|
        if original.delete(key)
          next if text.start_with?("**Original note.** ")
        elsif text.start_with?("**Editor’s note.** ", "**Translator’s note.** ")
          next
        end
        raise "Unlabelled or unmatched footnote #{key} in #{english.path}"
      end
      raise "Missing footnotes #{original.join(', ')} in #{english.path}" unless original.empty?
    end

    # A subscriber's printed designation can span several links, with the
    # occupation and place printed outside them. Keep the whole entry together.
    def self.collect_entries(doc, entries)
      doc.content.each_line do |line|
        next unless line.start_with?("- ")
        keys = line.scan(LINK).map(&:first).uniq.grep(/\Asubscribent-/)
        entry = line.sub(/\A- (?:– )?/, "").gsub(LINK, '\2')
                    .gsub(/\[\^[^\]]+\]/, "").delete("*").strip
        keys.each { |key| entries[key] = entry }
      end
    end
  end
end
