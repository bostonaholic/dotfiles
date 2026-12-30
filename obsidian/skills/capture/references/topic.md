# Capture a topic

Write a new vault note with few properties. Everything else goes in the body, where it can be read and explained.

## Workflow

1. **Check for an existing note.** Search file names and aliases for the title, including plural and spelling variants. If one covers the same thing, add the user's new details to the end of its text, change nothing else in it, and stop there. If one has the same name but a different subject, add a qualifier to the new title, such as `Accelerate (book)`.
2. **Pick the folder.** `Notes/` for the user's own opinions and reflections, `References/` for people, books and concepts, including concepts defined in the user's own words, `Inbox/` when unclear.
3. **Pick the shape.** For a type with a template in `Templates/` (People, Colleague, Meeting, Talks, Books), read that template and use its properties. Otherwise use the plain shape below.
4. **Sort each piece of information** into property or body with the test below.
5. **Write the note**, titled in Title Case, with `[[wiki links]]` on people, books and concepts, even when no note exists yet.
6. **Add the `Why:` line** as `SKILL.md` describes.
7. **Report** the path, the `Why:` line, each property used and why, and suggest `/organize <title>`.

## Property or body?

Use a property when at least one of these is true:

- **Obsidian reads it**: `aliases`, `tags`, `cssclasses`.
- **A Base uses it**: a file in `Templates/Bases/` filters, sorts or shows it as a column, such as `categories` or `finished`.
- **It is one plain fact that every note of this type has**, and the user would filter or sort by it: a date, a URL, an author.

Otherwise put it in the body. When unsure, choose the body: a fact can move to a property once something needs to query it.

| Information | Where | Why |
|---|---|---|
| Other names for the note | `aliases` | Obsidian uses them when linking |
| Workflow state (`read-later`, `waiting`, `follow-up`) | `tags` | Used to find notes to act on |
| Source address | `url` | One fact, same for every source note |
| Author of a book, article or talk | `authors` | Shown and filtered in Bases |
| Related notes | Body, as links in the text; `organize` adds the `Related:` line later | Read and clicked, not queried |
| Why two notes connect | Body, in a sentence | A property cannot hold the reason |
| Topic of the note | Body, as a link | This vault does not use topic properties for new notes |
| Summary, definition, quotes | Body | Text for reading |

Links in either place show up in backlinks and the graph, so that is not a reason to use a property.

## Plain shape

```markdown
---
tags:
---
<The note. For a concept, start with one sentence saying what it is.>
```

Add `aliases` or `url` only when there is a value for it.

## Property rules

- Reuse a name listed in `.obsidian/types.json` or the type's template. A name found only in the template is fine as it is. For any other name, write the note without it, put the fact in the body, and mention in the report that it could become a property.
- Put quotes around links: `authors: "[[First Last]]"`. Unquoted links break the YAML.
- Use a list when there can be more than one value, `aliases` included, even if there is only one now.

## Constraints

- Do not change the properties of existing notes, including old ones such as `topics` and `related`.
- Do not write a `Related:` line here. `organize` adds it.
- Do not invent facts. Leave a property with no value out, or empty when the template includes it. If the user names a fact without giving its value, mention it in the report.
