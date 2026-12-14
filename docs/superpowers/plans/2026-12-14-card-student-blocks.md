# Card page: one block per student — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** a student's refresher rows on a card read as one block.

**Architecture:** site only (`index.html`): one `tbody` per student, a spanning name cell, CSS for the block; a pure label helper in `RC`.

**Tech Stack:** plain JS/CSS; `node --test tests/site`.

**Spec:** `docs/superpowers/specs/2026-12-14-card-student-blocks-design.md`

## Global Constraints

- Publishing is `git push origin main` (owner picked the design; publishing has gone with each approval).

## Review Focus

1. A student filtered down to one visible row still shows the badge (it describes all open refreshers).
2. The Courses ▸ toggle still finds and shows the right history row.
3. Three open refreshers say "Due for all 3".
4. An empty or fully filtered table still shows its message.
5. Sorting by refresher, due or status keeps each student's rows together.

---

### Task 1: student blocks

**Produces:** `groupLines` groups gain `openCount` (open refreshers, whatever the filters); `RC.dueForLabel(n) -> string`: `''` below 2, `'Due for both'` at 2, `` `Due for all ${n}` `` from 3.

- [ ] Failing tests: `groupLines counts open refreshers` (the existing LINES fixture: student 1 → 2, others → 1); `dueForLabel` (0 → '', 1 → '', 2 → 'Due for both', 3 → 'Due for all 3').
- [ ] Implement; render each group as `<tbody class="student-block[ multi]">` with the name cell `rowspan` = visible rows, badge from `dueForLabel(g.openCount)` under the name; CSS: no inner lines, 1.5px line between blocks, left bar on `.multi .student-cell`, block hover.
- [ ] Site and push tests pass; spec line 179; commit, push, check a card with a two-refresher student in Chrome.
