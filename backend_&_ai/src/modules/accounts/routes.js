// AI-assisted change: GET/PUT/DELETE /api/me for the signed-in user's profile and account.
import { Router } from 'express';
import { requireAuth } from '../../middleware/auth.js';
import { createAdminClient } from '../../integrations/supabase/client.js';
import { deleteAccount, getProfile, saveProfile } from './service.js';

export function accountsRouter() {
  const router = Router();
  router.use('/me', requireAuth);

  router.get('/me', async (request, response) => {
    response.json(await getProfile(request.db, request.user));
  });

  router.put('/me', async (request, response) => {
    response.json(await saveProfile(request.db, request.user, request.body));
  });

  router.delete('/me', async (request, response) => {
    await deleteAccount(createAdminClient(), request.user);
    response.status(204).end();
  });

  return router;
}
