---
name: code-explainer-artifact
description: Explain code, memory layout or a migration as a published artifact with syntax-highlighted code (including Odin), diagrams, one all-in-one code block, and a checklist whose ticks persist. Use when the user asks for an artifact, diagram or visual explanation of code or memory, or a migration checklist they can tick off.
---

# Code explainer artifact

Load the `artifact-design` skill (and `artifact-diagramming` when there is a diagram) before writing the page.

## Content

- Start from the user's **current** code on disk. Read it again before every update; never work from an old read.
- Concise text. Small code examples next to each point, plus **one all-in-one code block** at the end that shows the full proposed shape in one place.
- Focus on the proposed code and why it works. Don't restate the existing code.
- Memory and layout diagrams show real field order and sizes as the language lays them out (Odin keeps struct field order, with alignment padding). Label what lives in an arena, on the heap, or on the stack.

## Code highlighting

- Every code block must be syntax highlighted. For Odin use highlight.js with its Odin grammar, or a small hand-written highlighter for keywords, types, procs, strings, numbers and comments if no grammar is available. Check in the rendered page that Odin blocks are actually coloured.

## Migration checklists

- Each step is a checkbox, with the file and what to change.
- Persist ticks in `localStorage` (or cookies if asked), keyed by step ID, so they survive reloads.
- When the user says they've done some steps, re-read the code, verify each, and mark what's actually done. Remove or update steps that no longer apply.

## Updating

- Republish to the same artifact when updating. Give the user the link every time.
