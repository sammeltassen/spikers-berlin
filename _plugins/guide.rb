# frozen_string_literal: true

module SpikerEdition
  module Guide
    GROUPS = {
      "literature" => ["Literature", %w[Literatur]],
      "people" => ["People and families", %w[Person Familie Personengruppe]],
      "buildings" => ["Buildings and structures", %w[Bauwerk]],
      "places" => ["Places", %w[Ort]],
      "institutions" => ["Institutions and collections", %w[Institution Sammlung]],
      "works" => ["Works, figures and terms", ["Werk", "Mythologische Figur", "Begriff", "Signatur"]]
    }.freeze

    def self.prepare(site, german, english, registers)
      groups = GROUPS.transform_values { |label, _| { "title" => label, "records" => [] } }
      registers.fetch("de").sort_by { |list| list.data.fetch("register") }.each do |list|
        n = list.data.fetch("register")
        scans = list.data.fetch("source_canvases").map { |url| url[%r{/pages/(\d+)/}, 1] }
        groups["register-#{n}"] = { "title" => "List #{n}", "records" => [], "scans" => scans }
      end
      german.each do |key, doc|
        data = doc.data
        group = if data["register"]
                  "register-#{data['register']}"
                else
                  GROUPS.find { |_, (_, types)| types.include?(data["entity_type"]) }&.first
                end
        en = english.fetch(key)
        # Keep the German evidence and the two sets of references together.
        record = data.slice("title", "entity_type", "aliases", "gnd", "wikidata", "birth_year", "death_year",
                            "berlin_monument_id", "located_in", "original_architect", "commissioned_by",
                            "refers_to", "attested_at", "mentions", "citation", "editions")
        record.update("key" => key, "title_en" => en.data.fetch("title"), "mentions_en" => en.data.fetch("mentions"),
                      "scan" => data["attested_at"].to_s[%r{/pages/(\d+)/}, 1],
                      "description" => doc.content.strip, "description_en" => en.content.strip)
        groups.fetch(group)["records"] << record
      end
      groups.each do |id, group|
        group["id"] = id
        group["records"].sort_by! { |r| r["title_en"].unicode_normalize(:nfd).downcase.gsub(/\p{M}/, "") }
      end
      site.data["source_groups"] = groups.values
      plates(site, english)
    end

    # The former catalogue and subject archives showed twelve views per page.
    def self.catalogue_redirects(site, originals)
      groups = originals.group_by { |doc| doc.data.fetch("tags").first }
      groups[nil] = originals
      groups.each do |tag, docs|
        folder = tag ? "tag/#{Jekyll::Utils.slugify(tag)}/" : ""
        docs.each_slice(12).with_index(1) do |slice, number|
          next if !tag && number == 1

          path = number == 1 ? folder : "#{folder}page/#{number}/"
          page = Jekyll::PageWithoutAFile.new(site, site.source, path, "index.html")
          target = tag ? "/?type=#{CGI.escape(tag)}" : "/"
          target += "#plate-#{slice.first.data.fetch('plate_id')}" if number > 1
          page.data.update("layout" => "entity", "lang" => "en", "title" => tag || "Plates",
                           "source_url" => target)
          site.pages << page
        end
      end
    end

    # Each role uses one set of authority records for both the filters and
    # the bilingual plate tables. Keep existing catalogue URLs in English.
    ROLES = {
      "subject" => %w[subjects subjects], "contributor" => %w[contributor author],
      "artist" => %w[artist artist], "engraver" => %w[engraver engraving],
      "director" => %w[engraving_director director], "printer" => %w[printer printer]
    }.freeze

    def self.plate_roles(site, translations, keys, area_by_plate)
      areas = site.data.fetch("areas")
      counts = ROLES.keys.to_h { |role| [role, keys.values.flat_map { |values| values[role] }.tally] }
      authorities = site.config.fetch("edition_entities")
      keys.each do |original, roles|
        area = area_by_plate.fetch(original.data.fetch("plate_id"))
        [original, translations.fetch(original.data.fetch("plate_id"))].each do |page|
          lang = page.data.fetch("lang")
          page.data["plate_roles"] = roles.filter_map do |role, ids|
            next if ids.empty?
            links = ids.map do |id|
              record = authorities.fetch(lang).fetch(id)
              english = authorities.fetch("en").fetch(id)
              dates = record.data.values_at("birth_year", "death_year")
              description = record.content.strip.gsub(LINK) do
                Regexp.last_match(2) || authorities[lang].fetch(Regexp.last_match(1)).data.fetch("title")
              end
              { "name" => record.data.fetch("title"), "value" => english.data.fetch("title"),
                "dates" => (dates.join("–") if dates.all?), "description" => description,
                "source" => record.data.fetch("source_url"), "count" => counts.fetch(role).fetch(id) }
            end
            { "facet" => role, "label" => ROLES.fetch(role).last, "links" => links }
          end
          label = lang == "de" && area == "Environs" ? "Umgegend" : area
          page.data["plate_roles"].unshift(
            "facet" => "area", "label" => "area",
            "links" => [{ "name" => label, "value" => area, "count" => areas.fetch(area).size }]
          )
        end
      end
    end

    # Rank once by authority IDs and the book's sequence, independently of
    # translated titles. All subject types count, including secondary tags.
    def self.related_views(plates)
      plates.each_with_index.map do |plate, i|
        matches = plates.each_with_index.filter_map do |other, j|
          next if i == j

          same_area = plate[:area] == other[:area]
          shared_type = plate[:types].intersect?(other[:types])
          rank = if plate[:subjects].intersect?(other[:subjects])
                   1
                 elsif shared_type && same_area
                   2
                 elsif shared_type
                   3
                 elsif same_area
                   4
                 end
          [rank, (i - j).abs, j] if rank
        end
        matches.sort.first(3).map(&:last)
      end
    end

    def self.plates(site, entities)
      originals = site.posts.docs.sort_by { |doc| doc.data.fetch("plate_id") }
      translations = site.collections.fetch("translations").docs.to_h { |doc| [doc.data.fetch("plate_id"), doc] }
      catalogue_redirects(site, originals)
      area_by_plate = site.data.fetch("areas").flat_map { |area, ids| ids.map { |id| [id, area] } }.to_h
      role_keys = originals.to_h do |doc|
        [doc, ROLES.transform_values do |field, _|
          Array(doc.data[field]).join(" ").scan(LINK).map(&:first).uniq
        end]
      end
      plate_roles(site, translations, role_keys, area_by_plate)
      plates = originals.map do |doc|
        { subjects: role_keys.fetch(doc).fetch("subject"), types: doc.data.fetch("tags"),
          area: area_by_plate.fetch(doc.data.fetch("plate_id")) }
      end
      related = related_views(plates)
      [originals, originals.map { |doc| translations.fetch(doc.data.fetch("plate_id")) }].each do |views|
        cards = views.map { |view| view.data.slice("title", "thumb").merge("url" => view.url) }
        views.each_with_index do |view, i|
          id = view.data.fetch("plate_id")
          sheet = site.data.fetch("sheets").fetch(id[0, 2].to_i)
          dimensions = sheet.fetch("plates").fetch(id).fetch("region").last(2)
          dimensions.reverse! if sheet["turn"] == "right"
          view.data["plate_width"], view.data["plate_height"] = dimensions
          view.data["position"] = i + 1
          view.data["previous_view"] = views[i - 1].url if i.positive?
          view.data["next_view"] = views[i + 1]&.url
          view.data["related_views"] = cards.values_at(*related[i])
        end
      end

      site.data["views"] = originals.map do |doc|
        data = doc.data
        en = translations.fetch(data.fetch("plate_id"))
        labels_de = {}
        fields = ROLES.transform_values { [] }
        fields["type"] = data.fetch("tags")
        data.fetch("plate_roles").each do |row|
          fields[row["facet"]] = row["links"].map do |link|
            labels_de[link["value"]] = link["name"] if link["name"] != link["value"]
            link["value"]
          end
        end
        # The search index includes both texts and the names behind printed abbreviations.
        text = [doc.content, en.content, data["plate_caption"], en.data["plate_caption"], *data["subjects"]].join(" ")
        keys = text.scan(LINK).map(&:first).uniq
        names = keys.flat_map do |key|
          entity = entities.fetch(key).data
          [entity["title"], entity["citation"], *entity["aliases"]].compact
        end
        {
          "id" => data.fetch("plate_id"), "title" => en.data.fetch("title"), "title_de" => data.fetch("title"),
          "url" => en.url, "url_de" => doc.url, "thumb" => data.fetch("thumb"), "facets" => fields,
          "labels_de" => labels_de,
          "text" => [text.gsub(LINK, '\2'), *names, *labels_de.values].join(" ").gsub(/\s+/, " ")
        }
      end
    end
  end
end
