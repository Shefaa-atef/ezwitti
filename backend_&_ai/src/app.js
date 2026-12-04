// AI-assisted change: Assembles the API: CORS, JSON, /health, every module under /api, and the shared error handler. Extra routers (the hackathon assistant) can be mounted without the real server loading them.
import cors from 'cors';
import express from 'express';
import { accountsRouter } from './modules/accounts/routes.js';
import { mealHistoryRouter } from './modules/meal_history/routes.js';
import { mealRedemptionsRouter } from './modules/meal_redemptions/routes.js';
import { mealSponsorshipsRouter } from './modules/meal_sponsorships/routes.js';
import { restaurantsRouter } from './modules/restaurants/routes.js';
import { errorHandler, notFound } from './middleware/errors.js';
import { menusRouter } from './modules/menus/routes.js';
/**
 * @param {{ routers?: import('express').Router[] }} options
 *   Additional routers mounted under /api before the 404 handler.
 */
export function createApp({ routers = [] } = {}) {
  const app = express();
  app.disable('x-powered-by');
  app.use(cors());
  app.use(express.json({ limit: '32kb' }));

  app.get('/health', (_request, response) => {
    response.json({ status: 'ok' });
  });

  for (const router of [
    accountsRouter(),
    restaurantsRouter(),
    menusRouter(),
    mealRedemptionsRouter(),
    mealSponsorshipsRouter(),
    mealHistoryRouter(),
    ...routers,
  ]) {
    app.use('/api', router);
  }

  app.use(notFound);
  app.use(errorHandler);
  return app;
}
