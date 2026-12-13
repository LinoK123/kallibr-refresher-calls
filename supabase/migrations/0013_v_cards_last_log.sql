-- v_cards gains last_log_at: when anything was last saved on the card (a call or a no-call update, by anyone),
-- null if nothing ever was (owner's request, 14 Dec 2026). My cards' "No logs yet" compares it with claimed_at.
-- The view is otherwise 0005's. The new column goes last, so create or replace keeps the existing columns,
-- their order, the grants and security_invoker; call_logs is read under its own row-level security.
create or replace view v_cards with (security_invoker = true) as
with open_lines as (
  select s.card_key, l.contact_id, l.due_date, l.location, l.refresher_type, l.tentative
    from lines l
    join students s on s.contact_id = l.contact_id
   where l.status in ('not_called', 'pending') and l.in_window
), agg as (
  select card_key,
         count(distinct contact_id)::int                          as students,
         count(*)::int                                            as open_lines,
         count(*) filter (where due_date < sydney_today())::int   as overdue_lines,
         min(due_date)                                            as earliest_due,
         array_agg(distinct location) filter (where location is not null) as locations,
         array_agg(distinct refresher_type)                       as types,
         bool_or(tentative)                                       as has_tentative
    from open_lines
   group by card_key
), org_open as (
  select c.org_key, count(*)::int as n
    from cards c join agg a on a.card_key = c.card_key
   where c.org_key is not null and a.open_lines > 0
   group by c.org_key
), last_log as (
  select card_key, max(called_at) as last_log_at
    from call_logs
   group by card_key
)
select c.card_key, c.kind, c.target_contact_id, c.target_name, c.org_name, c.org_key,
       c.claimed_by, st.full_name as claimed_by_name, c.claimed_at, c.callback_on, c.do_not_call,
       coalesce(a.students, 0)          as students,
       coalesce(a.open_lines, 0)        as open_lines,
       coalesce(a.overdue_lines, 0)     as overdue_lines,
       a.earliest_due,
       coalesce(a.locations, '{}')      as locations,
       coalesce(a.types, '{}')          as types,
       coalesce(a.has_tentative, false) as has_tentative,
       (coalesce(o.n, 0) - case when coalesce(a.open_lines, 0) > 0 then 1 else 0 end)::int as sibling_cards,
       lg.last_log_at
  from cards c
  left join agg a on a.card_key = c.card_key
  left join org_open o on o.org_key = c.org_key
  left join staff st on st.id = c.claimed_by
  left join last_log lg on lg.card_key = c.card_key;

revoke all on v_cards from public, anon, authenticated, service_role;
grant select on v_cards to authenticated;
