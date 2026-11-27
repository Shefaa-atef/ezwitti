// AI-assisted change: Reads settings on demand so the server can start without keys and report exactly which ones are missing.
//
// TODO(setup): Every programmer copies .env.example to .env and fills in the
// Supabase values (and the Gemini values for the hackathon server). See the
// "Before you run" checklist in backend_&_ai/README.md.
import { AppError } from '../errors.js';

export function readConfig(env = process.env) {
  const port = Number(env.PORT ?? '3000');
  if (!Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error('PORT must be an integer between 1 and 65535.');
  }
  return {
    port,
    supabaseUrl: env.SUPABASE_URL?.trim() || undefined,
    supabasePublishableKey: env.SUPABASE_PUBLISHABLE_KEY?.trim() || undefined,
    supabaseSecretKey: env.SUPABASE_SECRET_KEY?.trim() || undefined,
    geminiApiKey: env.GEMINI_API_KEY?.trim() || undefined,
    geminiModel: env.GEMINI_MODEL?.trim() || 'gemini-3.8-flash',
  };
}

/**
 * Returns the named settings, or throws a 503 `notConfigured` error that lists
 * the environment variables still missing.
 */
export function requireConfig(names, env = process.env) {
  const config = readConfig(env);
  const variables = {
    supabaseUrl: 'SUPABASE_URL',
    supabasePublishableKey: 'SUPABASE_PUBLISHABLE_KEY',
    supabaseSecretKey: 'SUPABASE_SECRET_KEY',
    geminiApiKey: 'GEMINI_API_KEY',
  };
  const missing = names
    .filter((name) => !config[name])
    .map((name) => variables[name] ?? name);
  if (missing.length > 0) {
    throw new AppError(503, 'notConfigured', { missing });
  }
  return config;
}
