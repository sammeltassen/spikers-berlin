# Spiker’s Berlin

A digital edition of *Berlin und seine Umgebungen im neunzehnten Jahrhundert*, published by George Gropius. The engraved title page names Samuel Heinrich Spiker as the author. Other contributions are credited in the guide. [Read the edition](https://www.spikers-berlin.org) · [ZLB facsimile](https://digital.zlb.de/viewer/metadata/15818591/300/) · [IIIF manifest](https://digital.zlb.de/viewer/api/v2/records/15818591/manifest/).

## Reading and editing the transcription

Each file in [_posts](_posts) represents one illustrated view. Its stable `plate_id` also identifies that view in the project's map data where a feature exists. Some engravings share a scan. The two Klein-Glienicke entries share a printed heading and reproduce successive parts of its text. [About](about.md) describes the 1833 edition and links to the title pages. The [frontispiece](_posts/1833-01-01-00a.md) includes the dedication.

The text preserves historical German spelling. The 105 entries and four subscriber lists have been collated against the ZLB edition. The page images came from the ZLB's scan PDF. Their canvas identifiers and sequence come from the IIIF manifest. The `collated` status records an OCR-assisted line comparison with visual review of discrepancies.

The links at the foot of each published entry open its scans. `source_canvases` lists the text leaves in order, `plate_canvas` identifies the engraving and `printed_pages` gives the book's pagination where available. `source_range` identifies the corresponding section in the IIIF manifest. When a catalogue title differs materially from the printed heading, `source_heading` records the latter.

Use Markdown emphasis around a wikilink to retain the printed distinction, for example `*[[karl-friedrich-schinkel|Schinkel]]*` for a name in italics. Use `**…**` for the emphasis represented by bold in the transcription. The label after the pipe preserves the form on the page. An asterisk note becomes a Markdown reference such as `[^zlb-104-1]` with its matching definition in the same file. Notes attached to a printed heading have their reference at the start of the entry.

Each wikilink target is the filename of a Markdown record in [_entities](_entities). Its frontmatter supplies a display title, entity type and any recorded variants. `subjects`, `contributor`, `artist` and `engraver` connect the text and plate to the corresponding records. Plate captions and separately credited directors or printers are recorded where applicable. Subscriber records preserve the printed designation and the canvas where it occurs. A register record can point to an identified person through `refers_to`. Wikidata identifiers use `wikidata: Q…`. GND identifiers use `gnd` and take string values, including leading zeros or a final X. The optional `birth_year` and `death_year` fields come from the identified Wikidata record. Buildings can link to the Berliner Denkmaldatenbank and record the original architect, location and patron. Jekyll renders the authority links and generates each entity's list of occurrences.

## Reading and editing the English edition

Each of the 105 views has a paired Markdown file in [_translations](_translations). For example, [German 41b](_posts/1833-01-01-41b.md) and [English 41b](_translations/41b.md) are published at `/41b/` and `/en/41b/`. The translations were prepared directly from the German transcription with OpenAI Codex. They retain the period narrator, historical units and original sequence. The labels of the wikilinks can be translated while their targets stay the same.

A second editorial pass compared each English text with the German transcription and checked doubtful readings against the ZLB page images. The English uses British spelling, conventional English names for rulers and consistent spellings for recurring names in the prose. The German preserves the printed forms. For example, the architect named “Gontaud” in [the German account of the Marble Palace](_posts/1833-01-01-42a.md) appears as “Gontard” in the [English version](_translations/42a.md). The subscriber lists retain abbreviated names. Where the guide contradicts itself, the translation keeps the figures in each passage and an editor’s note can point to the other reading, as in [the Danzig House](_translations/49a.md).

Keep the translated title, subtitle, plate caption and printed heading in English frontmatter where applicable. Jekyll takes images, publication references, credits and subjects from the German source. It keeps the German transcription status separate. Each translated footnote retains the original key and begins with `**Original note.**`. Use a separate key for a new note, for example `[^tn-1]: **Translator’s note.** …` for language or `[^ed-1]: **Editor’s note.** …` for textual evidence.

For an entity, supply an optional `title_en` and an English rendering of any descriptive prose in `description_en`. The four bilingual lists in [_registers](_registers) supply subscriber names and references for the index. Each list heading on Sources links to the corresponding scans of the printed pages. Identifiers, original name forms and dates belong to the shared entity record. The two sets of backlinks are generated separately.

## Catalogue and Sources

The [plate catalogue](index.html) lists 105 engravings in plate order. Its search covers both languages. The [area filter](_data/areas.yml) follows the book’s geographical groupings. A plate can have several subject types in `tags`. The first determines the original tag archive. Select German in the filters to open German texts directly. Plate images and essay illustrations open in the shared viewer.

Related views first show other plates depicting any of the same subjects, matched by the identifiers in `subjects`. Next come plates sharing a subject type in the same area, then those sharing a type in another area. All tags count. Nearby plates from the same area fill any remaining places. Within each group, the closest plate in the book comes first, with the earlier plate winning a tie. The English and German pages show the same three views in the same order.

[Sources](sources.html) groups the records in `_entities` by subject and subscriber list. The record key supplies the permanent link. For example, `/sources/#source-karl-friedrich-schinkel` opens the English references, and `/sources/?lang=de#source-karl-friedrich-schinkel` opens the German ones. Existing links under `/entities/` and `/en/entities/` redirect to these entries. The old tag and page URLs open the corresponding catalogue selection.

Each plate links its area to the matching catalogue filter in the current language. Edit the assignments once in [areas.yml](_data/areas.yml).

For a work cited in the plate texts, use `entity_type: Literatur` and put the author and publication details in `citation`. Give each available digital edition a `label` and `url` in the optional `editions` list. Describe uncertain identifications or gaps in the digitised volumes in both languages. In each text or footnote, wrap the printed wording in a link such as `[[nicolai-beschreibung|Berlin]]`. Sources links back to the first citation of that work on each plate.

Add a verified IIIF Presentation URL in `manifest` to show **View here** beside the library link. For a cited page, set `scan` to its position in the manifest, counting from 1 and including covers. Use `collection: true` for a collection of volumes. The [weekly’s collection](iiif/wochenblatt.json) labels the ZLB volumes by year.

## Engraving scans

The [SBB sheet inventory](_data/sheets.yml) pairs 105 plates with the title leaf (`00`) and 52 numbered sheets of Kart. Y 44237. Each `region` gives x, y, width and height in pixels measured from the top left of the original scan, before rotation. The six sheets marked `turn: right` contain sideways views. The small `skew` angles level the previews only.

The two [title pages](assets/images/title-pages) on About are the original JPEGs from pages 3 and 5 of the ZLB scan PDF (`15818591.pdf`). The full PDF stays out of the site build.

The [IIIF manifest](assets/images/sheets/manifest.json) supplies the full sheets and page thumbnails to the viewer. Both languages open on the same region. The ZLB links at the foot of the transcription refer to a different copy.

Keep the original JPEGs under `_source_data/JPG/` with the SBB filenames. To regenerate the web assets with ImageMagick 7, run `ruby scripts/images.rb` for all sheets or `ruby scripts/images.rb 00 01` for selected sheets. The script copies the full JPEGs unchanged into `assets/images/sheets/`, makes page thumbnails in `sheet-thumbs/` and writes the complete engraving previews to `spiker/`. Include those assets and `spiker-thumbs/` in the checkout. Normal Jekyll builds use them directly and need no local masters or ImageMagick.

The catalogue and related views use 720 × 480 thumbnails in `spiker-thumbs/`. Run `ruby scripts/images.rb --thumbs` to rebuild only these thumbnails, optionally followed by sheet numbers. The generator takes the largest 3:2 crop of each upright view and adjusts its levels and saturation. The optional `thumb_y` in [the sheet inventory](_data/sheets.yml) moves the crop from the top (0) to the bottom (100), with 50 as the default. These settings leave the item images and viewer regions unchanged.

## Local development

The site uses Jekyll 4.4.1 and the Rose variant of Sammeltassen Editions. With Ruby 3.1 and Bundler installed, run `bundle install` and `bundle exec jekyll serve` to preview a standalone checkout at [localhost](http://localhost:4000/).

To preview the theme under development alongside Gilly and Schinkel, keep the Sammeltassen Editions checkout next to this one. Install its bundle there, then run these commands from this repository.

```sh
sh ../sammeltassen-editions/scripts/preview.sh serve
```

Open [the Rose preview](http://localhost:4189/). It writes to `_site-editions/`. Use the same hostname as the IIIF manifest so the viewer can downsample the engravings smoothly. Restart the preview after editing the shared theme, configuration or plugins.

A normal checkout and GitHub Pages both use the [shared theme](https://github.com/sammeltassen/sammeltassen-editions) at the Git revision in `Gemfile.lock`. The sibling preview leaves that file untouched. Once a theme change is pushed to its `main`, run `bundle update sammeltassen-editions --conservative` here to adopt it. Run the production checks below and commit the updated lockfile. Leave `vendor/` out of Git.

Use inline LaTeX such as `$x$` or `$\frac{1}{2}$` in Markdown, including translated passages and notes. Install Node.js for builds containing formulas. The shared theme includes KaTeX and the math font. It renders static MathML at build time.

## GitHub Pages

[The workflow](.github/workflows/pages.yml) builds on pushes to `master` or manual dispatch on that branch. Set the repository’s Pages source to GitHub Actions when ready to publish. The workflow takes the origin and base path from Pages, checks generated links and uploads only `_site/`. Configure a custom domain and DNS separately when switching hosts. Keep local research images and `assets/pdf/15818591.pdf` out of the published site.

Check the production build at a project path with

```sh
JEKYLL_ENV=production bundle exec jekyll build --baseurl /spikers-berlin
BASE_PATH=/spikers-berlin bundle exec ruby scripts/check.rb
```

## Map data

The [original map points](_data/locations.geojson), [location research](_data/location-proposals.json) and [Selter map annotation](_data/selter-1846.json) are kept with the edition data.
