// AI-assisted change: Runs the real migrations in PGlite and makes the extra workflow fixtures optional for seed checks.
import { randomUUID } from 'node:crypto';
import { readdirSync, readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { PGlite } from '@electric-sql/pglite';
import { pgcrypto } from '@electric-sql/pglite/contrib/pgcrypto';

const migrationsDir = fileURLToPath(
  new URL('../../supabase/migrations/', import.meta.url),
);

// What a Supabase project provides before our migrations run.
const supabaseStandIn = `
  create schema if not exists auth;
  create schema if not exists extensions;
  create table auth.users (id uuid primary key, email text);
  create function auth.uid() returns uuid language sql stable as $$
    select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
  $$;
  create role anon nologin;
  create role authenticated nologin;
  grant usage on schema public, auth, extensions to anon, authenticated;
  grant execute on function auth.uid() to anon, authenticated;
  alter default privileges in schema public grant all on tables to anon, authenticated;
  alter default privileges in schema public grant all on sequences to anon, authenticated;
  alter default privileges in schema public grant all on functions to anon, authenticated;
`;

export async function createDatabase({ withFixtures = true } = {}) {
  const db = await PGlite.create({ extensions: { pgcrypto } });
  await db.exec(supabaseStandIn);
  const files = readdirSync(migrationsDir)
    .filter((name) => name.endsWith('.sql'))
    .sort();
  for (const file of files) {
    await db.exec(readFileSync(`${migrationsDir}${file}`, 'utf8'));
  }
  if (withFixtures) {
    await db.exec(readFileSync(new URL('./restaurants.sql', import.meta.url), 'utf8'));
  }
  return db;
}

export async function createUser(db, email = `${randomUUID()}@example.com`) {
  const id = randomUUID();
  await db.query('insert into auth.users (id, email) values ($1, $2)', [id, email]);
  return id;
}

/**
 * Runs one statement as a signed-in user: role `authenticated` with
 * auth.uid() returning [userId], exactly like a request through the API.
 */
export async function asUser(db, userId, sql, params = []) {
  await db.query("select set_config('request.jwt.claim.sub', $1, false)", [
    userId ?? '',
  ]);
  await db.exec('set role authenticated');
  try {
    return await db.query(sql, params);
  } finally {
    await db.exec('reset role');
  }
}

/** Calls a database function as [userId] and returns its JSON result. */
export async function call(db, userId, fn, args = []) {
  const placeholders = args.map((_, index) => `$${index + 1}`).join(', ');
  const { rows } = await asUser(
    db,
    userId,
    `select public.${fn}(${placeholders}) as result`,
    args,
  );
  return rows[0].result;
}

/** Creates a user with a profile of the given role. */
export async function createMember(db, role) {
  const id = await createUser(db);
  await call(db, id, 'upsert_my_profile', [role, `Test ${role}`, '']);
  return id;
}
