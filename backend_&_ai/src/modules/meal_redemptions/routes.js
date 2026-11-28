// AI-assisted change: POST /api/meal-codes, GET /api/meal-codes/active and /:id (the caller's codes), and POST /api/redemptions (restaurant staff).
import { Router } from 'express';
import { requireAuth } from '../../middleware/auth.js';
import {
  activeGuestCode,
  getOwnCode,
  issueGuestCode,
  redeemGuestCode,
} from './service.js';

export function mealRedemptionsRouter() {
  const router = Router();
  router.use(['/meal-codes', '/redemptions'], requireAuth);

  router.post('/meal-codes', async (request, response) => {
    response.status(201).json(await issueGuestCode(request.db, request.body));
  });

  router.get('/meal-codes/active', async (request, response) => {
    response.json({ code: await activeGuestCode(request.db, request.user) });
  });

  // After /active so that path is not read as an id.
  router.get('/meal-codes/:id', async (request, response) => {
    response.json(await getOwnCode(request.db, request.params.id));
  });

  router.post('/redemptions', async (request, response) => {
    response.status(201).json(await redeemGuestCode(request.db, request.body));
  });

  return router;
}
