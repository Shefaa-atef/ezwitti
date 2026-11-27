// AI-assisted change: Profile read/save and account deletion. Profile writes go through the upsert_my_profile database function.
import { AppError, unwrap } from '../../errors.js';
import {
  optionalBoolean,
  optionalString,
  requireEnum,
  requireObject,
} from '../../validation.js';

export const ROLES = ['sponsor', 'guest', 'restaurant'];

export function toProfileResponse(row, user) {
  return {
    id: row.id,
    email: user?.email ?? null,
    role: row.role,
    fullName: row.full_name,
    phone: row.phone,
    restaurantId: row.restaurant_id,
    allowancePerPeriod: row.allowance_per_period,
    allowanceLeft: row.allowance_left,
    notifications: {
      codes: row.notify_codes,
      activity: row.notify_activity,
      nearby: row.notify_nearby,
    },
    privacy: {
      giveAnonymously: row.give_anonymously,
      shareFirstName: row.share_first_name,
    },
  };
}

/** Validates a PUT /api/me body and returns database function arguments. */
export function parseProfileBody(body) {
  requireObject(body);
  const notifications =
    body.notifications === undefined
      ? {}
      : requireObject(body.notifications, 'notifications');
  const privacy =
    body.privacy === undefined ? {} : requireObject(body.privacy, 'privacy');
  const phone = optionalString(body.phone, 'phone', { maxLength: 30 });
  if (phone && !/^\+?[0-9 ]{7,20}$/.test(phone)) {
    throw new AppError(400, 'validation', { field: 'phone' });
  }
  return {
    p_role: requireEnum(body.role, 'role', ROLES),
    p_full_name: optionalString(body.fullName, 'fullName', { maxLength: 120 }),
    p_phone: phone,
    p_notify_codes: optionalBoolean(notifications.codes, 'notifications.codes'),
    p_notify_activity: optionalBoolean(
      notifications.activity,
      'notifications.activity',
    ),
    p_notify_nearby: optionalBoolean(
      notifications.nearby,
      'notifications.nearby',
    ),
    p_give_anonymously: optionalBoolean(
      privacy.giveAnonymously,
      'privacy.giveAnonymously',
    ),
    p_share_first_name: optionalBoolean(
      privacy.shareFirstName,
      'privacy.shareFirstName',
    ),
  };
}

export async function getProfile(db, user) {
  return toProfileResponse(unwrap(await db.rpc('get_my_profile')), user);
}

export async function saveProfile(db, user, body) {
  const args = parseProfileBody(body);
  return toProfileResponse(
    unwrap(await db.rpc('upsert_my_profile', args)),
    user,
  );
}

/**
 * Deletes the auth user. The profile and issued codes cascade; history rows
 * keep their totals but lose the link to the person.
 */
export async function deleteAccount(admin, user) {
  const { error } = await admin.auth.admin.deleteUser(user.id);
  if (error) {
    const failure = new AppError(502, 'accountDeletionFailed');
    failure.cause = error;
    throw failure;
  }
}
