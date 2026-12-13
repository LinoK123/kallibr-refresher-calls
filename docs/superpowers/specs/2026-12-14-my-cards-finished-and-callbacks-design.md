# My cards: finished cards and collapsible call-backs (short design)

**Status:** approved by the owner, 14 Dec 2026.

## Why

A held card whose refreshers are all won, lost or out of the window drops off every list until the nightly
auto-release (14 days without activity, 28 if assigned). Nobody can see it, so nobody can release it. On
14 Dec 2026 the team held 207 such cards. The owner wants My cards to be able to show them. They also want
the Call-backs box on My cards to be collapsible.

## Goals

- My cards gets an **Open cards / Finished** switch above the filters, each with its count. It starts on
  Open, which is today's page.
- **Finished** lists the held cards with nothing open (`v_cards.open_lines = 0`) for whoever **Assigned to**
  picks (one person or everyone), sorted by name. The Earliest due column reads **✅ Finished**. **Open →**
  and **Release** work as usual.
- In Finished, the state, type and due pills are hidden: they look only at open refreshers, so they would
  always empty the list. Card type, search and column sorting still work.
- The **Call-backs** heading on My cards collapses and expands the box. The heading always shows the count
  and how many are overdue or due today. Each browser remembers the choice; it starts expanded.

## Non-goals

- No database change: the page already loads every card from `v_cards`.
- No "release all finished" button. No change to the People page's call-backs, the Queue or the nav count.

## Approaches

- **Chosen: a switch between Open and Finished.** The two lists stay separate, and the filters that can't
  apply to finished cards hide.
- Rejected: finished cards added to the bottom of the usual list. With 75 finished cards someone like Peter
  would page past all his open work to reach them, and the state/type filters would silently drop them.

## Left to the builder

Copy for the empty states and the Finished subtitle; how the heading looks when collapsed.
