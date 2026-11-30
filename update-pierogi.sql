-- Aktualizacja: dania sprawdzane po formacie (do 60 pozycji, id z małych liter i myślników),
-- więc nowe dania na stronie nie wymagają już zmian w bazie.
create or replace function public.cast_vote(p_guest text, p_dishes text[])
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not (p_guest = any (array['Artur K.','Artur N.','Damian Ł.','Dominik R.','Dominik S.','Kamil K.','Łukasz K.','Michał S.','Patryk K.','Tomasz T.'])) then
    raise exception 'unknown_guest';
  end if;
  if p_dishes is null or cardinality(p_dishes) not between 1 and 60
     or exists (select 1 from unnest(p_dishes) d where d !~ '^[a-z-]{1,40}$') then
    raise exception 'bad_dishes';
  end if;

  insert into public.votes (guest, dishes) values (p_guest, p_dishes)
  on conflict (guest) do update set dishes = excluded.dishes, updated_at = now();
end;
$$;

revoke execute on function public.cast_vote(text, text[]) from public;
grant execute on function public.cast_vote(text, text[]) to anon;
