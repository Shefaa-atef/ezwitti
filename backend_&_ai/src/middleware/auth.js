// AI-assisted change: Verifies the Supabase access token sent by the app and attaches the user and a user-scoped database client.
import { AppError } from '../errors.js';
import { requireConfig } from '../config/env.js';
import {
  createSupabaseClient,
  createUserClient,
} from '../integrations/supabase/client.js';

/**
 * Requires `Authorization: Bearer <Supabase access token>`. Sets `req.user`
 * ({ id, email }) and `req.db` (a client that acts as that user).
 */
export async function requireAuth(request, _response, next) {
  try {
    requireConfig(['supabaseUrl', 'supabasePublishableKey']);
    const header = request.get('authorization') ?? '';
    const [scheme, token] = header.split(' ');
    if (scheme?.toLowerCase() !== 'bearer' || !token) {
      throw new AppError(401, 'unauthorized');
    }
    const { data, error } = await createSupabaseClient().auth.getUser(token);
    if (error || !data?.user) throw new AppError(401, 'unauthorized');
    request.user = { id: data.user.id, email: data.user.email ?? null };
    request.db = createUserClient(token);
    next();
  } catch (error) {
    next(error);
  }
}
