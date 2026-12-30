---
name: distill
description: 'This skill should be used when the user asks to "distill" or "summarize" a note, article or book, "generate takeaways", "give me the key ideas of <book>", "what is <book> about", "define a term", "add a definition", or mentions the #summarize-later or #define-later tags. Takes a note title, book title or term, and writes a summary, a whole-book summary or a short definition into its note. The Distill step of CODE.'
---

# Distill

Write the short version of one thing into its vault note. This is the third step of CODE: `capture`, `organize`, distill, express.

## Pick the steps

1. Search the vault's file names and aliases for the title, and read every match.
2. Use the first row that fits. Read only that file, then follow it. Skip its step for finding the note, which is already done, unless it is a book.

| What you found | Read |
|---|---|
| The user said which kind they want (book, definition, article) | The file for that kind |
| Two notes share the title, such as `The Algorithm` and `The Algorithm (book)` | None yet; ask which one, then use this table again for the note they pick |
| The note has `#define-later` | `references/definition.md` |
| The note has `#summarize-later` | `references/article.md` |
| The note is a book: `categories` contains `[[Books]]` | `references/book.md` |
| A concept note with no text of its own, only properties or a `Related:` line | `references/definition.md` |
| No note, and the title is a book | `references/book.md` |
| Anything else | None; say what you found and ask what the user wants |

## Next step

Organize comes before distill, so do not send the user back to it by default. Suggest running `/organize <title>` again only when the new text names people, books or concepts that are not linked yet.
