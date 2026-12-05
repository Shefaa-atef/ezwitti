// AI-assisted change: Unit checks for code parsing, request validation, error mapping, response shapes and the rate limiter, using a fake database client.
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { AppError, fromSupabaseError } from '../src/errors.js';
import { parseProfileBody } from '../src/modules/accounts/service.js';
import { issueGuestCode, redeemGuestCode } from '../src/modules/meal_redemptions/service.js';
import { confirmSponsorship } from '../src/modules/meal_sponsorships/service.js';
import {
  normalizeShortCode,
  qrPayload,
  toCodeResponse,
} from '../src/modules/qr_codes/short_code.js';
import { toRestaurantResponse } from '../src/modules/restaurants/service.js';
import { rateLimit } from '../src/middleware/rate_limit.js';

const fails = (fn, status, code, field) =>
  assert.rejects(async () => fn(), (error) => {
    assert.ok(error instanceof AppError);
    assert.equal(error.status, status);
    assert.equal(error.code, code);
    if (field) assert.equal(error.details.field, field);
    return true;
  });

/** Records RPC calls and answers with [data]. */
const fakeDb = (data, error = null) => {
  const calls = [];
  return {
    calls,
    rpc: async (name, args) => {
      calls.push({ name, args });
      return { data, error };
    },
  };
};

test('short codes accept scans and typed input, in any case', () => {
  assert.equal(normalizeShortCode('ezwitti:K3F9QZ'), 'K3F9QZ');
  assert.equal(normalizeShortCode('  k3f 9qz '), 'K3F9QZ');
  assert.equal(normalizeShortCode('#K3F-9QZ'), 'K3F9QZ');
  assert.equal(qrPayload('K3F9QZ'), 'ezwitti:K3F9QZ');
  for (const bad of ['K3F9Q', 'K3F9QZZ', 'O0I1AB', '', 42, null]) {
    assert.throws(() => normalizeShortCode(bad), (error) => error.code === 'invalid');
  }
});

test('database rule messages map to the app error names', () => {
  const expired = fromSupabaseError({ message: 'expired', code: 'P0001' });
  assert.equal(expired.code, 'expired');
  assert.equal(expired.status, 410);
  assert.equal(fromSupabaseError({ message: 'noAllowance' }).status, 409);
  assert.equal(fromSupabaseError({ message: 'x', code: '42501' }).code, 'forbidden');
  const unknown = fromSupabaseError({ message: 'boom', code: 'XX000' });
  assert.equal(unknown.code, 'databaseError');
  assert.equal(unknown.status, 502);
  assert.equal(fromSupabaseError(null), null);
});

test('guest code requests are validated before reaching the database', async () => {
  const db = fakeDb(null);
  await fails(() => issueGuestCode(db, { restaurantId: '1', mealId: 'x' }), 400, 'validation', 'restaurantId');
  await fails(() => issueGuestCode(db, { restaurantId: 1 }), 400, 'validation', 'mealId');
  await fails(() => issueGuestCode(db, []), 400, 'validation', 'body');
  assert.equal(db.calls.length, 0);
});

test('a valid guest request calls issue_guest_code and returns the app shape', async () => {
  const db = fakeDb({
    id: 'c1',
    short_code: 'K3F9QZ',
    purpose: 'redemption',
    restaurant_id: 1,
    meal_slug: 'chicken',
    quantity: 1,
    expires_at: '2026-11-27T12:05:00Z',
  });
  const code = await issueGuestCode(db, { restaurantId: 1, mealId: 'chicken' });
  assert.deepEqual(db.calls, [
    { name: 'issue_guest_code', args: { p_restaurant_id: 1, p_meal_slug: 'chicken' } },
  ]);
  assert.deepEqual(code, {
    id: 'c1',
    shortCode: 'K3F9QZ',
    qrPayload: 'ezwitti:K3F9QZ',
    purpose: 'redemption',
    restaurantId: 1,
    mealId: 'chicken',
    quantity: 1,
    expiresAt: '2026-11-27T12:05:00Z',
    usedAt: null,
  });
});

