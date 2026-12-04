// AI-assisted change: One error type and one JSON shape for the whole API, with codes that match the Flutter app's FlowError names.

/**
 * Business-rule codes raised by the database functions. The names are the
 * same as `FlowError` in flutter_project/lib/features/meal_sponsorships/
 * domain/models/meal_code.dart, so the app can map them one to one.
 */
export const flowErrors = {
  expired: 410,
  used: 409,
  invalid: 404,
  wrongRestaurant: 403,
  noInventory: 409,
  noAllowance: 409,
  mealUnavailable: 409,
  paymentUnconfirmed: 400,
  invalidQuantity: 400,
  closed: 409,
  forbidden: 403,
  profileMissing: 404,
};

export class AppError extends Error {
  constructor(status, code, details = undefined) {
    super(code);
    this.status = status;
    this.code = code;
    this.details = details;
  }
}

/**
 * Turns a Supabase/PostgREST error into an AppError. Database functions raise
 * their business-rule code as the exception message (see
 * supabase/migrations/0003_functions.sql).
 */
export function fromSupabaseError(error) {
  if (!error) return null;
  const message = String(error.message ?? '').trim();
  if (Object.hasOwn(flowErrors, message)) {
    return new AppError(flowErrors[message], message);
  }
  if (error.code === '42501' || error.code === 'PGRST301') {
    return new AppError(403, 'forbidden');
  }
  if (error.code === 'PGRST116') {
    return new AppError(404, 'notFound');
  }
    if (message.includes('meal_has_sponsorship_or_redemption')) {
    return new AppError(409, 'mealHasActivity');
  }
  const unexpected = new AppError(502, 'databaseError');
  unexpected.cause = error;
  return unexpected;
}

/** Throws the mapped error when a Supabase call failed, otherwise returns data. */
export function unwrap({ data, error }) {
  const mapped = fromSupabaseError(error);
  if (mapped) throw mapped;
  return data;
}
