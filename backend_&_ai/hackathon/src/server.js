// AI-assisted change: Hackathon server: the regular Ezwitti API plus the Gemini assistant. The real version starts src/server.js instead and never loads this folder.
//
// TODO(setup): run `npm install` in backend_&_ai/hackathon once, and set
// GEMINI_API_KEY (and the Supabase values) in backend_&_ai/.env.
import { createApp } from '../../src/app.js';
import { readConfig } from '../../src/config/env.js';
import { assistantRouter } from './modules/ai_assistant/routes.js';

const config = readConfig();

createApp({ routers: [assistantRouter()] }).listen(config.port, () => {
  console.log(
    `Ezwitti API + assistant (${config.geminiModel}) listening on http://localhost:${config.port}`,
  );
  if (!config.geminiApiKey) {
    console.warn('Not configured yet: GEMINI_API_KEY. The assistant answers "notConfigured".');
  }
});