test('redemption normalises the code and surfaces database refusals', async () => {
  const db = fakeDb(null, { message: 'wrongRestaurant', code: 'P0001' });
  await fails(() => redeemGuestCode(db, { code: 'ezwitti:k3f9qz' }), 403, 'wrongRestaurant');
  assert.deepEqual(db.calls[0].args, { p_short_code: 'K3F9QZ' });
  await fails(() => redeemGuestCode(fakeDb(null), { code: 'nope' }), 404, 'invalid');
});

test('sponsorship confirmation checks quantity and passes the payment flag', async () => {
  await fails(() => confirmSponsorship(fakeDb(null), { quantity: 0 }), 400, 'validation', 'quantity');
  await fails(() => confirmSponsorship(fakeDb(null), { quantity: 51 }), 400, 'validation', 'quantity');
  const db = fakeDb(toCodeRow());
  await confirmSponsorship(db, { quantity: 6, paymentReceived: true });
  assert.deepEqual(db.calls[0].args, { p_quantity: 6, p_payment_received: true });
  const unpaid = fakeDb(toCodeRow());
  await confirmSponsorship(unpaid, { quantity: 6 });
  assert.equal(unpaid.calls[0].args.p_payment_received, false);
});

function toCodeRow() {
  return {
    id: 'c2',
    short_code: 'ABC234',
    purpose: 'sponsorship',
    restaurant_id: 1,
    meal_slug: null,
    quantity: 6,
    expires_at: '2026-11-27T12:05:00Z',
  };
}

test('profile bodies are validated and preferences are optional', () => {
  const args = parseProfileBody({
    role: 'guest',
    fullName: ' Omar ',
    phone: '0791234567',
    privacy: { shareFirstName: true },
  });
  assert.equal(args.p_role, 'guest');
  assert.equal(args.p_full_name, 'Omar');
  assert.equal(args.p_share_first_name, true);
  assert.equal(args.p_notify_codes, undefined);
  assert.throws(() => parseProfileBody({ role: 'admin' }), (e) => e.details.field === 'role');
  assert.throws(() => parseProfileBody({ role: 'guest', phone: 'call me' }), (e) => e.details.field === 'phone');
  assert.throws(
    () => parseProfileBody({ role: 'guest', notifications: { codes: 'yes' } }),
    (e) => e.details.field === 'notifications.codes',
  );
});

test('restaurant rows become the app Restaurant shape', () => {
  const restaurant = toRestaurantResponse({
    id: 1,
    name_ar: 'دار عزوتي',
    name_en: 'Dar Ezwitti',
    area_ar: 'جبل اللويبدة',
    area_en: 'Jabal Al Lweibdeh',
    price: '2.00',
    image: 'assets/images/restaurant-ezwitti-wasat-albalad.png',
    latitude: 31.959,
    longitude: 35.9262,
    is_original: true,
    is_open: true,
    inventory: { available: 18 },
    meals: [{ slug: 'chicken', name_ar: 'دجاج', name_en: 'Chicken', description_ar: '', description_en: '', image: 'chicken-rice.png', available: true }],
  });
  assert.equal(restaurant.price, 2);
  assert.equal(restaurant.available, 18);
  assert.equal(restaurant.original, true);
  assert.equal(restaurant.meals[0].id, 'chicken');
});

test('rate limit allows the limit then answers tooManyRequests', () => {
  let time = 0;
  const limiter = rateLimit({ limit: 2, windowMs: 1000, now: () => time });
  const request = { user: { id: 'u1' } };
  const responses = [];
  const response = {
    set() {},
    status(code) {
      responses.push(code);
      return { json: () => {} };
    },
  };
  let passed = 0;
  const next = () => {
    passed += 1;
  };
  limiter(request, response, next);
  limiter(request, response, next);
  limiter(request, response, next);
  assert.equal(passed, 2);
  assert.deepEqual(responses, [429]);
  time = 1001;
  limiter(request, response, next);
  assert.equal(passed, 3, 'the window slides');
});
