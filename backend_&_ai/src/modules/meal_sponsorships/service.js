// AI-assisted change: Restaurant confirms a sponsor's payment and shows a code; the sponsor scans or types it to add the meals.
import { unwrap } from '../../errors.js';
import { requireInt, requireObject } from '../../validation.js';
import {
  normalizeShortCode,
  toCodeResponse,
  toEventResponse,
} from '../qr_codes/short_code.js';

/**
 * Restaurant staff, after receiving the money at the counter. The returned
 * code (QR + six characters) is shown to the sponsor.
 */
export async function confirmSponsorship(db, body) {
  requireObject(body);
  const quantity = requireInt(body.quantity, 'quantity', { min: 1, max: 50 });
  const row = unwrap(
    await db.rpc('confirm_sponsorship', {
      p_quantity: quantity,
      p_payment_received: body.paymentReceived === true,
    }),
  );
  return toCodeResponse(row);
}

/** Sponsor scans or types the restaurant's code; the meals join the stock. */
export async function completeSponsorship(db, body) {
  requireObject(body);
  const code = normalizeShortCode(body.code);
  return toEventResponse(
    unwrap(await db.rpc('complete_sponsorship', { p_short_code: code })),
  );
}
