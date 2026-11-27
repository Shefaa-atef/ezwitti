// AI-assisted change: GET /api/restaurants and GET /api/restaurants/:id for signed-in users.
import { Router } from 'express';
import { requireAuth } from '../../middleware/auth.js';
import { requireInt } from '../../validation.js';
import { getRestaurant, listRestaurants } from './service.js';

export function restaurantsRouter() {
  const router = Router();
  router.use('/restaurants', requireAuth);

  router.get('/restaurants', async (request, response) => {
    response.json(await listRestaurants(request.db));
  });

  router.get('/restaurants/:id', async (request, response) => {
    const id = requireInt(Number(request.params.id), 'id', { min: 1 });
    response.json(await getRestaurant(request.db, id));
  });

  return router;
}
