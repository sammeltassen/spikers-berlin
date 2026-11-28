# Spikers Berlin

A digital edition of *Berlin und seine Umgebungen im neunzehnten Jahrhundert*, published by George Gropius. The engraved title page names Samuel Heinrich Spiker as the author. Other contributions are credited in the guide. [Read the edition](https://www.spikers-berlin.org) · [ZLB facsimile](https://digital.zlb.de/viewer/metadata/15818591/300/) · [IIIF manifest](https://digital.zlb.de/viewer/api/v2/records/15818591/manifest/).

## Reading and editing the transcription

The [printed contents](edition/index.md) links to the guide entries, title pages, dedication and four subscriber registers. Each file in [_posts](_posts) represents one illustrated view. Its stable `plate_id` also identifies that view in the project's map data where a feature exists. Some engravings share a scan. The two Klein-Glienicke entries share a printed heading and reproduce successive parts of its text.

The text preserves historical German spelling. The 105 entries and six accompanying texts have been collated against the 186 canvases of the ZLB edition. The page images came from the ZLB's scan PDF. Their canvas identifiers and sequence come from the IIIF manifest. The `collated` status records an OCR-assisted line comparison with visual review of discrepancies. It is one editorial pass. The [proofreading record](_plans/proofreading.md) describes its coverage and gives examples that can be checked against the scans.

The links at the foot of each published entry open its scans. `source_canvases` lists the text leaves in order, `plate_canvas` identifies the engraving and `printed_pages` gives the book's pagination where available. `source_range` identifies the corresponding section in the IIIF manifest. When a catalogue title differs materially from the printed heading, `source_heading` records the latter.

Use Markdown emphasis around a wikilink to retain the printed distinction, for example `*[[karl-friedrich-schinkel|Schinkel]]*` for a name in italics. Use `**…**` for the emphasis represented by bold in the transcription. The label after the pipe preserves the form on the page. An asterisk note becomes a Markdown reference such as `[^zlb-104-1]` with its matching definition in the same file. Notes attached to a printed heading have their reference at the start of the entry.

Each wikilink target is the filename of a Markdown record in [_entities](_entities). Its frontmatter supplies a display title, entity type and any recorded variants. `subjects`, `contributor`, `artist` and `engraver` connect the text and plate to the corresponding records. Plate captions and separately credited directors or printers are recorded where applicable. Subscriber records preserve the printed designation and the canvas where it occurs. A register record can point to an identified person through `refers_to`. Wikidata identifiers use `wikidata: Q…`. GND identifiers use `gnd` and take string values, including leading zeros or a final X. The optional `birth_year` and `death_year` fields come from the identified Wikidata record. Buildings can link to the Berliner Denkmaldatenbank and record the original architect, location and patron. Jekyll renders the authority links and generates each entity's list of occurrences.

The site uses [Jekyll](https://jekyllrb.com) and the [Barber theme](https://github.com/samesies/barber-jekyll). It is deployed with [Netlify](https://www.netlify.com).

The [Quartz migration plan](_plans/quartz-migration.md) sets out how to preserve this edition's URLs and build the graph and spatial index with Quartz 5, MapLibre and Allmaps.
