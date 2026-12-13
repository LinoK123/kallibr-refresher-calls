# My cards: finished cards and collapsible call-backs — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** My cards can switch to the held cards with nothing open, and its Call-backs box collapses.

**Architecture:** Site only (`index.html`). Two pure helpers in the `RC` block, tested by Node; the page wires them into `renderMine`.

**Tech Stack:** Plain JS in one page; `node --test tests/site`.

**Spec:** `docs/superpowers/specs/2026-12-14-my-cards-finished-and-callbacks-design.md`

## Global Constraints

- No database change. Browser storage is wrapped in try/catch; the page works without it.
- Publishing is `git push origin main` (approved with the design).

## Review Focus

1. A finished card whose `open_lines` is missing or `0` must not appear under Open, and must appear under Finished.
2. Switching Assigned to (a person, everyone) keeps the chosen view and its counts right.
3. Hidden pill filters still set from the Open view must not empty the Finished list.
4. The collapsed heading must still show overdue and due-today counts.
5. Blocked storage (private window) must leave the box expanded and working.

---

### Task 1: Helpers, the Finished view and collapsible call-backs

**Files:** Modify `index.html`. Test: `tests/site/logic.test.mjs`. Docs: the README's My cards bullet.

**Interfaces — produces:**
- `RC.finishedCards(cards, who) -> card[]`: held cards (`claimed_by === who`, or any holder when `who === 'all'`) with no open lines (`!(open_lines > 0)`), sorted by `target_name` (en-AU), then `card_key`.
- `RC.callbackCounts(items) -> {total, overdue, today}` from `RC.callbackList` items.

- [ ] **Step 1: Failing tests**
  - `finishedCards: one person or everyone, held and nothing open, by name`: cards `b-done` (u1, open 0), `a-done` (u2, open 0), `open` (u1, open 3), `free` (unheld, open 0), `nolines` (u1, `open_lines` undefined). `'u1'` → `['b-done', 'nolines']`; `'all'` → `['a-done', 'b-done', 'nolines']`.
  - `callbackCounts adds up overdue and today`: buckets overdue, overdue, today, week, later → `{total: 5, overdue: 2, today: 1}`; `[]` → `{total: 0, overdue: 0, today: 0}`.
- [ ] **Step 2:** `node --test tests/site` → 2 failures (`is not a function`).
- [ ] **Step 3: Implement** both helpers and export them. In the page:
  - `S.mineView` (`'open'` default) and a `segButtons('mine-view', …)` row above `#mine-filters` with `Open cards N` / `Finished N` for the picked person.
  - Finished: list = `finishedCards` filtered by kind and search only; `#mine-filters` hidden; Clear filters counts kind/search only; own subtitle and empty state. `cardRow` shows `✅ Finished` in Earliest due when a card has no open lines.
  - Call-backs heading becomes a button (`data-act="mine-callbacks-toggle"`, `aria-expanded`) with a chevron, the total and overdue/today badges; the choice is kept in localStorage key `rc.mineCallbacksCollapsed`.
- [ ] **Step 4:** Site tests and `py -m pytest push/tests -q` all pass.
- [ ] **Step 5:** README My cards bullet. Commit `feat: My cards shows finished cards on a switch, and call-backs collapse`, push, check the live page in Chrome.
