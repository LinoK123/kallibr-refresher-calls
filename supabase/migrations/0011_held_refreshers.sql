-- What's on each person's plate right now (owner's request, 4 Dec 2026), for the Dashboard's team table.
-- Per active team member: refreshers on the cards they hold now that are still in the 3-year window (any
-- status), and how many of those are still Not called. Right-now figures: no period. Zeros for people holding
-- nothing. A new function, so team_stats (also used by the People page) is unchanged.

create function held_refreshers()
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
    left join students st on st.card_key = c.card_key
    left join lines l     on l.contact_id = st.contact_id and l.in_window
   where s.active
   group by s.id
   order by s.full_name;
end;
$$;

revoke execute on function held_refreshers() from public, anon, authenticated, service_role;
grant execute on function held_refreshers() to authenticated;
