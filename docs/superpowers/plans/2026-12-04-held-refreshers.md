# What's On Each Person's Plate Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The Dashboard team table drops Win rate and shows, after Cards taken, each person's Refreshers held and Not called, right now.

**Architecture:** A new security-definer function, `held_refreshers()` (migration `0011`), counts in-window refreshers on each active person's held cards. It goes live first, checked inside its own transaction. The Dashboard then calls it next to `team_stats` and joins the two on `staff_id` with a pure `RC` function.

**Tech Stack:** Postgres plpgsql, psycopg (applying to live), vanilla JS in `index.html`, the Node test runner.

**Spec:** `docs/superpowers/specs/2026-12-04-held-refreshers-design.md` (changes section 5.8 of the main spec)

## Global Constraints

- **Refreshers held:** `lines` with `in_window`, on students whose card has `claimed_by` = that person. Every status counts.
- **Not called:** the subset with `status = 'not_called'`.
- **Right now:** the two figures ignore the This week / This month / All time switch.
- **Active staff only:** one row each, with zeros for people holding nothing.
- **`team_stats` is not changed.** The People page and the Monday report keep their win rate.
- **Access:** only signed-in active staff can read it. `anon` and non-staff are refused, the same as `team_stats`.
- **Release order:** `0011` goes live before the page that calls it is published.
- **Live only:** `pjxceqwzxruuunbhgbfo` is the only project. Never run `supabase/tests`.
- **Copy:** Australian English. Headers: `Refreshers held`, `Not called`.

## Review Focus

1. **Someone holding no cards** shows 0 and 0, not a blank. *(SQL left join check in Task 1; test in Task 2.)*
2. **The period switch** leaves the two columns unchanged. *(Checked on the live site in Task 2.)*
3. **`held_refreshers()` failing,** or not live yet: those two columns show "–" and the rest of the table still shows. *(Test in Task 2.)*
4. **Out-of-window refreshers on a held card** are not counted (Ben Palmer has 465 refreshers on his cards, but only 449 in the window). *(Compared against a fresh read-only count in Task 1.)*
5. **The anon key or a signed-in non-staff user** gets refused. *(Checked in Task 1.)*

---

### Task 1: `held_refreshers()` on live

**Files:** Create `supabase/migrations/0011_held_refreshers.sql`. Docs: the README's "Database changes" list gets a `0011` entry with the date and the check.

**Interfaces:** Produces `held_refreshers() returns table(staff_id uuid, refreshers int, not_called int)`, ordered by `full_name`, executable by `authenticated` only.

- [ ] **Step 1: Write `0011`.** It follows `team_stats` in `0005`:
  - `language plpgsql stable security definer set search_path = public`, with `#variable_conflict use_column`;
  - `if not is_staff() then raise exception 'not staff' using errcode = '42501'`;
  - the query: `staff s` (active) left join `cards c on c.claimed_by = s.id`, left join `students st on st.card_key = c.card_key`, left join `lines l on l.contact_id = st.contact_id and l.in_window`; group by `s.id`; `count(l.id)` and `count(l.id) filter (where l.status = 'not_called')`, both as `int`;
  - `revoke execute … from public, anon, authenticated, service_role`, then `grant execute … to authenticated`.
- [ ] **Step 2: A fresh read-only count** with the service key: rerun the per-person count (refreshers in window and not called on held cards), straight before applying.
- [ ] **Step 3: Apply in one transaction** with psycopg (`kallibr-refresher-test` / `db_url`, which points at live). Run `0011`. Then, still inside the transaction:
  - As the owner's staff row (`set local role authenticated`, and `request.jwt.claims` set to that staff email, read from `staff` at run time), `select * from held_refreshers()`. It must equal Step 2 for every active person, with zero rows included.
  - As `authenticated` with a non-staff email, it raises `not staff`.
  - As `anon`, permission is denied.

  Commit only if all three hold; otherwise roll back.
- [ ] **Step 4: Commit** `0011` and the README entry: `git commit -m "feat: held_refreshers() for each person's plate right now (0011)"`.

### Task 2: The Dashboard team table

**Files:** Modify `index.html` (the `RC` block and `drawTeam`). Test: `tests/site/logic.test.mjs`. Docs:
- the README's Dashboard bullet;
- the README's People bullet: its figures still match the team table, which has no win rate now;
- spec 5.8's Team table line;
- the design's status becomes approved.

**Interfaces:**
- Consumes `held_refreshers()` from Task 1.
- Produces `RC.withHeld(statsRows: object[], heldRows: object[] | null) -> object[]`. Each stats row is copied with `refreshers_held` and `not_called_held` added: the numbers from the matching `staff_id`, 0 when that person has no held row, and `null` for both when `heldRows` is `null` (the call failed).

- [ ] **Step 1: Write the failing tests:**
  - `withHeld joins held figures on staff_id`: stats `[{staff_id:'a'},{staff_id:'b'}]` and held `[{staff_id:'b',refreshers:7,not_called:3},{staff_id:'a',refreshers:2,not_called:0}]` give `a` → 2 / 0 and `b` → 7 / 3, in the stats order.
  - `withHeld: someone with no held row shows 0`: held `[]` gives 0 / 0.
  - `withHeld: a failed call leaves both blank`: `heldRows = null` gives `null` / `null`, and the other fields are kept.
- [ ] **Step 2:** Run `"C:\Program Files\nodejs\node.exe" --test tests/site`. Expected: 3 failures (`RC.withHeld is not a function`).
- [ ] **Step 3: Implement** `withHeld` and export it. In `drawTeam`:
  - call `team_stats` (with the period) and `held_refreshers` (no arguments) together; a `held_refreshers` error passes `null`;
  - columns: Team member · Cards taken · Refreshers held · Not called · Calls logged · Pending · Won · Lost (Win rate removed);
  - a `null` shows as `–`;
  - subtitle: `Cards taken, calls logged and results per team member. Refreshers held and Not called are right now, whatever the period.`
- [ ] **Step 4:** Run the site tests and `py -m pytest push/tests -q`. Expected: all pass (47 + 3 site, 127 push).
- [ ] **Step 5: Commit, publish and check:**
  - `git commit -m "feat: Dashboard team table shows each person's refreshers held and not called"`, then `git push origin main` (the owner approved publishing with the design).
  - Once GitHub Pages has updated, reload the Dashboard in the open Chrome tab. Check:
    - the columns and their order;
    - the figures match Task 1, Step 2;
    - This week / This month / All time leave the two columns unchanged;
    - Win rate is gone.
