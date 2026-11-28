// AI-assisted change: Tests the hackathon assistant without a Gemini key: prompt contents, live restaurant list, personal-data removal, request validation, the chat route with a fake Gemini, and busy/notConfigured answers.
import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';
import { createApp } from '../../src/app.js';
import { AppError } from '../../src/errors.js';
import { askGemini } from '../src/modules/ai_assistant/gemini.js';
import {
  buildSystemInstruction,
  formatRestaurants,
  loadKnowledgeBase,
  redactPersonalData,
  toGeminiContents,
  TURNS_SENT,
} from '../src/modules/ai_assistant/prompt.js';
import { assistantRouter } from '../src/modules/ai_assistant/routes.js';

const restaurants = [
  {
    id: 1,
    nameAr: 'دار عزوتي',
    nameEn: 'Dar Ezwitti',
    areaAr: 'جبل اللويبدة',
    areaEn: 'Jabal Al Lweibdeh',
    price: 2,
    original: true,
    open: true,
    available: 18,
    meals: [
      { nameEn: 'Chicken and rice', nameAr: 'دجاج مشوي مع الأرز', available: true },
      { nameEn: 'Falafel platter', nameAr: 'فلافل متكاملة', available: false },
    ],
  },
  {
    id: 4,
    nameAr: 'سفرة عمّان',
    nameEn: 'Sofret Amman',
    areaAr: 'الصويفية',
    areaEn: 'Sweifieh',
    price: 3,
    original: false,
    open: false,
    available: 0,
    meals: [],
  },
];

test('the knowledge base covers the core flows in both languages', () => {
  const knowledge = loadKnowledgeBase();
  assert.ok(!knowledge.includes('<!--'), 'the authoring note is stripped');
  for (const phrase of ['five minutes', 'خمس دقائق', 'outside the app', 'Sponsor (عازم)', 'Privacy']) {
    assert.ok(knowledge.includes(phrase), phrase);
  }
});

test('the live restaurant list states stock, status, price and dishes', () => {
  const text = formatRestaurants(restaurants, { now: new Date('2026-11-27T12:00:00Z') });
  assert.match(text, /Dar Ezwitti \(دار عزوتي\), Jabal Al Lweibdeh .*: open, 18 sponsored meals ready, 2\.00 JOD/);
  assert.match(text, /an Ezwitti restaurant/);
  assert.match(text, /Falafel platter \(فلافل متكاملة\) \[unavailable\]/);
  assert.match(text, /Sofret Amman .*: closed, 0 sponsored meals ready/);
  assert.match(formatRestaurants(null), /unavailable right now/);
});

test('the instruction carries the rules, the knowledge and the restaurants', () => {
  const instruction = buildSystemInstruction({
    knowledge: 'KNOWLEDGE',
    restaurants,
    now: new Date('2026-11-27T12:00:00Z'),
  });
  assert.match(instruction, /Answer only about Ezwitti/);
  assert.match(instruction, /Never ask for, store or repeat personal data/);
  assert.match(instruction, /Reply in the language of the user's last message/);
  assert.ok(instruction.indexOf('KNOWLEDGE') < instruction.indexOf('Dar Ezwitti'));
});

test('emails and phone numbers never leave the server', () => {
  assert.equal(
    redactPersonalData('I am omar@example.com, call +962 79 123 4567 or ٠٧٩١٢٣٤٥٦٧'),
    'I am [removed], call [removed] or [removed]',
  );
  assert.equal(redactPersonalData('Do you have 18 meals at 2.00 JOD?'), 'Do you have 18 meals at 2.00 JOD?');
});

test('chat requests are validated and trimmed to recent turns', () => {
  const field = (body) => {
    try {
      toGeminiContents(body);
    } catch (error) {
      return error.details.field;
    }
    return null;
  };
  assert.equal(field(undefined), 'messages');
  assert.equal(field({ messages: [] }), 'messages');
  assert.equal(field({ messages: [{ role: 'system', text: 'hi' }] }), 'messages[0]');
  assert.equal(field({ messages: [{ role: 'user', text: 'x'.repeat(1001) }] }), 'messages[0]');
  assert.equal(field({ messages: [{ role: 'user', text: 'hi' }, { role: 'assistant', text: 'yo' }] }), 'messages');

  const long = Array.from({ length: 15 }, (_, i) => ({
    role: i % 2 === 0 ? 'user' : 'assistant',
    text: `message ${i}`,
  }));
  const contents = toGeminiContents({ messages: long });
  assert.equal(contents.length, TURNS_SENT);
  assert.equal(contents.at(-1).role, 'user');
  assert.ok(contents.some((c) => c.role === 'model'));
  assert.deepEqual(contents.at(-1).parts, [{ text: 'message 14' }]);
});

test('without a key the assistant reports notConfigured before calling Google', async () => {
  const saved = process.env.GEMINI_API_KEY;
  delete process.env.GEMINI_API_KEY;
  try {
    await assert.rejects(
      askGemini({ systemInstruction: 'x', contents: [] }),
      (error) => error.code === 'notConfigured' && error.details.missing[0] === 'GEMINI_API_KEY',
    );
  } finally {
    if (saved !== undefined) process.env.GEMINI_API_KEY = saved;
  }
});

let server;
let base;
const asked = [];
let failNext = null;

before(async () => {
  const router = assistantRouter({
    authenticate: (request, _response, next) => {
      request.user = { id: 'user-1' };
      request.db = {};
      next();
    },
    loadRestaurants: async () => restaurants,
    ask: async (prompt) => {
      asked.push(prompt);
      if (failNext) {
        const error = failNext;
        failNext = null;
        throw error;
      }
      return 'رد تجريبي';
    },
  });
  server = createApp({ routers: [router] }).listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

after(() => server?.close());

const chat = (body) =>
  fetch(`${base}/api/assistant/chat`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify(body),
  });

test('the chat route answers with Gemini text, live data and no personal data', async () => {
  const response = await chat({
    messages: [{ role: 'user', text: 'أي المطاعم فيها وجبات الآن؟ رقمي 0791234567' }],
  });
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), { reply: 'رد تجريبي' });
  const prompt = asked.at(-1);
  assert.match(prompt.systemInstruction, /18 sponsored meals ready/);
  assert.equal(prompt.contents[0].parts[0].text, 'أي المطاعم فيها وجبات الآن؟ رقمي [removed]');
});

test('the chat route reports a busy quota and bad requests clearly', async () => {
  failNext = new AppError(503, 'assistantBusy');
  const busy = await chat({ messages: [{ role: 'user', text: 'hello' }] });
  assert.equal(busy.status, 503);
  assert.deepEqual(await busy.json(), { error: 'assistantBusy' });
  const bad = await chat({ messages: 'hello' });
  assert.equal(bad.status, 400);
  assert.deepEqual(await bad.json(), { error: 'validation', field: 'messages' });
});
