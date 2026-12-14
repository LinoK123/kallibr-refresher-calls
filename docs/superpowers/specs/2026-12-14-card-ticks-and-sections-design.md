# Card page: tick boxes and status sections (short design)

**Status:** approved by the owner, 14 Dec 2026 (Out of window kept as a collapsed section).

## Why

On a card already worked, new students come in as they fall due. The owner wants to act on a group (say the
Not called ones) or a handful, not all or nothing; and to hide Won and Lost, review Pending, or work Not called.

## Design

- **Sections** in this order: Not called · Pending · Won · Lost · Out of window, each a heading with its count
  that collapses or opens it. Won, Lost and Out of window start collapsed; the browser remembers the choice for
  every card. Empty sections don't show. **Out of window** holds refreshers whose last course is more than 3 years
  old (`in_window = false`), whatever their status; they can't be logged.
- A refresher sits in the section for its own status, so a student with one Pending and one Not called refresher
  shows in both, still as a block with their "Due for …" badge. Sorting and filters work inside the sections.
- **Tick boxes** (for the card's holder): a box on every refresher that can be logged, and a **tick all** box on
  the Not called and Pending headings for the rows they show.
- With anything ticked, the bulk box reads **Apply one outcome to the N ticked** and fills just those; with nothing
  ticked it fills every open refresher shown, as now (collapsed sections count as not shown).
- **📋 Copy for email** copies just the ticked refreshers when any are ticked, otherwise every open one shown.
- Saving the call clears the ticks.

## Approaches

- **Chosen:** sections by each refresher's status, with tick boxes.
- Rejected: sections by student (each student kept whole) — a mixed student would sit in one section while
  half their refreshers belong in another, which breaks "tick all Not called".
- Rejected: hiding Out of window entirely — a call already logged on one would vanish from the card's table.
