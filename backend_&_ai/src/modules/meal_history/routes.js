// AI-assisted change: GET /api/history returns the signed-in user's sponsorships and meals; row-level security decides what each role sees.
import { Router } from 'express';
import { requireAuth } from '../../middleware/auth.js';
import { unwrap } from '../../errors.js';
import { toEventResponse } from '../qr_codes/short_code.js';

export async function listHistory(db) {
  const rows = unwrap(
    await db
      .from('meal_events')
      .select('id, purpose, restaurant_id, quantity, created_at, meals(slug)')
      .order('created_at', { ascending: false })
      .limit(100),
  );
  return rows.map((row) => toEventResponse({ ...row, meal_slug: row.meals?.slug }));
}

export function mealHistoryRouter() {
  const router = Router();
  router.use('/history', requireAuth);
  router.get('/history', async (request, response) => {
    response.json(await listHistory(request.db));
  });
  return router;
}
