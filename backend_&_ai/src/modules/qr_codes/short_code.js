// AI-assisted change: Short-code and QR payload rules shared by every endpoint that accepts a scanned or typed code.
import { AppError } from '../../errors.js';

/**
 * Same alphabet as the database generator and the Flutter app: no 0/O or
 * 1/I, so a code survives being read aloud or typed by hand.
 */
export const SHORT_CODE_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
export const SHORT_CODE_LENGTH = 6;
export const QR_PREFIX = 'ezwitti:';

/** The text a QR image encodes for a code. */
export function qrPayload(shortCode) {
  return `${QR_PREFIX}${shortCode}`;
}

/**
 * Accepts a scanned QR payload (`ezwitti:ABC123`) or a typed code in any
 * case with spaces, dashes or a leading '#', and returns `ABC123`.
 * Throws `invalid` when the result cannot be a real code.
 */
export function normalizeShortCode(input) {
  if (typeof input !== 'string') throw new AppError(404, 'invalid');
  let text = input.trim();
  if (text.toLowerCase().startsWith(QR_PREFIX)) {
    text = text.slice(QR_PREFIX.length);
  }
  const code = text.toUpperCase().replace(/[^A-Z0-9]/g, '');
  const valid =
    code.length === SHORT_CODE_LENGTH &&
    [...code].every((character) => SHORT_CODE_ALPHABET.includes(character));
  if (!valid) throw new AppError(404, 'invalid');
  return code;
}

/** Shape of a code returned to the app. */
export function toCodeResponse(row) {
  return {
    id: row.id,
    shortCode: row.short_code,
    qrPayload: qrPayload(row.short_code),
    purpose: row.purpose,
    restaurantId: row.restaurant_id,
    mealId: row.meal_slug ?? null,
    quantity: row.quantity,
    expiresAt: row.expires_at,
    usedAt: row.used_at ?? null,
  };
}

/** Shape of a history entry returned to the app. */
export function toEventResponse(row) {
  return {
    id: row.id,
    purpose: row.purpose,
    restaurantId: row.restaurant_id,
    mealId: row.meal_slug ?? null,
    quantity: row.quantity,
    date: row.created_at,
  };
}
