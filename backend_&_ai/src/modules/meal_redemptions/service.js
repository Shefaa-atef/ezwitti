// AI-assisted change: Guest meal codes, the caller's own code status, and redemption by restaurant staff, through the issue_guest_code and redeem_guest_code database functions.
import { AppError, unwrap } from '../../errors.js';
import { requireInt, requireObject, requireString } from '../../validation.js';
import {
  normalizeShortCode,
  toCodeResponse,
  toEventResponse,
} from '../qr_codes/short_code.js';

/** Guest asks for a code for one dish at one restaurant. */
export async function issueGuestCode(db, body) {
  requireObject(body);
  const restaurantId = requireInt(body.restaurantId, 'restaurantId', { min: 1 });
  const mealId = requireString(body.mealId, 'mealId', { maxLength: 60 });
  const row = unwrap(
    await db.rpc('issue_guest_code', {
      p_restaurant_id: restaurantId,
      p_meal_slug: mealId,
    }),
  );
  return toCodeResponse(row);
}

/** The guest's unused, unexpired code, so the app can show it again. */
export async function activeGuestCode(db, user) {
  const row = unwrap(
    await db
      .from('meal_codes')
      .select('id, short_code, purpose, restaurant_id, quantity, expires_at, meals(slug)')
      .eq('issued_by', user.id)
      .eq('purpose', 'redemption')
      .is('used_at', null)
      .gt('expires_at', new Date().toISOString())
      .order('created_at', { ascending: false })
      .limit(1)
      .maybeSingle(),
  );
  return row ? toCodeResponse({ ...row, meal_slug: row.meals?.slug }) : null;
}

/**
 * One code the caller issued, including `usedAt`. Guests poll their ticket and
 * restaurants poll a sponsorship confirmation to learn when the other side
 * scanned it. Row-level security only returns the caller's own codes.
 */
export async function getOwnCode(db, id) {
  if (!/^[0-9a-f-]{36}$/i.test(String(id))) throw new AppError(404, 'notFound');
  const row = unwrap(
    await db
      .from('meal_codes')
      .select('id, short_code, purpose, restaurant_id, quantity, expires_at, used_at, meals(slug)')
      .eq('id', id)
      .maybeSingle(),
  );
  if (!row) throw new AppError(404, 'notFound');
  return toCodeResponse({ ...row, meal_slug: row.meals?.slug });
}

/** Restaurant staff scan or type a guest's code. */
export async function redeemGuestCode(db, body) {
  requireObject(body);
  const code = normalizeShortCode(body.code);
  return toEventResponse(
    unwrap(await db.rpc('redeem_guest_code', { p_short_code: code })),
  );
}
