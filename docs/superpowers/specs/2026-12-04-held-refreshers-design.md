# What's on each person's plate: design (short)

Date: 4 December 2026
Status: approved by the owner 4 December 2026 ("Approve")
Changes: spec `2026-11-18-refresher-call-tool-design.md` section 5.8 (the Dashboard's team table)

## Intent

The owner wants the Dashboard's team table to show what's on each person's plate **right now**: how many refreshers they hold, and how many of those nobody has rung about yet. The owner doesn't use the win rate on that table.

## Goals, non-goals, anti-goals

- **Goals:**
  - Win rate comes off the Dashboard team table.
  - Two columns go straight after **Cards taken**:
    - **Refreshers held:** every refresher on the cards the person holds now, still within the 3-year window. That includes ones already won or lost on those cards. *(Changed the same day at the owner's request, migration `0012`: a held card with nothing open, so hidden from every list, isn't counted.)*
    - **Not called:** how many of those are still Not called.
  - The figures as checked on 4 Dec 2026 were confirmed by the owner ("perfect"). For example, Ben Palmer 449 / 438, Richard Shi 205 / 136, and Lino Carballeiro 6 / 0.
- **Non-goals:**
  - no change to the People page or the Monday manager report (they keep their win rate);
  - no change to `team_stats` or to any other figure in the table.
- **Anti-goals:**
  - the two figures move when the This week / This month / All time switch changes (they are right-now figures);
  - the existing Dashboard or People page breaks while the change goes live.

## Approaches

1. **Count them in the database** (chosen by the owner). One fast query, with the rule in one place. Trade-off: it adds to the live database, and there's no test database.
2. Count them in the page from data staff can already read. There's no database change, but the Dashboard reads about 8,000 more rows each time it opens. Not chosen.

## Decided

**The database.** Migration `0011_held_refreshers.sql` adds a **new** function, `held_refreshers()`. It returns `(staff_id uuid, refreshers int, not_called int)`: one row per active team member, zeros included.
- It counts `lines` with `in_window`, joined through `students` to `cards` where `claimed_by` is that person; `not_called` counts those with `status = 'not_called'`.
- It's a security-definer function that refuses anyone who isn't active staff, the same way `team_stats` does, and only signed-in users can run it.
- `team_stats` is left untouched (builder's call). A separate, additive function can't break the existing table or the People page, which also use `team_stats`.

**The page.**
- The Dashboard calls `held_refreshers()` alongside `team_stats` and joins them on `staff_id`.
- The columns become: Team member · Cards taken · Refreshers held · Not called · Calls logged · Pending · Won · Lost.
- The table's subtitle says Refreshers held and Not called are right now, whatever period is chosen (builder's call on the wording).
- If `held_refreshers()` fails, those two columns show "–" and the rest of the table still works.
- The join is a pure function in the page logic (`RC`), with Node tests.

**Release order.**
1. Apply `0011` to live. Before saving it, check the function as a signed-in staff member, inside the same transaction: its numbers must match the 4 Dec figures, give or take the day's calls. Save only if they match.
2. Then publish the site by pushing to GitHub. The page that uses the function only goes up after the function exists.

**Records.** The README's Dashboard bullet and its "Database changes" list (with the date `0011` was applied), plus spec 5.8.

## Left to the builder

Exact SQL and page code, column header wording, and the Node tests (join by `staff_id`, a person missing from the held rows shows 0, and a failed call shows "–").
