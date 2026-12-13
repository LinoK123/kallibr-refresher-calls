# My cards: "No logs yet" — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** a third My cards view listing held, open cards with nothing logged since their holder took them.

**Architecture:** `v_cards` gains `last_log_at` (migration 0013); a pure `RC.noLogCards` picks the cards; `renderMine` adds the option.

**Tech Stack:** Postgres view; plain JS page; `node --test tests/site`.

**Spec:** `docs/superpowers/specs/2026-12-14-my-cards-no-logs-yet-design.md`

## Global Constraints

- Only the live project exists: never run `supabase/tests` against it. Apply by hand, checked in-transaction.
- Publishing is `git push origin main` (approved with the design).

## Review Focus

1. A card logged only by an earlier holder must show under No logs yet.
2. Timestamps with different fractional digits must compare as times, not strings.
3. A finished card with no logs must not show (it belongs under Finished).
4. Existing `v_cards` columns must be unchanged for every card after 0013.
5. A non-staff user must still see no cards.

---

### Task 1: `last_log_at` on v_cards (0013)

**Produces:** `v_cards.last_log_at timestamptz` (null when the card has no logs), last column.

- [ ] Write `supabase/migrations/0013_v_cards_last_log.sql`: `create or replace view` with 0005's body plus a `last_log` CTE (`max(called_at)` per `card_key`), left-joined; restate the grants.
- [ ] Add `test_v_cards_last_log_at` to `supabase/tests/test_reporting.py` (not run: there is no test database).
- [ ] Apply to live with the checks in the design; commit only if they all hold. README "Database changes" entry.

### Task 2: the No logs yet option

**Consumes:** `v_cards.last_log_at`. **Produces:** `RC.noLogCards(cards, who, todayIso) -> card[]`: `RC.heldCards(cards, who, todayIso)` (so open cards only, same order) kept when `!last_log_at`, or when `claimed_at` is set and `Date.parse(last_log_at) < Date.parse(claimed_at)`.

- [ ] Failing test `noLogCards: held open cards with nothing logged since taken`: cards `never` (u1, open, no log), `before` (u1, log before claimed_at), `after` (u1, log after), `done` (u1, open 0, no log), `free` (unheld, no log), `u2-never` (u2). `'u1'` → `['never', 'before']` in heldCards order; `'all'` includes `u2-never`; a log at `...:00.5+00:00` against claimed `...:00.123456+00:00` counts as after.
- [ ] Implement and export; switch gets `['nolog', 'No logs yet N']` between the two; the view keeps every filter; own subtitle and empty state.
- [ ] Site and push tests pass; README My cards bullet; commit, push, check live in Chrome.
