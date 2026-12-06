// AI-assisted change: Verifies the real two-branch seed separately from the additional fixtures used by the meal workflow tests.
import assert from 'node:assert/strict';
import { after, before, describe, test } from 'node:test';
import {
  asUser,
  call,
  createDatabase,
  createMember,
  createUser,
} from './support/database.js';

let db;
before(async () => {
  db = await createDatabase();
});
after(async () => {
  await db?.close();
});

const stock = async (restaurantId) =>
  (
    await db.query('select available from public.inventory where restaurant_id = $1', [
      restaurantId,
    ])
  ).rows[0].available;

const refuses = (promise, code) =>
  assert.rejects(promise, (error) => {
    assert.equal(error.message, code);
    return true;
  });

describe('seed data', () => {
  test('has both Ezwitti branches with their dishes and initial stock', async (t) => {
    const seeded = await createDatabase({ withFixtures: false });
    t.after(() => seeded.close());
    const { rows } = await seeded.query(`
      select r.id, r.name_en, i.available as stock, count(m.id)::int as meals
      from public.restaurants r
      join public.inventory i on i.restaurant_id = r.id
      left join public.meals m on m.restaurant_id = r.id
      group by r.id, i.available
      order by r.id
    `);
    assert.deepEqual(rows, [
      { id: 1, name_en: 'Ezwitti Downtown', stock: 18, meals: 5 },
      { id: 2, name_en: 'Ezwitti Samail', stock: 7, meals: 5 },
    ]);
  });
});

describe('profiles', () => {
  test('saves a profile with private defaults and reports the allowance', async () => {
    const id = await createUser(db);
    await refuses(call(db, id, 'get_my_profile'), 'profileMissing');
    const saved = await call(db, id, 'upsert_my_profile', ['guest', 'Omar', '0791234567']);
    assert.equal(saved.role, 'guest');
    assert.equal(saved.allowance_left, 2);
    assert.equal(saved.give_anonymously, true);
    assert.equal(saved.share_first_name, false);
    const updated = await call(db, id, 'upsert_my_profile', [
      'guest', 'Omar', '', null, null, null, null, true,
    ]);
    assert.equal(updated.share_first_name, true);
    assert.equal(updated.notify_codes, true, 'null keeps the stored value');
  });

  test('restaurant accounts are linked to Ezwitti Downtown by default', async () => {
    const id = await createMember(db, 'restaurant');
    assert.equal((await call(db, id, 'get_my_profile')).restaurant_id, 1);
  });
});

describe('guest meal codes', () => {
  test('a guest code is redeemed once, lowering stock and allowance', async () => {
    const guest = await createMember(db, 'guest');
    const staff = await createMember(db, 'restaurant');
    const before = await stock(1);
    const code = await call(db, guest, 'issue_guest_code', [1, 'chicken']);
    assert.match(code.short_code, /^[A-HJ-NP-Z2-9]{6}$/);
    assert.equal(code.meal_slug, 'chicken');
    const minutes = (new Date(code.expires_at) - Date.now()) / 60000;
    assert.ok(minutes > 4.9 && minutes <= 5, 'expires in five minutes');

    const event = await call(db, staff, 'redeem_guest_code', [code.short_code]);
    assert.equal(event.purpose, 'redemption');
    assert.equal(event.meal_slug, 'chicken');
    assert.equal(await stock(1), before - 1);
    assert.equal((await call(db, guest, 'get_my_profile')).allowance_left, 1);
    await refuses(call(db, staff, 'redeem_guest_code', [code.short_code]), 'used');
  });

  test('refuses closed restaurants, unavailable dishes and empty stock', async () => {
    const guest = await createMember(db, 'guest');
    await refuses(call(db, guest, 'issue_guest_code', [4, 'chicken']), 'closed');
    await refuses(call(db, guest, 'issue_guest_code', [1, 'falafel-off']), 'mealUnavailable');
    await refuses(call(db, guest, 'issue_guest_code', [1, 'no-such-dish']), 'mealUnavailable');
    await refuses(call(db, guest, 'issue_guest_code', [99, 'chicken']), 'invalid');
    await db.query('update public.inventory set available = 0 where restaurant_id = 3');
    await refuses(call(db, guest, 'issue_guest_code', [3, 'falafel']), 'noInventory');
    await db.query('update public.inventory set available = 12 where restaurant_id = 3');
  });

  test('refuses expired codes and codes for another restaurant', async () => {
    const guest = await createMember(db, 'guest');
    const staff = await createMember(db, 'restaurant');
    const elsewhere = await call(db, guest, 'issue_guest_code', [2, 'chicken']);
    await refuses(call(db, staff, 'redeem_guest_code', [elsewhere.short_code]), 'wrongRestaurant');
    const late = await call(db, guest, 'issue_guest_code', [1, 'mansaf']);
    await db.query("update public.meal_codes set expires_at = now() - interval '1 second' where id = $1", [late.id]);
    await refuses(call(db, staff, 'redeem_guest_code', [late.short_code]), 'expired');
    await refuses(call(db, staff, 'redeem_guest_code', ['ZZZZZZ']), 'invalid');
  });

  test('a new code retires the previous one', async () => {
    const guest = await createMember(db, 'guest');
    const staff = await createMember(db, 'restaurant');
    const first = await call(db, guest, 'issue_guest_code', [1, 'chicken']);
    await call(db, guest, 'issue_guest_code', [1, 'mansaf']);
    await refuses(call(db, staff, 'redeem_guest_code', [first.short_code]), 'expired');
  });

  test('the monthly allowance runs out after two meals', async () => {
    const guest = await createMember(db, 'guest');
    const staff = await createMember(db, 'restaurant');
    for (let i = 0; i < 2; i += 1) {
      const code = await call(db, guest, 'issue_guest_code', [1, 'chicken']);
      await call(db, staff, 'redeem_guest_code', [code.short_code]);
    }
    await refuses(call(db, guest, 'issue_guest_code', [1, 'chicken']), 'noAllowance');
  });
});

