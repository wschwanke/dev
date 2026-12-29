---
name: unbiased-prompt
description: Write a self-contained prompt the user can paste into a fresh session to research a design question without anchoring on their current approach. Use when the user asks for "a prompt for a new session", "a prompt that doesn't bias you", or says the current answers are too narrow.
---

# Unbiased research prompt

Write one prompt, in a single fenced code block, that a fresh session can run with no history.

## The prompt must

- **State the problem, not the current solution.** Describe what the system must do, its constraints (language, platform, threading now vs later, hot reload or not, data sizes, lifetimes), and what "good" means. Leave out the user's current design, or put it last and label it as one option to compare, not the baseline.
- Tell the session to **read the code** at the named paths before answering, and say which parts are fixed and which are open to change.
- Ask for research from real sources (docs, source code, well-known implementations), cited.
- Ask for 2–3 distinct approaches with trade-offs, then a recommendation for this case.
- Ask for concise output with small code examples, and say whether code changes are allowed (usually: no changes, explain only).
- Name the output format if the user wants one (e.g. an artifact with highlighted code).

## Keep it short

Under about 300 words. No flattery, no role-play preamble. Give it to the user. Don't run it yourself unless asked.
