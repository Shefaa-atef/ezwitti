-- AI-assisted change: Starting data: the four Amman restaurants, dishes and stock the app shows today (from flutter_project/lib/features/restaurants/data/demo_restaurant_repository.dart). Safe to run twice.

insert into public.restaurants
  (id, name_ar, name_en, area_ar, area_en, price, image, latitude, longitude, is_original, is_open)
overriding system value
values
  (1, 'دار عزوتي', 'Dar Ezwitti', 'جبل اللويبدة', 'Jabal Al Lweibdeh', 2.00, 'storefront.png', 31.9590, 35.9262, true, true),
  (2, 'مذاق البلد', 'Mazaq Al Balad', 'الشميساني', 'Shmeisani', 2.50, 'chicken-rice.png', 31.9733, 35.9030, false, true),
  (3, 'فلافل الدوار', 'Falafel Al Dawwar', 'جبل عمّان', 'Jabal Amman', 1.50, 'falafel.png', 31.9500, 35.9190, false, true),
  (4, 'سفرة عمّان', 'Sofret Amman', 'الصويفية', 'Sweifieh', 3.00, 'jordanian-table.png', 31.9566, 35.8641, true, false)
on conflict (id) do nothing;

select setval(
  pg_get_serial_sequence('public.restaurants', 'id'),
  (select max(id) from public.restaurants)
);

insert into public.meals
  (restaurant_id, slug, name_ar, name_en, description_ar, description_en, image, available)
values
  (1, 'mansaf', 'منسف بلدي', 'Traditional mansaf', 'لحم، أرز، جميد وخبز شراك', 'Lamb, rice, jameed and flatbread', 'jordanian-table.png', true),
  (1, 'chicken', 'دجاج مشوي مع الأرز', 'Chicken and rice', 'دجاج مشوي، أرز، سلطة وخبز', 'Grilled chicken, rice, salad and bread', 'chicken-rice.png', true),
  (1, 'falafel-off', 'فلافل متكاملة', 'Falafel platter', 'فلافل، حمص، سلطة وخبز', 'Falafel, hummus, salad and bread', 'falafel.png', false),
  (2, 'chicken', 'دجاج مشوي مع الأرز', 'Chicken and rice', 'دجاج مشوي، أرز، سلطة وخبز', 'Grilled chicken, rice, salad and bread', 'chicken-rice.png', true),
  (2, 'mansaf', 'منسف بلدي', 'Traditional mansaf', 'لحم، أرز، جميد وخبز شراك', 'Lamb, rice, jameed and flatbread', 'jordanian-table.png', true),
  (3, 'falafel', 'وجبة فلافل متكاملة', 'Falafel meal', 'فلافل، حمص، سلطة وخبز', 'Falafel, hummus, salad and bread', 'falafel.png', true),
  (4, 'mansaf', 'منسف بلدي', 'Traditional mansaf', 'لحم، أرز، جميد وخبز شراك', 'Lamb, rice, jameed and flatbread', 'jordanian-table.png', true),
  (4, 'chicken', 'دجاج مشوي مع الأرز', 'Chicken and rice', 'دجاج مشوي، أرز، سلطة وخبز', 'Grilled chicken, rice, salad and bread', 'chicken-rice.png', true)
on conflict (restaurant_id, slug) do nothing;

insert into public.inventory (restaurant_id, available)
values (1, 18), (2, 7), (3, 12), (4, 0)
on conflict (restaurant_id) do nothing;
