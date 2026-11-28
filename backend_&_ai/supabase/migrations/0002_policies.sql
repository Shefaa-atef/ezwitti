-- AI-assisted change: Row-level security. Users read only their own data; nobody writes stock, codes or history directly.

alter table public.restaurants enable row level security;
alter table public.meals enable row level security;
alter table public.inventory enable row level security;
alter table public.profiles enable row level security;
alter table public.meal_codes enable row level security;
alter table public.meal_events enable row level security;

-- Restaurant information is public to signed-in users.
create policy "signed-in users read restaurants" on public.restaurants
  for select to authenticated using (true);
create policy "signed-in users read meals" on public.meals
  for select to authenticated using (true);
create policy "signed-in users read stock" on public.inventory
  for select to authenticated using (true);

-- Profiles: each user reads only their own. Writes go through
-- public.upsert_my_profile so users cannot set their own allowance or
-- restaurant link.
create policy "users read their profile" on public.profiles
  for select to authenticated using (id = auth.uid());

-- Codes: users read the codes they issued.
create policy "users read their codes" on public.meal_codes
  for select to authenticated using (issued_by = auth.uid());

-- History: the sponsor, the guest, or staff of that restaurant.
create policy "participants read history" on public.meal_events
  for select to authenticated using (
    sponsor_id = auth.uid()
    or guest_id = auth.uid()
    or restaurant_id = (
      select p.restaurant_id from public.profiles p
      where p.id = auth.uid() and p.role = 'restaurant'
    )
  );

-- No insert/update/delete policies exist, so direct writes are refused.
-- All changes happen inside the functions in 0003_functions.sql.
revoke insert, update, delete on
  public.restaurants, public.meals, public.inventory,
  public.profiles, public.meal_codes, public.meal_events
from anon, authenticated;
revoke all on
  public.restaurants, public.meals, public.inventory,
  public.profiles, public.meal_codes, public.meal_events
from anon;
