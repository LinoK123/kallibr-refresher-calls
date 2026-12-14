# Card page: one block per student (short design)

**Status:** approved by the owner, 14 Dec 2026.

## Why

On a card, a student with two refreshers gets two table rows with the same divider line used between
different students, and "Due for both" sits in the name column of the second row. It reads like a separate
entry. The owner wants the rows to read as one student.

## Design

- Each student is one block (`<tbody class="student-block">`): their refresher rows, then their course-history row.
- The name, **Courses ▸** and the due badge sit in one cell spanning all the student's rows, aligned to the top.
- No line between a student's own rows; a clearer line between students. A student with more than one row
  gets a soft coloured bar down the left of the name cell. Hovering highlights the whole block.
- The badge reads **Due for both** for two open refreshers and **Due for all 3** for three (it said "both"
  for three). Like today, it describes all the student's open refreshers, whatever the filters show.

## Approaches

- **Chosen: one block per student** (owner's pick).
- Rejected: keep separate rows, fade the inner line and start later rows with ↳.

## Not changing

Sorting, filters, the outcome selects, Copy for email and the course-history toggle work as they do now.
