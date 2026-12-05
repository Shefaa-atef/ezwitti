-- AI-assisted change: Grants authenticated restaurant staff table privileges already constrained by the ownership policies in 0005, restoring meal and menu CRUD.

grant select, insert, update, delete on public.meals, public.menus, public.menu_meals to authenticated;
grant usage, select on all sequences in schema public to authenticated;

-- Reapply the seed as a forward migration too: projects that already recorded
-- the broken 0004 migration will not rerun it after it is corrected.
insert into public.restaurants (
  id, name_ar, name_en, area_ar, area_en, price, image,
  latitude, longitude, is_original, is_open
) values
  (1, 'عزوتي وسط البلد', 'Ezwitti Downtown', 'شارع الملك حسين، وسط البلد، عمّان', 'King Hussein Street, Downtown Amman', 1.00, 'assets/images/restaurant-ezwitti-wasat-albalad.png', 31.9532, 35.9318, true, true),
  (2, 'عزوتي سمائل', 'Ezwitti Samail', 'شارع المدرة، سمائل، عُمان', 'Al Madrah Street, Samail, Oman', 1.50, 'assets/images/restaurant-ezwitti-oman.png', 23.3030, 57.9780, true, true)
on conflict (id) do update set
  name_ar = excluded.name_ar, name_en = excluded.name_en,
  area_ar = excluded.area_ar, area_en = excluded.area_en,
  price = excluded.price, image = excluded.image,
  latitude = excluded.latitude, longitude = excluded.longitude,
  is_original = excluded.is_original, is_open = excluded.is_open;

select setval(pg_get_serial_sequence('public.restaurants', 'id'),
  greatest((select coalesce(max(id), 1) from public.restaurants), 2), true);

insert into public.meals (
  restaurant_id, slug, name_ar, name_en, description_ar, description_en, image
) values
  (1, 'qalayet-bandora', 'قلاية بندورة', 'Tomato qalayet', 'بندورة مطبوخة بزيت الزيتون مع الخبز', 'Tomatoes cooked in olive oil, with bread', 'assets/images/food-tomato-qalayet.png'),
  (1, 'foul', 'فول مدمس', 'Foul medames', 'فول بزيت الزيتون مع الخبز', 'Fava beans with olive oil and bread', 'assets/images/food-foul-medames.png'),
  (1, 'hummus', 'حمص', 'Hummus', 'حمص بالطحينة وزيت الزيتون مع الخبز', 'Hummus with tahini, olive oil and bread', 'assets/images/food-hummus.png'),
  (1, 'falafel', 'فلافل', 'Falafel', 'فلافل مع الخبز والخضار', 'Falafel with bread and vegetables', 'assets/images/falafel.png'),
  (1, 'mufarakeh', 'مفركة بطاطا', 'Potato mufarakeh', 'بطاطا مكعبة مطبوخة مع البيض', 'Diced potatoes cooked with eggs', 'assets/images/food-potato-mufarakeh.png'),
  (2, 'chicken-sandwich', 'ساندويش دجاج', 'Chicken sandwich', 'من قائمة السندويشات', 'From the sandwich menu', 'assets/images/food-chicken-sandwich.png'),
  (2, 'falafel-sandwich', 'ساندويش فلافل', 'Falafel sandwich', 'من قائمة السندويشات', 'From the sandwich menu', 'assets/images/food-falafel-sandwich.png'),
  (2, 'egg-sandwich', 'ساندويش بيض', 'Egg sandwich', 'من قائمة السندويشات', 'From the sandwich menu', 'assets/images/food-egg-sandwich.png'),
  (2, 'shawarma-mutabbaq', 'مطبق شاورما', 'Shawarma mutabbaq', 'من قائمة السندويشات', 'From the sandwich menu', 'assets/images/food-shawarma-mutabbaq.png'),
  (2, 'luqaimat', 'لقيمات', 'Luqaimat', 'من قائمة الحلويات', 'From the sweets menu', 'assets/images/food-luqaimat.png')
on conflict (restaurant_id, slug) do update set
  name_ar = excluded.name_ar, name_en = excluded.name_en,
  description_ar = excluded.description_ar, description_en = excluded.description_en,
  image = excluded.image;

insert into public.inventory (restaurant_id, available)
values (1, 18), (2, 7)
on conflict (restaurant_id) do nothing;
