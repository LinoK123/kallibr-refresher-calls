-- Refreshers held leaves out cards with nothing open (owner's request, 4 Dec 2026).
-- A held card whose refreshers are all won, lost or out of the window drops off every list in the tool
-- (v_cards.open_lines = 0) until the nightly auto-release, so it isn't on anyone's plate and no longer
-- counts here. "Open" is v_cards' rule: Not called or Pending, and still in the window.
create or replace function held_refreshers()
returns table(staff_id uuid, refreshers int, not_called int)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
begin
  if not is_staff() then raise exception 'not staff' using errcode = '42501'; end if;
  return query
  select s.id,
         count(l.id)::int,
         (count(l.id) filter (where l.status = 'not_called'))::int
    from staff s
    left join cards c     on c.claimed_by = s.id
                         and exists (select 1 from students so join lines lo on lo.contact_id = so.contact_id
                                      where so.card_key = c.card_key and lo.in_window
                                        and lo.status in ('not_called', 'pending'))
    left join students st on st.card_key = c.card_key
    left join lines l     on l.contact_id = st.contact_id and l.in_window
   where s.active
   group by s.id
   order by s.full_name;
end;
$$;

revoke execute on function held_refreshers() from public, anon, authenticated, service_role;
grant execute on function held_refreshers() to authenticated;
