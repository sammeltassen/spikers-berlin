require "cgi"

module SpikerEdition
  LINK = /\[\[([a-z0-9-]+)(?:\|([^\[\]\n]+))?\]\]/

  class Index < Jekyll::Generator
    def generate(site)
      entities = site.collections.fetch("entities").docs
      index = entities.each_with_object({}) { |entity, result| result[entity.basename_without_ext] = entity }
      site.config["edition_entities"] = index
      entities.each { |entity| entity.data["mentions"] = [] }
      (site.posts.docs + site.pages + entities).each do |page|
        next unless page.data["source_canvases"] || page.data["entity_type"]
        relations = page.data.values_at("contributor", "artist", "engraver", "engraving_director", "printer",
                                        "original_architect", "located_in", "commissioned_by", "refers_to")
        targets = [page.content, *page.data["subjects"], *relations].compact
        targets.join("\n").scan(LINK).map(&:first).uniq.each do |key|
          entity = index.fetch(key) { raise "Unknown wikilink [[#{key}]] in #{page.path}" }
          entity.data["mentions"] << { "title" => page.data["title"], "url" => page.url }
        end
      end
    end
  end

  def self.expand(input, site)
    input.gsub(LINK) do
      entity = site.config.fetch("edition_entities").fetch(Regexp.last_match(1))
      label = Regexp.last_match(2) || entity.data.fetch("title")
      href = CGI.escapeHTML("#{site.baseurl}#{entity.url}")
      %(<a href="#{href}">#{CGI.escapeHTML(label)}</a>)
    end
  end

  module Filters
    def edition_links(input)
      SpikerEdition.expand(input, @context.registers[:site])
    end
  end
end

Liquid::Template.register_filter(SpikerEdition::Filters)
Jekyll::Hooks.register [:pages, :documents], :pre_render do |page|
  if page.data["source_canvases"] || page.data["entity_type"]
    page.content = SpikerEdition.expand(page.content, page.site)
  end
end
