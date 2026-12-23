# Work a person looks at

Screens, pages, a video, a logo. Slides and laid-out documents follow `documents.md` and use only the last section here.

Tests and review can prove that such work is correct; they cannot tell that it is ugly, tiring or unprofessional. A product can pass every test and still be one its owner will not show to anyone. So the order here is different: **show early, use it, then build the rest.**

## 1. The direction, before anything is built

1. **Get a reference.** Ask the owner for one or two real products they want this to feel like. None named: `ncd:designer` picks the products people in this field already use every day. Familiar beats original for anything people work in; originality is for pages that must be remembered.
2. **`ncd:designer`, job 1,** writes `.team/product/ui-direction.md`, two pages at most: what is taken from the reference and what is not; the frame (navigation, page header, content width); density, as a number (rows visible at 1366 x 768); type sizes; what each colour means; the components; the states (loading, empty, error, very long content, no permission); how content changes; and the **words**: a short list of the field's own terms, and the ones to avoid, in every language the product speaks.
3. **One real screen.** `ncd:dev` builds the most important screen in the real stack with real data. Not a picture, not three alternatives: one screen, unless the owner asks for a choice.
4. **You and the Designer use it. Then the owner does,** at an address. Their reaction corrects `ui-direction.md`.
5. **Only then the other screens.** In `Mode: auto` too: go on with work that does not depend on the look, and when none is left, put "owner: first screen" under "Waiting" and end your turn. Say in the first announcement that the run will stop there once. When only one screen was asked for, it is delivered per the approval setting, with its address; the reaction is a correction.

An existing product already has a direction: write down what it does, and follow it.

## 2. Building

- One branch per screen or per concern (the table, the navigation, page changes). Five wishes in one branch means the first one waits for the fifth.
- Dev writes tests for behavior: what a click does, what is sent, what is refused. **No tests that pin the look before the look is approved.**
- Shared parts first: one table, one badge, one dialog, one way to load. A pattern fixed once is fixed everywhere.
- The brief carries `ui-direction.md` and the skills for this work: `frontend-design:frontend-design`, plus an installed one that fits the part (tables, a design system, motion, a framework).

## 3. Checking

- `ncd:reviewer` reads the code ∥ `ncd:designer`, job 2, uses the product ∥ `ncd:security` when the scan finds a surface, as for any medium change (`pipelines.md`, "Security"). One combined list, one fix round.
- **Then you use it.** Open every screen that changed at the address the owner will open. Click through the main path. Change tabs, filters, language, window size. Read every word on it.
- A figure, a permission or stored data behind the screen is high risk and is checked as such, on its own.

**The checklist.** These are the things people notice in the first minute and tests never catch.

| Look at | It is wrong when |
|---|---|
| Space | A table or a card leaves half the width empty, or squeezes its columns to one side; content is cut off or scrolls sideways at a common laptop size |
| Density | A list shows a handful of rows where people compare dozens; a row is three lines tall |
| Change | Anything flashes, jumps, goes blank or appears without a step in between: page change, tab, filter, language, theme, opening, closing. Watch it move: a burst of screenshots or a recording during the change, never a still before and after |
| Loading | A blank area instead of a placeholder in the shape of what is coming |
| Status | A state that matters looks like ordinary text; the same state looks different on two screens |
| Words | Casual or invented names for a serious thing; machine words, codes and keys on the screen; two languages mixed; a label that does not say what the button does |
| Repetition | The same figure three times; a sentence that explains what the table already shows; a drawing that needs a legend to be read |
| Actions | A row hides what can be done with it; leaving, deleting or signing out happens without a question |
| Fixed parts | The navigation or a side panel scrolls away or changes size when the content does |
| Alignment | Numbers off centre in their circle, icons off the line of their text, a square corner showing under a round one |
| Reach | The keyboard cannot get there, the focus cannot be seen, the contrast is too low |
| Sameness | One table behaves differently from the next |

Add a line to the project's own `ui-direction.md` each time the owner finds something this list missed.

## 4. Showing the owner

- **One fixed address for the whole project,** kept running by you, always with the latest work, merged or not. When several branches are open, merge them into a local `preview` worktree that is never pushed, and serve that.
- Say the address, what to look at first, and what is not in it yet. "I do not see any change" means they were shown the wrong version.
- Something that must be judged side by side with the reference is shown side by side.

## 5. When the owner reacts

1. **Fix the place they named first, and show it. Then every place like it.** What they say is about the kind, not the case: one table is wrong, so look at every table; one word is wrong, so read every word. Say how many places were fixed.
2. Low-risk fixes (a word, a colour, a gap) go straight in, in minutes. Do not queue them behind a larger branch.
3. Look at the result yourself, in motion, before you say it is done.
4. **The same complaint twice** means your check does not see what they see. Stop building, go back to the reference with the Designer, and find out what is really meant. Do not answer it with another round of tests.

## Slides, documents with a layout, video

Render every page or scene of the finished file to a picture and look at each: fonts embedded, nothing cut, no corner sticking out, page and slide limits kept. Name the program its reader will use when you could not try it there. Generated text is read aloud once; whatever sounds like a machine is rewritten.
