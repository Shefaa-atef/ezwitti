// AI-assisted change: Restaurant list and details with live stock, shaped like the app's Restaurant and Meal models.
import { AppError, unwrap } from '../../errors.js';

const columns =
  'id, name_ar, name_en, area_ar, area_en, price, image, latitude, longitude, ' +
  'is_original, is_open, inventory(available), ' +
  'meals(slug, name_ar, name_en, description_ar, description_en, image, available)';

export function toRestaurantResponse(row) {
  const stock = Array.isArray(row.inventory)
    ? row.inventory[0]?.available
    : row.inventory?.available;
  return {
    id: row.id,
    nameAr: row.name_ar,
    nameEn: row.name_en,
    areaAr: row.area_ar,
    areaEn: row.area_en,
    price: Number(row.price),
    image: row.image,
    latitude: row.latitude,
    longitude: row.longitude,
    original: row.is_original,
    open: row.is_open,
    available: stock ?? 0,
    meals: (row.meals ?? []).map((meal) => ({
      id: meal.slug,
      nameAr: meal.name_ar,
      nameEn: meal.name_en,
      descriptionAr: meal.description_ar,
      descriptionEn: meal.description_en,
      image: meal.image,
      available: meal.available,
    })),
  };
}

export async function listRestaurants(db) {
  const rows = unwrap(await db.from('restaurants').select(columns).order('id'));
  return rows.map(toRestaurantResponse);
}

export async function getRestaurant(db, id) {
  const row = unwrap(
    await db.from('restaurants').select(columns).eq('id', id).maybeSingle(),
  );
  if (!row) throw new AppError(404, 'notFound');
  return toRestaurantResponse(row);
}
