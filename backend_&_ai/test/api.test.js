// AI-assisted change: HTTP-level checks that need no Supabase project: health, unknown routes, missing setup, missing login and malformed bodies.
import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';
import { createApp } from '../src/app.js';

const keys = ['SUPABASE_URL', 'SUPABASE_PUBLISHABLE_KEY', 'SUPABASE_SECRET_KEY'];
const saved = Object.fromEntries(keys.map((key) => [key, process.env[key]]));
let server;
let base;

before(async () => {
  for (const key of keys) delete process.env[key];
  server = createApp().listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

after(() => {
  server?.close();
  for (const [key, value] of Object.entries(saved)) {
    if (value === undefined) delete process.env[key];
    else process.env[key] = value;
  }
});

const get = (path, init) => fetch(`${base}${path}`, init);

test('health works without any setup', async () => {
  const response = await get('/health');
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), { status: 'ok' });
});

test('unknown routes answer notFound', async () => {
  const response = await get('/api/nothing-here');
  assert.equal(response.status, 404);
  assert.deepEqual(await response.json(), { error: 'notFound' });
});

test('endpoints explain which setup values are missing', async () => {
  const response = await get('/api/restaurants');
  assert.equal(response.status, 503);
  assert.deepEqual(await response.json(), {
    error: 'notConfigured',
    missing: ['SUPABASE_URL', 'SUPABASE_PUBLISHABLE_KEY'],
  });
});

test('endpoints require a login once configured', async () => {
  process.env.SUPABASE_URL = 'http://127.0.0.1:9';
  process.env.SUPABASE_PUBLISHABLE_KEY = 'test-key';
  try {
    for (const [method, path] of [
      ['GET', '/api/me'],
      ['GET', '/api/restaurants'],
      ['POST', '/api/meal-codes'],
      ['POST', '/api/redemptions'],
      ['POST', '/api/sponsorships/complete'],
      ['GET', '/api/history'],
    ]) {
      const response = await get(path, { method });
      assert.equal(response.status, 401, `${method} ${path}`);
      assert.deepEqual(await response.json(), { error: 'unauthorized' });
    }
  } finally {
    delete process.env.SUPABASE_URL;
    delete process.env.SUPABASE_PUBLISHABLE_KEY;
  }
});

test('malformed JSON is a validation error', async () => {
  const response = await get('/api/meal-codes', {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: '{not json',
  });
  assert.equal(response.status, 400);
  assert.deepEqual(await response.json(), { error: 'validation', field: 'body' });
});
