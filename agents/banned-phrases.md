# Banned phrases

## Consolidated patterns

### Describe concrete changes without spatial metaphors

- Bad: "It also relocates the center of gravity."
- Good: "It moves retry handling out of the client and into the job runner."

### Name the boundary and its effect

- Bad: "This gets at the right seam."
- Good: "This splits at the HTTP boundary, so the parser tests need no server."

### State each fact once without a closing aphorism

- Bad: "The cache removes a request. Less is more."
- Good: "The cache removes a request."

### State the result directly without framing it as a contrast or a revelation

- Bad: "The interesting part is that it's not a timeout, it's a rejected token."
- Good: "The server rejected the token."

### Name the function, file, service or person directly

- Bad: "The thing that makes this work is the retry handler."
- Good: "The retry handler resends failed requests."

### Replace vague praise and intensifiers with measurable facts

- Bad: "A much cleaner abstraction."
- Good: "Three call sites become one."

## Exact phrases

```text
is the part I'd skip
```
