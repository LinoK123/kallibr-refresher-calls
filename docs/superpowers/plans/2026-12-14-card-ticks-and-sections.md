# Card page: tick boxes and status sections — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** the card table splits into collapsible status sections, and the holder can tick refreshers to apply an outcome to or copy for email.

**Architecture:** site only (`index.html`). Pure helpers in `RC` (tested); `drawCardTable` draws sections; `S.cardView.ticked` holds ticks; collapsed sections in localStorage.

**Tech Stack:** plain JS/CSS; `node --test tests/site`.

**Spec:** `docs/superpowers/specs/2026-12-14-card-ticks-and-sections-design.md`

## Global Constraints

- Browser storage wrapped in try/catch; the page works without it (defaults: Won, Lost, Out of window collapsed).
- Publishing is `git push origin main` (owner approved the design).

## Review Focus

1. A student split across two sections: each Courses ▸ opens its own history row.
2. Ticks on rows hidden by filters still apply, and the label says how many are hidden.
3. Nothing ticked + a collapsed Pending section: the bulk box must not fill the hidden Pending rows.
4. Out-of-window rows get no tick box and never land in Not called or Pending.
5. Saving clears the ticks; a non-holder sees no tick boxes.

---

### Task 1: sections and ticks

**Produces:**
- `RC.sectionOf(line) -> 'not_called'|'pending'|'won'|'lost'|'out'` (`'out'` when `in_window === false`).
- `RC.CARD_SECTIONS`: `[[key, label], …]` in display order.
- `RC.splitSections(groups) -> [{ key, label, count, groups }]`: non-empty sections in order; each group keeps its fields with `rows` narrowed to the section; group order kept.
- `RC.keepRows(groups, keep) -> groups`: rows filtered by `keep(row)`, groups left empty dropped.

- [ ] Failing tests: `sectionOf`; `splitSections splits a student across sections and keeps order` (student 1: Heights pending + Confined Space not called; student 2: Heights not called out of window; student 3: won → sections not_called [1], pending [1], won [3], out [2], counts 1/1/1/1, student 1's `openCount` 2 in both); `keepRows drops students left empty`.
- [ ] Implement and export. Draw: header tbody per section (`data-act="card-section"`, `aria-expanded`, count; tick-all on Not called / Pending when the holder has the card and it is open), student blocks only for open sections; tick column for the holder; history row id `${section}:${contact_id}`.
- [ ] Ticks: `.line-tick` / `.section-tick` change handlers, `updateTickUI()` (apply label and hint, tick-all checked/indeterminate); apply-all fills ticked ids (via `S.cardView.sel`) or open rows shown; Copy for email uses `keepRows`; save clears ticks.
- [ ] Site and push tests pass; README card bullet; commit, push, check a card in Chrome (sections, collapse, tick, tick all, label; no outcome saved).
