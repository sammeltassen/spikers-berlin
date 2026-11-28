# Spikers Berlin

A digital edition of *Berlin und seine Umgebungen im neunzehnten Jahrhundert*, published by George Gropius. The engraved title page names Samuel Heinrich Spiker as the author. Other contributions are credited in the guide. [Read the edition](https://www.spikers-berlin.org) · [ZLB facsimile](https://digital.zlb.de/viewer/metadata/15818591/300/) · [IIIF manifest](https://digital.zlb.de/viewer/api/v2/records/15818591/manifest/).

## Reading and editing the transcription

The [printed contents](edition/index.md) links to the guide entries, title pages, dedication and four subscriber registers. Each file in [_posts](_posts) represents one illustrated view. Its stable `plate_id` also identifies that view in the project's map data where a feature exists. Some engravings share a scan. The two Klein-Glienicke entries share a printed heading and reproduce successive parts of its text.

The text preserves historical German spelling. Existing transcriptions were retained and collated. New readings use fresh OCR of the ZLB page images embedded in the library's PDF, matched to their IIIF canvases. The texts marked `needs-proofreading` are working transcriptions. To check a reading, follow the scan links at the foot of the published entry. `source_canvases` lists the text leaves in order, `plate_canvas` identifies the engraving and `printed_pages` gives the book's pagination where available. `source_range` identifies the corresponding section in the IIIF manifest.

Use Markdown emphasis around a wikilink to retain the printed distinction, for example `*[[karl-friedrich-schinkel|Schinkel]]*` for a name in italics. Use `**…**` for the emphasis represented by bold in the transcription. The label after the pipe preserves the form on the page. An asterisk note becomes a Markdown reference such as `[^zlb-104-1]` with its matching definition in the same file. Notes attached to a printed heading have their reference at the start of the entry.

Each wikilink target is the filename of a Markdown record in [_entities](_entities). Its frontmatter supplies a display title, entity type and any recorded variants. `subjects`, `contributor`, `artist` and `engraver` connect the text and plate to the corresponding records. Plate captions and separately credited directors or printers are recorded where applicable. Subscriber records preserve the printed designation and the canvas where it occurs. Selected people have GND identifiers. Selected buildings link to the Berliner Denkmaldatenbank and record the original architect, location and, where established, patron. Jekyll renders these links and generates each entity's list of occurrences from the sources.

The site uses [Jekyll](https://jekyllrb.com) and the [Barber theme](https://github.com/samesies/barber-jekyll). It is deployed with [Netlify](https://www.netlify.com).
