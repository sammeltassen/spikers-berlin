# A reading edition, graph and spatial index in Quartz 5

A reader looking at the Friedrichswerdersche Kirche should be able to open both engraved views from one point on the map, compare each description with its ZLB scan, and follow Schinkel to the other buildings he designed. The 105 plate IDs and the entity filenames already give these journeys stable identifiers.

## 1. Establish a small working edition

Build a Quartz 5 preview alongside Jekyll. Pin the working Quartz release, Node runtime and community plugins. Start with plates 02a and 37a (the same church), 15a (footnotes and artists), 40a and 40b (a shared printed heading), the essay and a subscriber register. Keep Markdown and YAML as the editable sources. Adapt the collection paths at build time, or move them once with a reviewed URL manifest. Avoid keeping separate editable Jekyll and Quartz copies. [Quartz 5 installation](https://quartz.jzhao.xyz/)

Preserve the public routes, including `/02a/`, `/edition/`, `/entities/<id>/`, the essay, and existing image URLs. Inventory incoming links, tag pages and feed URLs before choosing redirects. Resolve wikilinks by stable filename. Test literal historical labels with italics or bold around the link, title notes, multiple notes on one leaf, German diacritics, subscriber homonyms and tables in the index. Port the display of printed pages, contributors, image captions, plate canvases and individual text scans.

## 2. Connect the graph to the edition

Generate edges from both inline wikilinks and the relationship fields in frontmatter. Keep the role on each metadata edge, so that readers can distinguish an architect from the engraver of a plate. Verify how the selected Quartz plugins ingest these fields and supply the missing relationships in a build transformer. Use the local graph on guide and entity pages. Offer the whole-edition graph separately, with subscriber lists and their members as an optional filter. Keep textual backlinks usable by keyboard and when the graph is hidden. [Quartz graph](https://quartz.jzhao.xyz/features/graph-view) · [Quartz backlinks](https://quartz.jzhao.xyz/features/backlinks)

## 3. Build the spatial index

Use the 24 points in `_data/locations.geojson` as the first set of candidate locations. Join their string `properties.id` to `plate_id`. Audit their positions against the descriptions and distinguish the depicted site from the artist's viewpoint. Where several plates depict the same church or palace, group them under the site and retain separate view links. Store a viewpoint or viewing direction only where the text or image establishes it. Keep a list of entries awaiting placement, including views outside central Berlin.

For each placement, record the site entity, plate ID, geometry in WGS84 longitude/latitude order, the kind of position (subject or viewpoint), precision and evidence. Preserve the existing point when its significance is uncertain and label it for review. A Wikidata identifier can help locate further evidence. The modern coordinate of a rebuilt church or relocated statue requires historical verification before use as a plate position.

Use MapLibre GL JS for navigation and the selectable GeoJSON layer. Add the georeferenced 1846 Selter plan with the Allmaps MapLibre `WarpedMapLayer`, below the markers. The repository's `_data/annotation.json` supplies nine control points and a mask for the image service in `manifest-dlcs.json`. The ZLB map manifest describes a separate image. Match the annotation to its exact image service, verify the transformation supported by the pinned Allmaps release, and check control points against recognizable streets before adding another dated map. Keep the book's IIIF canvases as the sources for the engravings. [Allmaps MapLibre integration](https://allmaps.org/docs/packages/maplibre/) · [MapLibre GeoJSON layers](https://maplibre.org/maplibre-gl-js/docs/examples/cluster/)

Give the reader a map-year selector, overlay opacity, clickable groups and a synchronized list with plate thumbnails and titles. Support links from a plate to its selected feature and back, and preserve selection in the URL. Load the map only on its route, release the map and its listeners on Quartz navigation, and test re-entry through the browser's Back button. The list must work with JavaScript disabled or if WebGL or a library image service fails. Credit the map, image provider and basemap in the map view.

## 4. Migrate and release

Expand the preview to all 105 entries, their entity records, the registers, printed index, essay and About page. Keep raw scans out of the site bundle. Generate the graph and spatial index from the same build. Test all existing entry URLs and the fragment links for footnote calls and returns. Check that every map feature opens an existing plate and that every plate either resolves to a feature or appears in the list awaiting placement. Test Berlin and Potsdam, entries sharing a point, a slow IIIF service, keyboard use, a narrow screen and browser history.

Use a Netlify deploy preview for editorial comparison with Jekyll. Change the production build command and publish directory only after the preview passes those checks. Retain the previous Jekyll deploy for rollback. The illustrated edition can move to Quartz before all 105 viewpoints have been established if the map labels its coverage accurately.
