// AI-assisted change: POST /api/sponsorships/confirmations (restaurant staff) and POST /api/sponsorships/complete (sponsor).
import { Router } from 'express';
import { requireAuth } from '../../middleware/auth.js';
import { completeSponsorship, confirmSponsorship } from './service.js';

export function mealSponsorshipsRouter() {
  const router = Router();
  router.use('/sponsorships', requireAuth);

  router.post('/sponsorships/confirmations', async (request, response) => {
    response.status(201).json(await confirmSponsorship(request.db, request.body));
  });

  router.post('/sponsorships/complete', async (request, response) => {
    response.status(201).json(await completeSponsorship(request.db, request.body));
  });

  return router;
}
