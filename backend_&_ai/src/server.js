// AI-assisted change: Starts the real API (no assistant) and warns, rather than crashes, when setup values are missing.
import { createApp } from './app.js';
import { readConfig } from './config/env.js';

const config = readConfig();
const missing = [
  ['SUPABASE_URL', config.supabaseUrl],
  ['SUPABASE_PUBLISHABLE_KEY', config.supabasePublishableKey],
  ['SUPABASE_SECRET_KEY', config.supabaseSecretKey],
]
  .filter(([, value]) => !value)
  .map(([name]) => name);

createApp().listen(config.port, () => {
  console.log(`Ezwitti API listening on http://localhost:${config.port}`);
  if (missing.length > 0) {
    // TODO(setup): copy .env.example to .env and fill these in.
    console.warn(
      `Not configured yet: ${missing.join(', ')}. /health works; other endpoints answer "notConfigured".`,
    );
  }
});
