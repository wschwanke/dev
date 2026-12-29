---
name: unslop-design
description: Cut filler from UI designs. Use when drawing, reviewing or editing screens, mockups or UI components, to remove explanatory text, reassurances, page subtitles and other lines a shipped app would not show, and to shorten the copy that stays.
---

# Unslop design

Generated screens explain themselves. They say where data is stored, how the server behaves, what the app will never do and what happens next. None of that is interface. Cut it, and keep the labels, the state and the controls.

## Process

1. List every visible string. Read the component source or the rendered page, and include every state: empty, loading, error, disabled, dialogs, menus.
2. Put each sentence through the test below. Titles, labels and button names pass without it.
3. Fix the line where it is defined. A sentence in a shared component shows on every screen that uses it, so search the whole design for the same sentence and for others of its kind. A comment on one screen applies to every screen and every variation.
4. Close the gap. Remove the wrapper, spacing and divider that only the line needed, then render the screen and look at it.
5. Report what was cut, what was shortened, and what stayed with the reason it stayed, so the owner can overrule a call.

When a line is borderline, shorten it to a few words and say so. Don't keep the paragraph.

## The test

A sentence stays only when it does one of these:

- It tells the user what to do now. "Tick at least one folder."
- It reports a state the user cannot see any other way. "You are offline". "Not saved yet. Trying again…"
- It names who or what an action will affect, before the user confirms it. The list of people who will be told about a changed meeting.
- It says in a few words why a control is locked or disabled. "Too long to edit."

Then ask whether a shipped app of the same kind shows such a line in that place. Mail clients show the answer buttons of an invitation with no sentence under them, so "Your answer is sent to the organizer." goes.

## What not to touch

- Titles, field labels, button names, menu items and column headers.
- Sample content: the mail bodies, people, events and numbers that fill the screen.
- Error messages that say what happened and what to do. Shorten them, don't remove them.
- Text the law or the platform requires.
- Notes that live outside the screen, in a README or a spec.

Cut means gone. Don't move the sentence into a tooltip, an info icon or a "Learn more" link, and don't replace it with a shorter sentence that says the same thing.

## Patterns to detect and fix

### Explaining

1. **How it works.** "Search runs on this computer, across everything synced from both accounts." "Only folders in this email's account are offered." The user sees the result and does not need the mechanism. Remove.
2. **Where it is stored.** "This list is built on this computer from the mail you have sent and received." "The folder is renamed on the server too." Remove.
3. **How the vendor or the back end behaves.** "Microsoft tells the attendees itself whenever such an event is saved." A dialog is the question, the people it affects and the buttons. Remove every line about what a service does on its own.
4. **Reassurance and promises.** "Nothing is deleted for good from this app." "It is safe in Drafts." "Nothing here runs until you approve it." "Claude never writes or sends email." The design keeps the promise by how it behaves. Remove.
5. **Disclaimers on generated content.** "Summaries are written by Claude from the emails in scope. Check the source." Remove from every screen.
6. **What happens next or later.** "Your browser opens so you can sign in with Google." "A run missed while the app was closed happens once at next launch." "You can leave this page." Remove. Keep the first sentence when it is a state: "Not connected yet."
7. **Page subtitles.** "Every automated action, newest first. Each one can be undone." The title and the content already say it. A page has a title and no subtitle.
8. **Help text that restates the control.** A paragraph under a checkbox that explains what ticking it does. The label stands alone. If the label is unclear, fix the label.
9. **Notes to the reviewer.** "Every kind of card is shown." "Shown above the form on Ask, and above every Claude page." Text about the mockup never sits inside the screen. Put it in the artboard's title or metadata, or drop it.

### State and status

10. **Progress said twice.** "Creating the folder on the server…" beside a button that reads "Creating…". Keep the button.
11. **Nothing to report.** "Nothing else is in your calendar at that time." Show the line only when there is something to say, such as a conflict. A line that is always there also reads as part of the thing next to it.
12. **Machinery status in the chrome.** "Sorter: online" in the status bar of every window. The state of a background service belongs in settings, on the row where it is configured. The chrome shows it only when the user has to act.
13. **Over-specific status.** "Saved on this computer." becomes "Saved." "Not saved yet: the store is busy with a sync. Your change is kept here" becomes "Not saved yet. Trying again…". Say the state, never the cause inside the program.

### Wording

14. **Empty states.** A title, plus at most one line that says what to do. "Their details and your recent mail with them show here." becomes "No person selected" with "Select a person to view your recent conversations." "No mail with them is on this computer." becomes "No recent conversations". An empty state with nothing to do is the title alone.
15. **Links that describe instead of act.** "From people you have exchanged mail with. Open contacts" becomes the link "Select from contacts".
16. **Instructions at the bottom.** "Tick at least one folder, or cancel to keep the scope as it was." under the list becomes "Tick at least one folder." under the title, where the user reads before choosing. Drop the half that explains Cancel.
17. **A second sentence.** When the first sentence states the fact and the second explains it, cut the second.

## Finding it

Search the strings for sentences whose subject is the app, the server, a vendor or the assistant, written in the general present ("is kept", "are matched", "stays", "runs"). These phrases turn up most: "on this computer", "on the server", "too", "never", "nothing is", "for good", "safe", "until you", "so you can", "on its own", "as usual", "the first time".
