# Capture a URL

Turn a URL into a vault note that matches the existing templates.

A script does the fetching, duplicate check and file writing. You decide the type, title and authors.

## Workflow

1. **Inspect** —
   ```bash
   python3 "<skill-dir>/scripts/capture_note.py" inspect "<vault>" "<url>"
   ```
   If `existing` is set, stop and report that note's path. The URL is already captured.
2. **Decide the fields** from the inspect output:
   - **type**: start from `guessed_type`. Override when the content says otherwise: a book's publisher page → `book`; a podcast episode page on the show's own site → `podcast`.
   - **title**: use `safe_title` unless it carries site noise (" | Site Name", "- YouTube") or, for a book, a subtitle, author or edition text. A book note's title is the book title only.
   - **authors**: use `authors` unless they are wrong or empty. X/Twitter posts use the handle (`@name`), matching existing clippings. A YouTube video uses the channel name.
   - **recommended by**: only when the user says who recommended it.
3. **Write** —
   ```bash
   python3 "<skill-dir>/scripts/capture_note.py" write "<vault>" "<url>" --type <type> [--title "<title>"] [--author "<name>"]... [--recommended-by "<name>"]...
   ```
   Pass `--author` once per author. Passing any `--author` replaces the extracted list.
4. **Add the `Why:` line** as `SKILL.md` describes.
5. **Report** — the note path, the `Why:` line, type, authors, and the next step: `/organize <title>`.

## Note shapes the script writes

| Type | Folder | Frontmatter | Body |
|---|---|---|---|
| article | `Clippings/` | tags `clippings`, `read-later`; `[[Articles]]` | `## Summary` + `#summarize-later`, `## Content` |
| video | `Clippings/` | tags `clippings`, `watch-later`; `[[Videos]]` | same, content includes the transcript |
| podcast | `Clippings/` | tags `clippings`, `read-later`; `[[Podcasts]]` | same |
| book | `References/` | Books template: `read-later`, `[[Books]]` | `## Summary`, `## Notes` |

## Errors

- `defuddle failed` or `extracted no content`: the page needs a login, blocks scripted fetches, or renders with JavaScript only. Tell the user to clip it with Obsidian Web Clipper instead.
- `a note with this title already exists`: a different URL produced the same title. Read that note. If it is the same item, stop and report its path; if not, rerun `write` with the author's name added to `--title`.

## Constraints

- Do not edit the extracted content, and do not fill `topics`, `related`, `projects`, `areas` or `finished`.
- Do not write the summary here. Distilling is the `distill` skill's job.
- Do not create notes for authors.
- Do not add MOC links or a `Related:` line. Joining MOCs is the `organize` skill's job (see "Maps of Content (MOCs)" in the vault's `AGENTS.md`).
