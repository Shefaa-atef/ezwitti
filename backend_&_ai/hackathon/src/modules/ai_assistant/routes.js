// AI-assisted change: POST /api/assistant/chat for signed-in users, limited to 10 messages a minute. Gemini, the restaurant source and the login check can be swapped in tests.
import { Router } from 'express';
import { requireAuth } from '../../../../src/middleware/auth.js';
import { rateLimit } from '../../../../src/middleware/rate_limit.js';
import { listRestaurants } from '../../../../src/modules/restaurants/service.js';
import { askGemini } from './gemini.js';
import {
  buildSystemInstruction,
  loadKnowledgeBase,
  toGeminiContents,
} from './prompt.js';

export function assistantRouter({
  ask = askGemini,
  loadRestaurants = listRestaurants,
  authenticate = requireAuth,
  limiter = rateLimit({ limit: 10, windowMs: 60_000 }),
} = {}) {
  const knowledge = loadKnowledgeBase();
  const router = Router();

  router.post('/assistant/chat', authenticate, limiter, async (request, response) => {
    const contents = toGeminiContents(request.body);
    let restaurants = null;
    try {
      restaurants = await loadRestaurants(request.db);
    } catch (error) {
      // The assistant still answers general questions without live data.
      console.warn('assistant: restaurant data unavailable', error?.code ?? error);
    }
    const reply = await ask({
      systemInstruction: buildSystemInstruction({ knowledge, restaurants }),
      contents,
    });
    response.json({ reply });
  });

  return router;
}
