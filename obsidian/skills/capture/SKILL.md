---
name: capture
description: 'This skill should be used when the user asks to "capture" something, "capture this link", "clip this article", "save this to the vault", "add this video/book/podcast to Obsidian", "create a note", "make a note about X", or pastes a URL to add to the vault, or asks whether something belongs in a property (frontmatter) or in the note body. Creates one new vault note from a URL or from a topic and details. The Capture step of CODE.'
---

# Capture

Create one new note in the vault. This is the first step of CODE: capture, `organize`, `distill`, express.

This skill's directory is `${CLAUDE_SKILL_DIR}`. The reference files call it `<skill-dir>`. `<vault>` is the folder that holds `.obsidian/`, at or above the current directory.

## Pick the steps

Read only the file that applies, then follow it.

| The user gives | Read |
|---|---|
| A URL | `references/url.md` |
| A topic, person, meeting or idea, with or without details | `references/topic.md` |
| A question about property or body | `references/topic.md`, the "Property or body?" section; answer without writing a note |

With a URL and the user's own details, follow `url.md`, then tell the user which details the note does not hold and offer to add them. With neither a URL nor a topic, ask what to capture.
