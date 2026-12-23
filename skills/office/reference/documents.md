# Documents someone will rely on

Requirements, proposals, architecture, guides, decks, reports for a client. Their failure is not one big mistake. It is that they never close: each reading finds new differences, because the text, the product and five derived files all move at once.

## The order

1. **Name the sources.** One document per subject is the source (the requirements, the figures, the decisions). Everything else is derived from it: summaries, translations, decks, task sheets, the README.
2. **Close the sources first,** before the screens and before anything derived. When the owner says the documents must be final, that is the next thing you finish.
3. **Close means:** read whole by someone who did not write it, against the product and the other sources; the findings fixed; the fixes checked; a version and a date on it; approved by whoever approves. When a source and a document derived from it are asked for together, your check closes the source: build both, and ask for approval of both at the end.
4. **Then freeze it.** After that, a product that differs is corrected, or the document's status line says "built in part". The text does not follow the code around. A change to a frozen source is a decision: written down, and told to the owner.
5. **Derived documents come last,** made from the closed source, and are checked against it in the same pass. A summary written before its source is closed brings back every mistake the review removed.

## Roles and risk

- `ncd:analyst` writes requirements and anything with reasoning; `ncd:reporter` writes reports, changelogs, and decks from a closed source. Whoever writes the text also builds the file, with the installed skill for that format, by a script in a folder from `mktemp -d`. `ncd:dev` only where the project itself generates the document. None of them needs a bigger model for it.
- **Medium risk** as a rule: one writer, one `ncd:reviewer`, one batch of fixes, you verify. High when a figure, a contract term or a legal statement in it will be acted on; then the Reviewer re-derives each such figure from its raw source.
- The Reviewer's brief says **"read the whole document against <product, sources>"**, never "review the changes". False sentences live outside the changed lines.
- One writer per document at a time.

## Rules that keep it true

- **One table for dates, one for figures.** Every other place takes them from there. Generate them when the project can.
- Each figure says where it comes from and as of when. A projection never reads like a measurement.
- Say what is not built, not decided and not known.
- **"Only X is left"** may be said only after the independent reading. Before it: "written, not read by anyone else yet."
- Names, roles and how people are addressed come from the profile's "People".
- No text that sounds generated: no filler, no slogans, no words nobody in the field would use. Use `humanizer:humanizer` when installed.
- The rendered file is checked as in `ui.md`, "Slides, documents with a layout, video", and its limits (pages, size, format) are checked against the rules of whoever receives it.
