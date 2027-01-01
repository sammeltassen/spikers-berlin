require "cgi"

module SpikerEdition
  LINK = /\[\[([a-z0-9-]+)(?:\|([^\[\]\n]+))?\]\]/

  class Index < Jekyll::Generator
    def generate(site)
      entities = site.collections.fetch("entities").docs
      index = entities.each_with_object({}) { |entity, result| result[entity.basename_without_ext] = entity }
      originals = site.posts.docs
      registers = site.collections.fetch("registers").docs.group_by { |doc| doc.data.fetch("lang") }
      registers.each do |lang, lists|
        lists.each do |list|
          list.data["source_url"] = "/sources/#{'?lang=de' if lang == 'de'}#register-#{list.data.fetch('register')}"
        end
      end
      english = Translations.prepare(site, originals, index, registers)
      site.config["edition_entities"] = { "de" => index, "en" => english }
      index.each_key do |key|
        index[key].data["source_url"] = "/sources/?lang=de#source-#{key}"
        english[key].data["source_url"] = "/sources/#source-#{key}"
      end
      about = site.pages.select { |page| page.url == "/about/" }
      backlink(originals + registers.fetch("de") + about, index)
      backlink(site.collections.fetch("translations").docs + registers.fetch("en") + about, english)
      Guide.prepare(site, index, english, registers)
    end

    def backlink(documents, index)
      index.each_value { |entity| entity.data["mentions"] = [] }
      (documents + index.values).each do |page|
        relations = page.data.values_at("contributor", "artist", "engraver", "engraving_director", "printer",
                                        "original_architect", "located_in", "commissioned_by", "refers_to")
        targets = [page.content, page.data["plate_caption"], *page.data["subjects"], *relations].compact
        targets.join("\n").scan(LINK).map(&:first).uniq.each do |key|
          entity = index.fetch(key) { raise "Unknown wikilink [[#{key}]] in #{page.path}" }
          url = page.data["source_url"] || page.url
          if page.data["plate_id"] && entity.data["entity_type"] == "Literatur"
            url = "#{url}#cite-#{key}"
          end
          entity.data["mentions"] << { "title" => page.data["title"], "url" => url }
        end
      end
    end
  end

  def self.expand(input, site, lang, citations: false)
    cited = {}
    input.gsub(LINK) do
      key = Regexp.last_match(1)
      entity = site.config.fetch("edition_entities").fetch(lang).fetch(key)
      label = Regexp.last_match(2) || entity.data.fetch("title")
      href = CGI.escapeHTML("#{site.baseurl}#{entity.data.fetch('source_url')}")
      # Point the bibliography back to the first citation, including those in footnotes.
      if citations && entity.data["entity_type"] == "Literatur" && !cited[key]
        anchor = %( id="cite-#{key}")
        cited[key] = true
      end
      %(<a#{anchor} href="#{href}">#{CGI.escapeHTML(label)}</a>)
    end
  end

  module Filters
    def guide_outline(html)
      html.scan(/<h[234] id="([^"]+)">(.*?)<\/h[234]>/m).map do |id, title|
        %(<a href="##{id}">#{title.gsub(/<[^>]*>/, "")}</a>)
      end.join("\n")
    end

    def edition_links(input, language = nil)
      lang = language || @context.registers[:page]["lang"]
      SpikerEdition.expand(input, @context.registers[:site], lang)
    end
  end
end

Liquid::Template.register_filter(SpikerEdition::Filters)
Jekyll::Hooks.register [:pages, :documents], :pre_render do |page|
  if page.data["source_canvases"] || %w[/about/ /essay/].include?(page.url)
    page.content = page.content.gsub(%r{\]\(/(?!/)}, "](#{page.site.baseurl}/")
  end
  if page.data["plate_id"] || page.url == "/about/"
    page.content = SpikerEdition.expand(page.content, page.site, page.data["lang"], citations: page.data["plate_id"])
  end
end
