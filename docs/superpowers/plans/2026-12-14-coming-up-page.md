# Coming up page — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** a Coming up page listing open refreshers by month, grouped by organisation then booker.

**Architecture:** site only (`index.html`). Pure helpers in `RC` (tested in Node); `renderComing()` loads open lines due from this month on (with their students embedded) and draws groups using `S.cards`.

**Tech Stack:** plain JS/CSS; `node --test tests/site`.

**Spec:** `docs/superpowers/specs/2026-12-14-coming-up-page-design.md`

## Global Constraints

- Look-ahead is 4 months, as `push/config.py` `LOOKAHEAD_MONTHS`; month arithmetic clamps to the month's end like `push/rules.py` `add_months`.
- Publishing is `git push origin main` (owner approved the design).

## Review Focus

1. A booker whose students sit in two organisations shows under both, each with only that organisation's students.
2. Organisation names differing only in case or spaces group together.
3. Students with no organisation group under "No organisation", last.
4. Today on the last day of a month: the last pill has no "to …" note.
5. Search matching only the organisation keeps all its students; matching one student keeps just that student.

---

### Task 1: the page

**Produces:**
- `RC.addMonths(iso, n) -> iso` (clamped to the month's end).
- `RC.comingUpMonths(lines, todayIso) -> [{ month: 'YYYY-MM', label, note, count }]`, this month to the horizon's month; `count` = open lines due that month; `note` = `to D Mon` when the horizon isn't the month's last day.
- `RC.comingUp(lines, students, cards, f, todayIso) -> { orgs, totals }`; `f = { month: 'YYYY-MM'|'all', type, status, queue, search }`. `orgs: [{ key, name, refreshers, students, groups: [{ key, kind: 'booker'|'organisation'|'self', name, card, refreshers, students: [{ contact_id, full_name, card, rows }] }] }]`; `totals: { refreshers, students, orgs }` (orgs counts named ones).

- [ ] Failing tests: `addMonths clamps to the month's end` (2026-12-14 +4 → 2027-04-14; 2026-10-31 +4 → 2027-02-28); `comingUpMonths: this month to the horizon with counts and the part-month note` (today 2026-12-14 → Dec…Apr, Apr note "to 14 Apr"; today 2026-12-31 → last note ''); `comingUp groups by organisation then booker` (case/space org merge; booker in two orgs; Books themselves last; No organisation last; biggest org first; won/lost/out-of-window and earlier months dropped); `comingUp filters` (type, status, queue, search by org / booker / student).
- [ ] Implement and export; page markup, nav item, `renderComing()` with a load ticket, click and input handlers, CSS.
- [ ] Site and push tests pass; README; commit, push, check the page on the live site in Chrome (look only).
