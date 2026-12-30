---
name: capture
description: 'This skill should be used when the user asks to "capture" something, "capture this link", "clip this article", "save this to the vault", "add this video/book/podcast to Obsidian", "create a note", "make a note about X", or pastes a URL to add to the vault, or asks whether something belongs in a property (frontmatter) or in the note body. Creates one new vault note from a URL or from a topic and details. The Capture step of CODE.'
---

# Capture

Create one new note in the vault, with one line on why it matters to the user. This is the first step of CODE: capture, `organize`, `distill`, `express`.

Finish without asking the user questions. When something is unclear, pick the most likely answer, act on it, and say so in the report. Stop only when going on would overwrite the user's own text.

This skill's directory is `${CLAUDE_SKILL_DIR}`. The reference files call it `<skill-dir>`. `<vault>` is the folder that holds `.obsidian/`, at or above the current directory.

## Pick the steps

Read only the file that applies, then follow it.

| The user gives | Read |
|---|---|
| A URL | `references/url.md` |
| A topic, person, meeting or idea, with or without details | `references/topic.md` |
| A question about property or body | `references/topic.md`, the "Property or body?" section; answer without writing a note |

With a URL and the user's own details, follow `url.md`, then add the user's details below the `Why:` line. With neither a URL nor a topic, ask what to capture.

## The `Why:` line

Every new note gets one line directly after the frontmatter, before any heading:

```markdown
Why: <one sentence, under 25 words, on what this is useful for to the user>
```

1. If the user said why, use their reason in their words.
2. Otherwise work it out from the vault. Search for the note's main ideas in `1-Projects/`, the last 30 days of `Daily Notes/` and `Weekly Notes/`, and `Notes/`, then in the rest of the vault. Prefer a project with notes changed in the last 90 days, then a question or interest that keeps coming up.
3. Name what it connects to as a `[[wiki link]]`, for example: `Why: Backs up the case for smaller releases in [[Process Improvement]].`
4. If nothing in the vault connects, say what the thing is useful for in general. Do not make up a goal, feeling or event for the user.

In the report, give the line and the notes it is based on, so a wrong guess is easy to spot.
