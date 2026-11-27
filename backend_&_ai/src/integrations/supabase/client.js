// AI-assisted change: Builds three Supabase clients: public, per-user (so row-level security applies) and admin (account deletion only).
import { createClient } from '@supabase/supabase-js';
import { requireConfig } from '../../config/env.js';

const serverOptions = {
  auth: { persistSession: false, autoRefreshToken: false },
};

/** Client with the publishable key and no user; used to verify tokens. */
export function createSupabaseClient() {
  const { supabaseUrl, supabasePublishableKey } = requireConfig([
    'supabaseUrl',
    'supabasePublishableKey',
  ]);
  return createClient(supabaseUrl, supabasePublishableKey, serverOptions);
}

/**
 * Client acting as the signed-in user. Every query and function call runs
 * under that user's row-level security policies.
 */
export function createUserClient(accessToken) {
  const { supabaseUrl, supabasePublishableKey } = requireConfig([
    'supabaseUrl',
    'supabasePublishableKey',
  ]);
  return createClient(supabaseUrl, supabasePublishableKey, {
    ...serverOptions,
    global: { headers: { Authorization: `Bearer ${accessToken}` } },
  });
}

/** Secret-key client. Server only; bypasses row-level security. */
export function createAdminClient() {
  const { supabaseUrl, supabaseSecretKey } = requireConfig([
    'supabaseUrl',
    'supabaseSecretKey',
  ]);
  return createClient(supabaseUrl, supabaseSecretKey, serverOptions);
}
