---
name: distill
description: 'This skill should be used when the user asks to "distill" or "summarize" a note, article or book, "generate takeaways", "give me the key ideas of <book>", "what is <book> about", "define a term", "add a definition", or mentions the #summarize-later or #define-later tags. Takes a note title, book title or term, and writes a summary, a whole-book summary or a short definition into its note. The Distill step of CODE.'
---

# Distill

Write the short version of one thing into its vault note. This is the third step of CODE: `capture`, `organize`, distill, `express`.

Finish without asking the user questions. When something is unclear, pick the most likely answer, act on it, and say so in the report. Stop only when going on would overwrite the user's own text.

## Pick the steps

1. Search the vault's file names and aliases for the title, and read every match.
2. Use the first row that fits. Read only that file, then follow it. Skip its step for finding the note, which is already done, unless it is a book.

| What you found | Read |
|---|---|
| The user said which kind they want (book, definition, article) | The file for that kind |
| Two notes share the title, such as `The Algorithm` and `The Algorithm (book)` | None yet; pick the one with no summary or definition, then use this table again for it. If both have one, stop and report both |
| The note has `#define-later` | `references/definition.md` |
| The note has `#summarize-later` | `references/article.md` |
| The note is a book: `categories` contains `[[Books]]` | `references/book.md` |
| A concept note with no text of its own, only properties, a `Why:` line or a `Related:` line | `references/definition.md` |
| No note, and the title is a book | `references/book.md` |
| Anything else | None; the note already has its own text, so leave it and report what you found |

## What stood out to the user comes first

Passages the user bolded or highlighted (`**text**`, `==text==`), their text under `## Notes`, and the `Why:` line show what matters to them. Lead the summary and takeaways with those, then add the source's other main points. Formatting that came with a clipped page does not count.

## Link the new text

Do this last, so the user never has to run `organize` again:

1. Read `<skill-dir>/../organize/SKILL.md`, where `<skill-dir>` is `${CLAUDE_SKILL_DIR}`. In that file, the skill directory is `<skill-dir>/../organize`.
2. Follow its steps from the scan to the MOCs for this note, linking only in the text you wrote.
3. Update the note's one `Related:` line if the summary shows closer notes. Do not add a second one.
4. Put the links in the report.
