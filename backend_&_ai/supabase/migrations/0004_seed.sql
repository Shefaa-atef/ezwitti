-- AI-assisted change: The only way to change data. Each function checks the caller's role and applies one transaction atomically, with row locks so a code can never be used twice.
--
-- Business-rule failures are raised as the exception message, using the same
-- names as the app's FlowError: invalid, used, expired, wrongRestaurant,
-- noInventory, noAllowance, mealUnavailable, paymentUnconfirmed,
-- invalidQuantity, closed, forbidden, profileMissing.

create extension if not exists pgcrypto with schema extensions;

-- ---------------------------------------------------------------- helpers

-- Start of the current allowance period: the calendar month in Amman.
create or replace function public.current_period_start()
returns timestamptz
language sql stable
set search_path = public
as $$
  select date_trunc('month', now() at time zone 'Asia/Amman') at time zone 'Asia/Amman';
$$;

-- Six characters from ABCDEFGHJKLMNPQRSTUVWXYZ23456789 (no 0/O, 1/I).
-- 256 is a multiple of 32, so byte % 32 picks each letter evenly.
create or replace function public.generate_short_code()
returns text
language plpgsql volatile
set search_path = public, extensions
as $$
declare
  alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  bytes bytea;
  result text;
begin
  loop
    bytes := extensions.gen_random_bytes(6);
    result := '';
    for i in 0..5 loop
      result := result || substr(alphabet, (get_byte(bytes, i) % 32) + 1, 1);
    end loop;
    exit when not exists (select 1 from public.meal_codes where short_code = result);
  end loop;
  return result;
end;
$$;

-- The caller's profile, which must have the given role.
create or replace function public.require_role(p_role public.app_role)
returns public.profiles
language plpgsql stable security definer
set search_path = public
as $$
declare
  me public.profiles;
begin
  if auth.uid() is null then
    raise exception 'forbidden';
  end if;
  select * into me from public.profiles where id = auth.uid();
  if not found then
    raise exception 'profileMissing';
  end if;
  if me.role <> p_role then
    raise exception 'forbidden';
  end if;
  return me;
end;
$$;

-- Meals a guest may still collect this period.
create or replace function public.guest_allowance_left(p_guest uuid)
returns integer
language sql stable security definer
set search_path = public
as $$
  select greatest(
    0,
    p.allowance_per_period - coalesce((
      select sum(e.quantity) from public.meal_events e
      where e.guest_id = p.id
        and e.purpose = 'redemption'
        and e.created_at >= public.current_period_start()
    ), 0)
  )::integer
  from public.profiles p
  where p.id = p_guest;
$$;

create or replace function public.code_json(c public.meal_codes)
returns json
language sql stable security definer
set search_path = public
as $$
  select json_build_object(
    'id', c.id,
    'short_code', c.short_code,
    'purpose', c.purpose,
    'restaurant_id', c.restaurant_id,
    'meal_slug', (select m.slug from public.meals m where m.id = c.meal_id),
    'quantity', c.quantity,
    'expires_at', c.expires_at
  );
$$;

create or replace function public.event_json(e public.meal_events)
returns json
language sql stable security definer
set search_path = public
as $$
  select json_build_object(
    'id', e.id,
    'purpose', e.purpose,
    'restaurant_id', e.restaurant_id,
    'meal_slug', (select m.slug from public.meals m where m.id = e.meal_id),
    'quantity', e.quantity,
    'created_at', e.created_at
  );
$$;

create or replace function public.profile_json(p public.profiles)
returns json
language sql stable security definer
set search_path = public
as $$
  select json_build_object(
    'id', p.id,
    'role', p.role,
    'full_name', p.full_name,
    'phone', p.phone,
    'restaurant_id', p.restaurant_id,
    'allowance_per_period', p.allowance_per_period,
    'allowance_left', public.guest_allowance_left(p.id),
    'notify_codes', p.notify_codes,
    'notify_activity', p.notify_activity,
    'notify_nearby', p.notify_nearby,
    'give_anonymously', p.give_anonymously,
    'share_first_name', p.share_first_name
  );
$$;

-- ---------------------------------------------------------------- profile

create or replace function public.get_my_profile()
returns json
language plpgsql stable security definer
set search_path = public
as $$
declare
  me public.profiles;
begin
  if auth.uid() is null then
    raise exception 'forbidden';
  end if;
  select * into me from public.profiles where id = auth.uid();
  if not found then
    raise exception 'profileMissing';
  end if;
  return public.profile_json(me);
end;
$$;

