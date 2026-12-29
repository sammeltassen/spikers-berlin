# Spikers Berlin

A digital edition of *Berlin und seine Umgebungen im neunzehnten Jahrhundert*, published by George Gropius. The engraved title page names Samuel Heinrich Spiker as the author. Other contributions are credited in the guide. [Read the edition](https://www.spikers-berlin.org) · [ZLB facsimile](https://digital.zlb.de/viewer/metadata/15818591/300/) · [IIIF manifest](https://digital.zlb.de/viewer/api/v2/records/15818591/manifest/).

## Reading and editing the transcription

The [printed contents](edition/index.md) links to the guide entries, title pages, dedication and four subscriber registers. Each file in [_posts](_posts) represents one illustrated view. Its stable `plate_id` also identifies that view in the project's map data where a feature exists. Some engravings share a scan. The two Klein-Glienicke entries share a printed heading and reproduce successive parts of its text.

The text preserves historical German spelling. The 105 entries and six accompanying texts have been collated against the 186 canvases of the ZLB edition. The page images came from the ZLB's scan PDF. Their canvas identifiers and sequence come from the IIIF manifest. The `collated` status records an OCR-assisted line comparison with visual review of discrepancies.

The links at the foot of each published entry open its scans. `source_canvases` lists the text leaves in order, `plate_canvas` identifies the engraving and `printed_pages` gives the book's pagination where available. `source_range` identifies the corresponding section in the IIIF manifest. When a catalogue title differs materially from the printed heading, `source_heading` records the latter.

Use Markdown emphasis around a wikilink to retain the printed distinction, for example `*[[karl-friedrich-schinkel|Schinkel]]*` for a name in italics. Use `**…**` for the emphasis represented by bold in the transcription. The label after the pipe preserves the form on the page. An asterisk note becomes a Markdown reference such as `[^zlb-104-1]` with its matching definition in the same file. Notes attached to a printed heading have their reference at the start of the entry.

Each wikilink target is the filename of a Markdown record in [_entities](_entities). Its frontmatter supplies a display title, entity type and any recorded variants. `subjects`, `contributor`, `artist` and `engraver` connect the text and plate to the corresponding records. Plate captions and separately credited directors or printers are recorded where applicable. Subscriber records preserve the printed designation and the canvas where it occurs. A register record can point to an identified person through `refers_to`. Wikidata identifiers use `wikidata: Q…`. GND identifiers use `gnd` and take string values, including leading zeros or a final X. The optional `birth_year` and `death_year` fields come from the identified Wikidata record. Buildings can link to the Berliner Denkmaldatenbank and record the original architect, location and patron. Jekyll renders the authority links and generates each entity's list of occurrences.

## Reading and editing the English edition

The [English contents](_translations/edition/index.md) are published at `/en/edition/`. The 105 views and six accompanying texts each have a paired Markdown file in [_translations](_translations). For example, [German 41b](_posts/1833-01-01-41b.md) and [English 41b](_translations/41b.md) are published at `/41b/` and `/en/41b/`. The translations were prepared directly from the German transcription with OpenAI Codex. They retain the period narrator, historical units and original sequence. The labels of the wikilinks can be translated while their targets stay the same.

A second editorial pass compared each English text with the German transcription and checked doubtful readings against the ZLB page images. The English uses British spelling, conventional English names for rulers and consistent spellings for recurring names in the prose. The German preserves the printed forms. For example, the architect named “Gontaud” in [the German account of the Marble Palace](_posts/1833-01-01-42a.md) appears as “Gontard” in the [English version](_translations/42a.md). The subscriber lists retain abbreviated names. Where the guide contradicts itself, the translation keeps the figures in each passage and an editor’s note can point to the other reading, as in [the Danzig House](_translations/49a.md).

Keep the translated title, subtitle, plate caption and printed heading in English frontmatter where applicable. Jekyll takes images, publication references, credits and subjects from the German source. It keeps the German transcription status separate. Each translated footnote retains the original key and begins with `**Original note.**`. Use a separate key for a new note, for example `[^tn-1]: **Translator’s note.** …` for language or `[^ed-1]: **Editor’s note.** …` for textual evidence.

For an entity, supply an optional `title_en` and an English rendering of any descriptive prose in `description_en`. The English subscriber pages take their entries from the four translated lists. Identifiers, original name forms and dates belong to the shared entity record. The two sets of backlinks are generated separately.

## Site

The site uses [Jekyll](https://jekyllrb.com) and the [Barber theme](https://github.com/samesies/barber-jekyll). It is deployed with [Netlify](https://www.netlify.com).

## Running the site

With Ruby 3.1 and Bundler installed, run `bundle install` and then `bundle exec jekyll serve`. The preview defaults to `http://127.0.0.1:4000/`. To use another port, add `--port 4331`. Run `bundle exec jekyll build` to generate the static site in `_site/`. The compiled Barber styles and scripts are included in `assets/`.
