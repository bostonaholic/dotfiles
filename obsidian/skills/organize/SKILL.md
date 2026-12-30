---
name: organize
description: 'This skill should be used when the user asks to "organize" or "organize a note", "link this note", "link a note to the vault", "add wiki links", "connect this note", "find unlinked mentions", "add backlinks", or mentions bi-directionally linking an Obsidian note. Turns unlinked mentions into [[wiki links]] in both directions: from the note to existing notes, and from other notes to this one. Also links proper nouns in the note (people, books, companies) even when no note exists yet, and joins the note to its MOCs.'
---

# Organize

Link one note into the vault in both directions. This is the Organize step of CODE. A note with no text yet still gets MOCs and a `Related:` line, chosen from its title, properties and `Why:` line.

Finish without asking the user questions. When something is unclear, pick the most likely answer, act on it, and say so in the report. Stop only when going on would overwrite the user's own text.

`<vault>` is the folder that holds `.obsidian/`, at or above the current directory.

- **Outbound** — mentions in the note of other notes' titles/aliases become `[[links]]`.
- **Inbound** — mentions of this note's title/aliases in other notes become `[[links]]`, so they show in this note's backlinks pane.
- **Proper nouns** — people, books, and other named things in the note become `[[links]]`, even with no note yet.
- **MOCs** — the note joins the MOCs for its broader concepts (see "Maps of Content (MOCs)" in the vault's `AGENTS.md`).

A script finds candidates and applies edits. You decide which candidates are real.

## Workflow

1. **Find the note** — locate it by title with Glob. Use its path relative to the vault root.
2. **Scan** —
   ```bash
   python3 "${CLAUDE_SKILL_DIR}/scripts/link_candidates.py" scan "<vault>" "<note path>"
   ```
   Output: JSON with `candidates` (each has `id`, `dir` in/out, `file`, `line`, `matched`, `context`, `replacement`, `ambiguous`) and `skipped_dataless`.
3. **Judge each candidate** — keep it only when the matched text refers to the target note's concept in that context. Reject:
   - Common words that happen to be note titles ("Focus", "Notes", "Work") used in their everyday sense.
   - Mentions where the target is a different thing with the same name (a person vs. a book).
   - `ambiguous` candidates (several notes share the term) unless context makes the right file obvious; otherwise skip and report.
   - For a MOC target: mentions that only name the concept in passing — job posts, interview prep, résumés, newsletter footers. Keep mentions where the text discusses the concept.
4. **Limit inbound edits** — if more than 10 inbound candidates survive, keep the 10 where the text discusses the subject most directly, and list the rest in the report.
5. **Apply** —
   ```bash
   python3 "${CLAUDE_SKILL_DIR}/scripts/link_candidates.py" apply "<vault>" "<note path>" <id> <id> ...
   ```
   Apply all chosen ids in one call. The script re-scans, so ids stay valid only if no file changed since step 2.
6. **Link proper nouns** — read the note and list the proper nouns it mentions that step 5 did not link: people, books, articles, companies, products, places, and named works or theories. A note for the target does not need to exist; the link stays unresolved until one does. Skip:
   - The author's own byline and the source site name in the frontmatter.
   - Generic or passing names with no lasting value as a note (days, months, "Earth").
   - Names inside quoted prompts or code.

   Name each target by the vault's linking patterns: people `First Last`, books by title in Title Case. When the text uses a short form ("Tao" for "Terence Tao"), pass `"Terence Tao|Tao"`. Check for an existing note with a different spelling first (Glob) and use its exact title.
   ```bash
   python3 "${CLAUDE_SKILL_DIR}/scripts/link_candidates.py" link "<vault>" "<note path>" "Terence Tao" "The Art of Innovation" "Tom Kelley" ...
   ```
   Output: `linked` (line, before → after) and `missed` (spec, reason).
7. **Join MOCs** — find the MOCs the note belongs to. List the current MOCs (the notes most linked from `Related:` lines) with:
   ```bash
   grep -rh '^Related: ' "<vault>/References" "<vault>/Notes" | grep -o '\[\[[^]]*\]\]' | sort | uniq -c | sort -rn
   ```
   Read a candidate MOC to confirm it is a member list.
   - **Existing MOC fits** — if the note is a concept note, append `- [[Note Title]]` to the end of the MOC's member list. Clippings, books, essays and drafts are not members. In both cases add the MOC to the note's `Related:` line (create the line at the end of the note if missing: MOCs first, then up to a few closest siblings, 2–5 links in all).
   - **No MOC fits, but 3+ notes share a broader concept** — create the MOC, at most one per run, and only when each member is a concept note that clearly belongs. Create it in the shape `AGENTS.md` gives, then add it to every member's `Related:` line.
   - **The note is itself a MOC** — check each member's `Related:` line links back to it; add the MOC where it is missing.
   - **No MOC fits and none is warranted** — do not force one. Still give the note a `Related:` line with the 2–5 existing notes closest to its subject. Find them by searching titles and aliases for its main ideas, read each one before linking it, and prefer notes that have text over empty ones.
8. **Report** — table of applied links (direction, file:line, before → after; mark proper-noun links that are unresolved), MOC changes (MOCs joined, MOCs created, `Related:` lines added), rejected candidates with a one-word reason, `missed` proper nouns, and `skipped_dataless` if non-zero. If the note has no summary or definition yet (a `#summarize-later` or `#define-later` tag, an empty `## Summary`, or no text of its own), say that `/distill <title>` will fill it in when the user needs it.

## What the script handles

- Skips frontmatter, headings, code, existing wiki/markdown links, URLs, tags, and HTML.
- Links only the first unlinked mention per file per target.
- Longest title wins on overlap ("Building a Second Brain" over "Second Brain").
- Writes `[[Title|matched text]]` when the text's case or wording differs from the title.
- Never links *to* `Daily Notes/` or `Weekly Notes/` (date titles); those folders are still scanned for inbound mentions.
- Skips iCloud placeholder files (`dataless`) instead of downloading them. If `skipped_dataless` is large, tell the user coverage is partial and that marking the vault folder "Keep Downloaded" in Finder fixes it.

## Constraints

- Change nothing except the chosen mentions, MOC member lists, and the one `Related:` line: no frontmatter edits, no "Related" sections, no rewording.
- Do not invent links for notes that are not mentioned by title or alias, except in the `Related:` line (MOCs and closest siblings only). If the user wants another related note linked that has no mention, suggest adding an alias to that note instead.
- Proper nouns are the one exception: link them even when no note exists (step 6). Common-noun concepts with no note stay unlinked.
- Do not create new notes for unresolved links. MOCs are the one exception (step 7).