describe('sponsorships', () => {
  test('restaurant confirms payment, sponsor completes once, stock rises', async () => {
    const staff = await createMember(db, 'restaurant');
    const sponsor = await createMember(db, 'sponsor');
    await refuses(call(db, staff, 'confirm_sponsorship', [6, false]), 'paymentUnconfirmed');
    await refuses(call(db, staff, 'confirm_sponsorship', [0, true]), 'invalidQuantity');
    await refuses(call(db, staff, 'confirm_sponsorship', [51, true]), 'invalidQuantity');
    const code = await call(db, staff, 'confirm_sponsorship', [6, true]);
    assert.equal(code.purpose, 'sponsorship');
    assert.equal(code.quantity, 6);
    const before = await stock(1);
    const event = await call(db, sponsor, 'complete_sponsorship', [code.short_code]);
    assert.equal(event.quantity, 6);
    assert.equal(await stock(1), before + 6);
    await refuses(call(db, sponsor, 'complete_sponsorship', [code.short_code]), 'used');
  });

  test('a code only works for its own purpose', async () => {
    const guest = await createMember(db, 'guest');
    const sponsor = await createMember(db, 'sponsor');
    const staff = await createMember(db, 'restaurant');
    const guestCode = await call(db, guest, 'issue_guest_code', [1, 'chicken']);
    await refuses(call(db, sponsor, 'complete_sponsorship', [guestCode.short_code]), 'invalid');
    const sponsorCode = await call(db, staff, 'confirm_sponsorship', [2, true]);
    await refuses(call(db, staff, 'redeem_guest_code', [sponsorCode.short_code]), 'invalid');
  });
});

describe('roles and security', () => {
  test('each action is limited to its role', async () => {
    const guest = await createMember(db, 'guest');
    const sponsor = await createMember(db, 'sponsor');
    await refuses(call(db, guest, 'confirm_sponsorship', [3, true]), 'forbidden');
    await refuses(call(db, sponsor, 'issue_guest_code', [1, 'chicken']), 'forbidden');
    await refuses(call(db, guest, 'redeem_guest_code', ['ABCDEF']), 'forbidden');
    await refuses(call(db, null, 'get_my_profile'), 'forbidden');
  });

  test('signed-in users cannot write tables or call internal helpers', async () => {
    const guest = await createMember(db, 'guest');
    await assert.rejects(
      asUser(db, guest, 'update public.inventory set available = 999'),
      /permission denied/,
    );
    await assert.rejects(
      asUser(db, guest, "update public.profiles set allowance_per_period = 99"),
      /permission denied/,
    );
    await assert.rejects(
      asUser(db, guest, "select public.generate_short_code()"),
      /permission denied/,
    );
  });

  test('users see only their own profile and history', async () => {
    const guestA = await createMember(db, 'guest');
    const guestB = await createMember(db, 'guest');
    const staff = await createMember(db, 'restaurant');
    const code = await call(db, guestA, 'issue_guest_code', [1, 'chicken']);
    await call(db, staff, 'redeem_guest_code', [code.short_code]);

    const profiles = await asUser(db, guestB, 'select id from public.profiles');
    assert.deepEqual(profiles.rows.map((r) => r.id), [guestB]);
    const theirs = await asUser(db, guestB, 'select id from public.meal_events');
    assert.equal(theirs.rows.length, 0);
    const mine = await asUser(db, guestA, 'select id from public.meal_events');
    assert.equal(mine.rows.length, 1);
    const restaurant = await asUser(db, staff, 'select id from public.meal_events');
    assert.ok(restaurant.rows.length >= 1, 'staff see their restaurant history');
    const codes = await asUser(db, guestB, 'select id from public.meal_codes');
    assert.equal(codes.rows.length, 0);
  });
});
