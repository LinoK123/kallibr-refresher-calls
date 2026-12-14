# Coming up page (short design)

**Status:** approved by the owner, 14 Dec 2026.

## Why

The old backlog of people nobody contacted has likely booked elsewhere. People whose refresher falls due this month
or the next couple haven't booked yet, so they are the hottest leads. The owner wants to see them by month, grouped
by organisation and then booker.

## Design

- A new **Coming up** page under Calling, after My cards, for all staff. Look only: taking cards and logging calls
  stay on the card.
- **Months:** pills from this month to the last month the tool holds (today + 4 months, the nightly update's
  look-ahead), each with its count, plus **All coming up**. This month is picked by default. The last month reads
  "to 14 Apr" (the horizon's day) when the horizon isn't the month's last day. No months beyond the data.
- **What shows:** open refreshers only (Not called and Pending, inside the 3-year window). Won and lost are left out.
- **Grouping:** organisation (the student's), biggest first, "No organisation" last (the placeholders "Cash - Individual Participants" and "Private" count as none, owner's request the same day); within it, one group per
  booker card (name, who holds the card or "In the queue", Open card →), an organisation card as its own group,
  and students who book themselves together under **Books themselves** (each row with its own holder and card link)
  at the end. Students by earliest due, then name.
- **Filters:** refresher type, status (Not called / Pending), **Nobody has it yet** (the card is in the Queue), and a
  search across organisation, booker and student names. Totals line: refreshers · students · organisations.

## Approaches

- **Chosen:** site only. The page loads the open refreshers due from this month on (about 800) with their students,
  and groups them in the browser using the cards it already has.
- Rejected: a database view or function — a migration for no gain at this size.
- Rejected: sending further-ahead refreshers from the nightly update — the owner only wants months the tool holds.