-- Creates or updates the caller's profile. Null preference arguments keep
-- the stored value (or the private default on first save).
create or replace function public.upsert_my_profile(
  p_role public.app_role,
  p_full_name text,
  p_phone text,
  p_notify_codes boolean default null,
  p_notify_activity boolean default null,
  p_notify_nearby boolean default null,
  p_give_anonymously boolean default null,
  p_share_first_name boolean default null
)
returns json
language plpgsql volatile security definer
set search_path = public
as $$
declare
  me public.profiles;
  -- TODO(restaurant onboarding): link staff to their own restaurant once
  -- restaurant registration exists. For the demo every restaurant account
  -- works for Dar Ezwitti (id 1).
  demo_restaurant constant bigint := 1;
begin
  if auth.uid() is null then
    raise exception 'forbidden';
  end if;
  insert into public.profiles as p (
    id, role, full_name, phone, restaurant_id,
    notify_codes, notify_activity, notify_nearby,
    give_anonymously, share_first_name
  ) values (
    auth.uid(), p_role, coalesce(p_full_name, ''), coalesce(p_phone, ''),
    case when p_role = 'restaurant' then demo_restaurant end,
    coalesce(p_notify_codes, true), coalesce(p_notify_activity, true),
    coalesce(p_notify_nearby, false), coalesce(p_give_anonymously, true),
    coalesce(p_share_first_name, false)
  )
  on conflict (id) do update set
    role = excluded.role,
    full_name = excluded.full_name,
    phone = excluded.phone,
    restaurant_id = case
      when excluded.role = 'restaurant' then coalesce(p.restaurant_id, demo_restaurant)
    end,
    notify_codes = coalesce(p_notify_codes, p.notify_codes),
    notify_activity = coalesce(p_notify_activity, p.notify_activity),
    notify_nearby = coalesce(p_notify_nearby, p.notify_nearby),
    give_anonymously = coalesce(p_give_anonymously, p.give_anonymously),
    share_first_name = coalesce(p_share_first_name, p.share_first_name),
    updated_at = now()
  returning * into me;
  return public.profile_json(me);
end;
$$;

-- ------------------------------------------------------- 1. guest gets a code

create or replace function public.issue_guest_code(
  p_restaurant_id bigint,
  p_meal_slug text
)
returns json
language plpgsql volatile security definer
set search_path = public
as $$
declare
  me public.profiles := public.require_role('guest');
  r public.restaurants;
  m public.meals;
  stock integer;
  code public.meal_codes;
begin
  select * into r from public.restaurants where id = p_restaurant_id;
  if not found then
    raise exception 'invalid';
  end if;
  if not r.is_open then
    raise exception 'closed';
  end if;
  select * into m from public.meals where restaurant_id = r.id and slug = p_meal_slug;
  if not found or not m.available then
    raise exception 'mealUnavailable';
  end if;
  select available into stock from public.inventory where restaurant_id = r.id;
  if coalesce(stock, 0) <= 0 then
    raise exception 'noInventory';
  end if;
  if public.guest_allowance_left(me.id) <= 0 then
    raise exception 'noAllowance';
  end if;
  -- One active meal code per guest: a new code retires the previous one.
  update public.meal_codes set expires_at = now()
  where issued_by = me.id and purpose = 'redemption'
    and used_at is null and expires_at > now();
  insert into public.meal_codes (short_code, purpose, restaurant_id, meal_id, quantity, issued_by, expires_at)
  values (public.generate_short_code(), 'redemption', r.id, m.id, 1, me.id, now() + interval '5 minutes')
  returning * into code;
  return public.code_json(code);
end;
$$;

-- ------------------------- 2. restaurant confirms payment -> code for sponsor

create or replace function public.confirm_sponsorship(
  p_quantity integer,
  p_payment_received boolean
)
returns json
language plpgsql volatile security definer
set search_path = public
as $$
declare
  me public.profiles := public.require_role('restaurant');
  r public.restaurants;
  code public.meal_codes;
begin
  if me.restaurant_id is null then
    raise exception 'forbidden';
  end if;
  if p_payment_received is not true then
    raise exception 'paymentUnconfirmed';
  end if;
  if p_quantity is null or p_quantity < 1 or p_quantity > 50 then
    raise exception 'invalidQuantity';
  end if;
  select * into r from public.restaurants where id = me.restaurant_id;
  if not found or not r.is_open then
    raise exception 'closed';
  end if;
  insert into public.meal_codes (short_code, purpose, restaurant_id, quantity, issued_by, expires_at)
  values (public.generate_short_code(), 'sponsorship', r.id, p_quantity, me.id, now() + interval '5 minutes')
  returning * into code;
  return public.code_json(code);
