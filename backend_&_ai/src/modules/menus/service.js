
import { AppError, unwrap } from '../../errors.js';
import {
  requireInt,
  requireObject,
  requireString,
  optionalString,
  optionalBoolean,
} from '../../validation.js';

const menuColumns =
  'id, restaurant_id, name_ar, name_en, description_ar, description_en, is_active, created_at, updated_at';

const mealColumns =
  'id, slug, name_ar, name_en, description_ar, description_en, image, available';

export async function listMenus(db, restaurantId) {
  const rows = unwrap(
    await db
      .from('menus')
      .select(menuColumns)
      .eq('restaurant_id', restaurantId)
      .order('id')
  );

  return rows;
}

export async function getMenu(db, restaurantId, menuId) {
  const menu = unwrap(
    await db
      .from('menus')
      .select(menuColumns)
      .eq('restaurant_id', restaurantId)
      .eq('id', menuId)
      .maybeSingle()
  );

  if (!menu) throw new AppError(404, 'notFound');

  const links = unwrap(
    await db
      .from('menu_meals')
      .select(`meals(${mealColumns})`)
      .eq('menu_id', menuId)
  );

  return {
    ...menu,
    meals: links.map((link) => link.meals).filter(Boolean),
  };
}

export async function createMenu(db, restaurantId, body) {
  requireObject(body);

  const nameAr = requireString(body.name_ar, 'name_ar');
  const nameEn = requireString(body.name_en, 'name_en');

  const descriptionAr =
    optionalString(body.description_ar, 'description_ar') || null;
  const descriptionEn =
    optionalString(body.description_en, 'description_en') || null;

  return unwrap(
    await db
      .from('menus')
      .insert({
        restaurant_id: restaurantId,
        name_ar: nameAr,
        name_en: nameEn,
        description_ar: descriptionAr,
        description_en: descriptionEn,
      })
      .select(menuColumns)
      .single()
  );
}

export async function updateMenu(db, restaurantId, menuId, body) {
  requireObject(body);

  const changes = {};

  if (body.name_ar !== undefined) {
    changes.name_ar = requireString(body.name_ar, 'name_ar');
  }

  if (body.name_en !== undefined) {
    changes.name_en = requireString(body.name_en, 'name_en');
  }

  if (body.description_ar !== undefined) {
    changes.description_ar = optionalString(body.description_ar, 'description_ar');
  }

  if (body.description_en !== undefined) {
    changes.description_en = optionalString(body.description_en, 'description_en');
  }

  const isActive = optionalBoolean(body.is_active, 'is_active');
  if (isActive !== undefined) changes.is_active = isActive;

  if (Object.keys(changes).length === 0) {
    throw new AppError(400, 'validation', { field: 'body' });
  }

  const row = unwrap(
    await db
      .from('menus')
      .update(changes)
      .eq('restaurant_id', restaurantId)
      .eq('id', menuId)
      .select(menuColumns)
      .maybeSingle()
  );

  if (!row) throw new AppError(404, 'notFound');

  return row;
}

export async function deleteMenu(db, restaurantId, menuId) {
  const row = unwrap(
    await db
      .from('menus')
      .delete()
      .eq('restaurant_id', restaurantId)
      .eq('id', menuId)
      .select('id')
      .maybeSingle()
  );

  if (!row) throw new AppError(404, 'notFound');
}

export async function addMealToMenu(db, restaurantId, menuId, mealId) {
  requireInt(mealId, 'mealId', { min: 1 });

  const menu = unwrap(
    await db
      .from('menus')
      .select('id')
      .eq('id', menuId)
      .eq('restaurant_id', restaurantId)
      .maybeSingle()
  );

  if (!menu) throw new AppError(404, 'notFound');

  const meal = unwrap(
    await db
      .from('meals')
      .select('id')
      .eq('id', mealId)
      .eq('restaurant_id', restaurantId)
      .maybeSingle()
  );

  if (!meal) throw new AppError(404, 'notFound');

  unwrap(
    await db
      .from('menu_meals')
      .insert({ menu_id: menuId, meal_id: mealId })
  );

  return { menuId, mealId };
}

export async function removeMealFromMenu(db, restaurantId, menuId, mealId) {
  const menu = unwrap(
    await db
      .from('menus')
      .select('id')
      .eq('id', menuId)
      .eq('restaurant_id', restaurantId)
      .maybeSingle()
  );

  if (!menu) throw new AppError(404, 'notFound');

  const row = unwrap(
    await db
      .from('menu_meals')
      .delete()
      .eq('menu_id', menuId)
      .eq('meal_id', mealId)
      .select('meal_id')
      .maybeSingle()
  );

  if (!row) throw new AppError(404, 'notFound');
}

export async function updateMeal(db, mealId, body) {
  requireObject(body);

  const changes = {};

  for (const field of ['name_ar', 'name_en', 'slug', 'image']) {
    if (body[field] !== undefined) {
      changes[field] = requireString(body[field], field, { maxLength: 500 });
    }
  }

  for (const field of ['description_ar', 'description_en']) {
    if (body[field] !== undefined) {
      changes[field] = optionalString(body[field], field, { maxLength: 2000 });
    }
  }

  const available = optionalBoolean(body.available, 'available');
  if (available !== undefined) changes.available = available;

  if (Object.keys(changes).length === 0) {
    throw new AppError(400, 'validation', { field: 'body' });
  }

  const row = unwrap(
    await db
      .from('meals')
      .update(changes)
      .eq('id', mealId)
      .select(mealColumns)
      .maybeSingle()
  );

  if (!row) throw new AppError(404, 'notFound');

  return row;
}

export async function deleteMeal(db, mealId) {
  const row = unwrap(
    await db
      .from('meals')
      .delete()
      .eq('id', mealId)
      .select('id')
      .maybeSingle()
  );

  if (!row) throw new AppError(404, 'notFound');
}

export async function createMeal(db, restaurantId, body) {
  requireObject(body);

  const meal = {
    restaurant_id: restaurantId,
    slug: requireString(body.slug, 'slug', { maxLength: 100 }),
    name_ar: requireString(body.name_ar, 'name_ar'),
    name_en: requireString(body.name_en, 'name_en'),
    description_ar: requireString(body.description_ar, 'description_ar', { maxLength: 2000 }),
    description_en: requireString(body.description_en, 'description_en', { maxLength: 2000 }),
    image: requireString(body.image, 'image', { maxLength: 500 }),
    available: optionalBoolean(body.available, 'available') ?? true,
  };

  return unwrap(
    await db
      .from('meals')
      .insert(meal)
      .select(mealColumns)
      .single()
  );
}
