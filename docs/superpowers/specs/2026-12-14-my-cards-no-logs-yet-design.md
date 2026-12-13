# My cards: "No logs yet" (short design)

**Status:** approved by the owner, 14 Dec 2026.

## Why

The owner wants to see which cards people have taken but not started. On 14 Dec 2026, 387 held cards with
something open had nothing logged since their holder took them (Ben Palmer 158 of 158).

## Goals

- The My cards switch gets a middle option: **Open cards · No logs yet · Finished**, each with its count.
- **No logs yet**: held cards with something open (`open_lines > 0`) where nothing has been saved since the
  current holder took or was assigned the card (`claimed_at`). A phone call and a ✉️ No call update both count
  as a log; a log saved by an earlier holder does not. It is a subset of Open cards.
- It behaves like Open cards: the same filters, sorting, paging and order, and it follows **Assigned to**.

## Non-goals

No change to the Queue, People, Dashboard, auto-release or what counts as a call logged.

## Approaches

- **Chosen: a column on `v_cards`.** Migration `0013` adds `last_log_at` (the latest `call_logs.called_at` for
  the card, anyone's), appended last so the view's other columns, grants and `security_invoker` stay as they
  are. The page already reads `v_cards`.
- Rejected: the page downloads every call log on each refresh (710 rows today, growing daily).

## How it ships

Apply `0013` to live in one transaction and check before saving: as a signed-in manager, every existing column
is unchanged for every card, `last_log_at` matches an independent count from the tables, a non-staff user
still sees no cards and the anon key is still refused. Then publish the page.
