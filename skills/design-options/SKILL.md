---
name: design-options
description: Show every open design choice as two or three drawn options with a toggle that swaps them in place. Use whenever designing, drawing, mocking up, prototyping or redesigning a screen, component, layout or visual in any project, and whenever a design request leaves something undecided. Load BEFORE drawing options side by side, picking one silently, or describing options in text.
---

# Design options

The user chooses a design by flipping between drawn options. For every choice a request leaves open, draw the options and give a toggle that swaps one for another in the same place.

Never do these instead:

- Pick for the user and draw only the pick.
- Lay the options next to each other, or under each other, on one sheet.
- Describe an option in words where a picture can show it.

## What is an open choice

- Anything the user's words did not decide and would notice in the result: the structure of a screen, what a row shows, what a click does, where something sits, what happens to the other states.
- Options differ in approach. Spacing, exact wording and colours the design system already fixes are not options.
- When the user said exactly what they want, draw that. The parts their words leave open still get options.
- Two or three options for each choice. More only when asked.

## The toggle

- One toggle for each choice: tabs or a segmented control above the design, visible while the page scrolls. Number keys swap options where the medium allows.
- Swapping keeps the place on the page. Every option draws the same states, in the same order, with the same sample data, in cells of the same size, so a state sits at the same spot on each option.
- Every position of the toggle is something the user can pick. No position for notes, an overview or shared states.
- Label each option "A · what makes it different" in a few words.
- Choices that do not depend on each other each get their own toggle and their own question. Two choices that only make sense together are one choice.
- The toggle belongs to the page around the design. It is never drawn inside the screen being designed.
- Use the project's own way to show options when it has one: read its design docs and skills first. When it has none, build one self-contained page with the toggle.

## Hand-over

- Open every toggle, switch to each option and look at it before handing over.
- Give one link for each toggle, opening on its first option.
- Ask which option to build as a numbered question for each toggle, naming the options by letter and label. Give no recommendation unless asked.
- List what you chose that the user did not decide. Anything on that list the user would see belongs in a toggle, not on the list.

## After the user chooses

- Mark the chosen option and draw the final design from it, in every state.
- The other options stay as the record unless the user wants them removed.