end;
$$;

-- --------------------------- 3. sponsor scans/types code -> meals added

create or replace function public.complete_sponsorship(p_short_code text)
returns json
language plpgsql volatile security definer
set search_path = public
as $$
declare
  me public.profiles := public.require_role('sponsor');
  code public.meal_codes;
  event public.meal_events;
begin
  -- The row lock makes a second scan wait, then see used_at and fail.
  select * into code from public.meal_codes
  where short_code = upper(p_short_code)
  for update;
  if not found or code.purpose <> 'sponsorship' then
    raise exception 'invalid';
  end if;
  if code.used_at is not null then
    raise exception 'used';
  end if;
  if code.expires_at <= now() then
    raise exception 'expired';
  end if;
  if not exists (select 1 from public.restaurants where id = code.restaurant_id and is_open) then
    raise exception 'closed';
  end if;
  update public.meal_codes set used_at = now(), used_by = me.id where id = code.id;
  insert into public.inventory (restaurant_id, available)
  values (code.restaurant_id, code.quantity)
  on conflict (restaurant_id) do update
    set available = public.inventory.available + excluded.available, updated_at = now();
  insert into public.meal_events (purpose, restaurant_id, quantity, sponsor_id, code_id)
  values ('sponsorship', code.restaurant_id, code.quantity, me.id, code.id)
  returning * into event;
  return public.event_json(event);
end;
$$;

-- ------------------------ 4. restaurant scans/types guest code -> meal served

create or replace function public.redeem_guest_code(p_short_code text)
returns json
language plpgsql volatile security definer
set search_path = public
as $$
declare
  me public.profiles := public.require_role('restaurant');
  code public.meal_codes;
  stock integer;
  event public.meal_events;
begin
  if me.restaurant_id is null then
    raise exception 'forbidden';
  end if;
  select * into code from public.meal_codes
  where short_code = upper(p_short_code)
  for update;
  if not found or code.purpose <> 'redemption' then
    raise exception 'invalid';
  end if;
  if code.used_at is not null then
    raise exception 'used';
  end if;
  if code.expires_at <= now() then
    raise exception 'expired';
  end if;
  if code.restaurant_id <> me.restaurant_id then
    raise exception 'wrongRestaurant';
  end if;
  if not exists (select 1 from public.restaurants where id = code.restaurant_id and is_open) then
    raise exception 'closed';
  end if;
  if not exists (select 1 from public.meals where id = code.meal_id and available) then
    raise exception 'mealUnavailable';
  end if;
  select available into stock from public.inventory
  where restaurant_id = code.restaurant_id
  for update;
  if coalesce(stock, 0) <= 0 then
    raise exception 'noInventory';
  end if;
  if public.guest_allowance_left(code.issued_by) <= 0 then
    raise exception 'noAllowance';
  end if;
  update public.meal_codes set used_at = now(), used_by = me.id where id = code.id;
  update public.inventory set available = available - 1, updated_at = now()
  where restaurant_id = code.restaurant_id;
  insert into public.meal_events (purpose, restaurant_id, meal_id, quantity, guest_id, code_id)
  values ('redemption', code.restaurant_id, code.meal_id, 1, code.issued_by, code.id)
  returning * into event;
  return public.event_json(event);
end;
$$;

-- ---------------------------------------------------------------- access

-- Supabase grants new functions to anon and authenticated by default.
-- Helpers stay internal; only the actions below are callable, and only
-- by signed-in users.
revoke execute on function
  public.current_period_start(),
  public.generate_short_code(),
  public.require_role(public.app_role),
  public.guest_allowance_left(uuid),
  public.code_json(public.meal_codes),
  public.event_json(public.meal_events),
  public.profile_json(public.profiles),
  public.get_my_profile(),
  public.upsert_my_profile(public.app_role, text, text, boolean, boolean, boolean, boolean, boolean),
  public.issue_guest_code(bigint, text),
  public.confirm_sponsorship(integer, boolean),
  public.complete_sponsorship(text),
  public.redeem_guest_code(text)
from public, anon, authenticated;

grant execute on function
  public.get_my_profile(),
  public.upsert_my_profile(public.app_role, text, text, boolean, boolean, boolean, boolean, boolean),
  public.issue_guest_code(bigint, text),
  public.confirm_sponsorship(integer, boolean),
  public.complete_sponsorship(text),
  public.redeem_guest_code(text)
to authenticated;
