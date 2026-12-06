-- AI-assisted change: Restores authenticated app reads and staff menu writes through the existing row-level policies.

grant select on public.profiles, public.restaurants, public.inventory,
  public.meal_codes, public.meal_events to authenticated;
grant select, insert, update, delete on public.meals, public.menus to authenticated;
grant select, insert, delete on public.menu_meals to authenticated;
grant usage on sequence public.meals_id_seq, public.menus_id_seq to authenticated;
