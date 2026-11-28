# Migrating Spiker’s Berlin to Astro

## Edition and public addresses

Use Astro’s static output, pnpm, TypeScript and Tailwind. Keep a single editable Markdown source for each plate, entity, register and essay. Reuse the plate IDs and entity filenames. Publish the existing plate, entity, edition, essay and image URLs. Port the printed index, tags and feed, and translate the essay’s figure includes into portable markup. Keep the scans, credits, original German emphasis, aliased links and footnote return links visible. Keep the raw map images and research PDFs outside the site build.

## Relationships and reading

Validate frontmatter and resolve wikilinks at build time. Build a shared index of mentions, subjects, creators and architectural relationships. Retain the relationship name in the index and expose incoming links as readable HTML. Provide a graph that lets a reader move from a plate to its subject, architect and other views. Plate and entity URLs are the identifiers for navigation. Verify links and footnote anchors in the static output, including earlier links into the Jekyll edition.

## Spatial index and editorial review

Preserve the 24 existing plate coordinates and their provenance. Inventory the subjects of every plate including additional subjects, interiors, repeated views and panoramas. Record a proposed coordinate only when a named landmark, historical street, bridge, estate or identifiable district supports it. Preserve the distinction between a subject and a viewpoint. Record the source, spatial precision and reasoning alongside each proposed position. Document unresolved sites in the same inventory. Group plates depicting the same site.

Use MapLibre and the Allmaps annotation for the 1846 Selter plan identified by the editor. Inspect its target and control points before matching it to the local scan. Review Berlin sites against the plan where it covers them. Use other documented sources for Potsdam and the outskirts. Keep the georeferenced overlay separate from the edition’s engraving canvases. Supply a searchable HTML index even if a tile provider or WebGL is unavailable.

Create an editorial review page showing the scan, site, source, coordinates, confidence and map at the selected position. Allow individual proposals to be accepted or rejected and decisions to be saved. Provide a reproducible way to apply decisions to the repository. Keep pending coordinates distinct from published positions.

## Delivery checks

Build every page from a locked pnpm installation, run the TypeScript checks and crawl the resulting HTML. Test footnote links and returns, aliased and emphasized links, image and canvas URLs, multiple plates at one location, graph navigation, the local decision workflow and map fallback. Verify the production output excludes research scans. Start a local preview and check the reading, graph, map and review routes. Switch the Netlify build configuration to Astro. The preceding commit preserves the Jekyll edition.

[Astro collections](https://docs.astro.build/en/guides/content-collections/) · [Allmaps for MapLibre](https://allmaps.org/docs/packages/maplibre/) · [Selter annotation](https://annotations.allmaps.org/images/95a8926e852a86ab)
