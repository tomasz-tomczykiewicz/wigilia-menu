-- Ankieta wigilijna: wklej całość w Supabase → SQL Editor → Run.
-- Odczyt: każdy widzi imię i wybrane dania.
-- Zapis: tylko przez funkcję cast_vote (imię z listy gości, dania z menu). Ponowny głos nadpisuje poprzedni.

create table if not exists public.votes (
  guest      text primary key,
  dishes     text[] not null,
  updated_at timestamptz not null default now()
);

alter table public.votes enable row level security;

grant usage on schema public to anon;
revoke all on public.votes from anon, authenticated;
grant select on public.votes to anon;

drop policy if exists "votes are public" on public.votes;
create policy "votes are public" on public.votes for select to anon using (true);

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
  if p_dishes is null or cardinality(p_dishes) = 0 or not (p_dishes <@ array[
    'barszcz','grzybowa',
    'ryba-faszerowana','karp-galareta','sandacz-galareta','losos-galareta','karp-po-zydowsku','ryba-po-grecku',
    'sledzie-olej','sledzie-smietana','sledzie-kaszubsku','sledzie-pierzynka','sledzie-wegiersku',
    'karp-saute','losos-grill',
    'pierogi','krokiety','uszka','kapusta',
    'indyk-malaga','schab-warszawsku','schab-sliwka','karkowka','bigos','pasztet',
    'salatka-jarzynowa','salatka-sledziowa','salatka-tunczyk'
  ]::text[]) then
    raise exception 'bad_dishes';
  end if;

  insert into public.votes (guest, dishes) values (p_guest, p_dishes)
  on conflict (guest) do update set dishes = excluded.dishes, updated_at = now();
end;
$$;

revoke execute on function public.cast_vote(text, text[]) from public;
grant execute on function public.cast_vote(text, text[]) to anon;
