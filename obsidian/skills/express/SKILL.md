---
name: express
description: 'This skill should be used when the user asks to "express" something, "draft an essay", "write a LinkedIn post", "turn my notes on X into something", or "write something from my notes". Takes a topic, note or project, gathers the matching vault notes, and saves a linked first draft as a new note. Never publishes. The Express step of CODE.'
---

# Express

Turn the user's notes on one subject into a first draft they can edit and share. This is the last step of CODE: `capture`, `organize`, `distill`, express.

Finish without asking the user questions. When something is unclear, pick the most likely answer, act on it, and say so in the report. Stop only when going on would overwrite the user's own text.

## Workflow

1. **Pick the subject.** Use the topic, note or project the user gave. With none, take the subject with the most notes changed in the last 30 days that have a summary or definition.
2. **Gather notes.** Start from the subject's note and its MOC. Collect their members, backlinks and `Related:` notes, then search titles, aliases and text for the main ideas. Read each one. The user's own writing (`Notes/`, `Daily Notes/`, text under `## Notes`, highlights, `Why:` lines) counts for more than clipped text.
3. **Pick the form.** Use the one the user named. Otherwise write an essay. For a LinkedIn post, use the LinkedIn Post template and stay under 200 words.
4. **Find the point.** Write one sentence the notes support and the user would argue for. Everything in the draft serves it.
5. **Draft it** in the user's voice. Read two or three pieces of their own writing first, such as notes with "(Essay)" in the title.
6. **Check it.** Trace every fact, number and quote to a note you read. Delete what you cannot trace.
7. **Save it** as `Notes/<Title>.md`, with the properties from `Templates/Essays Template.md` or `Templates/LinkedIn Post Template.md`. Set `date` to today and leave `published: false` in an essay. If the file name is taken, add `(draft)`.
8. **Link it.** Read `<skill-dir>/../organize/SKILL.md`, where `<skill-dir>` is `${CLAUDE_SKILL_DIR}`. In that file, the skill directory is `<skill-dir>/../organize`. Follow its steps from the scan to the MOCs for the draft.
9. **Report** the path, the point in one sentence, the notes used, and any gap where the notes were too thin.

## Draft shape

```markdown
<The draft: 400-800 words for an essay.>

## Drawn From

- [[Note]]: <what it gave the draft>

Related: [[...]]
```

## Constraints

- Do not make up experiences, opinions or results for the user. Where a personal example would help, write `[your example: <what kind>]`.
- Write in new words. Quote a source only briefly, and name it.
- Leave out private details about other people, health, money and employers, and anything the user admits only in `Daily Notes/`, such as a struggle or a doubt. Say in the report what kind of thing was left out.
- Do not edit the source notes, apart from links `organize` adds.
- Do not post, send or publish the draft.
