// AI-assisted change: Builds what Gemini sees: house rules, the Ezwitti knowledge base and a live restaurant list. Strips personal data from messages and validates chat requests. No SDK imports, so it is unit-tested without a key.
import { readFileSync } from 'node:fs';
import { AppError } from '../../../../src/errors.js';

export const MAX_MESSAGES = 20;
export const MAX_MESSAGE_LENGTH = 1000;
/** Only the most recent turns are sent, to stay well inside free-tier limits. */
export const TURNS_SENT = 10;

export function loadKnowledgeBase() {
  return readFileSync(new URL('./knowledge_base/ezwitti.md', import.meta.url), 'utf8')
    .replace(/<!--[\s\S]*?-->/g, '')
    .trim();
}

const RULES = `You are the Ezwitti assistant (مساعد عزوتي) inside the Ezwitti app in Amman, Jordan.
Rules:
1. Answer only about Ezwitti: how it works, account types, sponsoring meals, collecting meals, codes, payment at the restaurant, privacy, and the participating restaurants listed below. For anything else, politely decline in one sentence and suggest a question about Ezwitti.
2. Reply in the language of the user's last message. For Arabic use clear Modern Standard Arabic. Keep answers short: at most five sentences or a short list.
3. Never ask for, store or repeat personal data (names, phone numbers, emails, addresses, ID numbers, passwords). If a message contains such data, ignore it and do not mention it.
4. Use only the knowledge and the live restaurant list below. Never invent restaurants, dishes, prices, stock, rules or features. If you are not sure, say so and point to Account -> Help and FAQ.
5. You cannot act for the user (issue codes, pay, scan, change accounts). Explain where in the app to do it.
6. Payment always happens at the restaurant, outside the app.`;

/** One line per restaurant, in both languages, from the restaurants service shape. */
export function formatRestaurants(restaurants, { now = new Date() } = {}) {
  if (!restaurants) {
    return 'Live restaurant data is unavailable right now. Do not guess availability.';
  }
  if (restaurants.length === 0) return 'No participating restaurants right now.';
  const lines = restaurants.map((r) => {
    const status = r.open ? 'open' : 'closed';
    const dishes = r.meals
      .map((m) => `${m.nameEn} (${m.nameAr})${m.available ? '' : ' [unavailable]'}`)
      .join(', ');
    return (
      `- ${r.nameEn} (${r.nameAr}), ${r.areaEn} (${r.areaAr}): ${status}, ` +
      `${r.available} sponsored meals ready, ${r.price.toFixed(2)} JOD per meal` +
      `${r.original ? ', an Ezwitti restaurant' : ''}. Dishes: ${dishes || 'none listed'}.`
    );
  });
  return `Updated ${now.toISOString()}:\n${lines.join('\n')}`;
}

export function buildSystemInstruction({ knowledge, restaurants, now }) {
  return [
    RULES,
    '## Knowledge',
    knowledge,
    '## Participating restaurants right now',
    formatRestaurants(restaurants, { now }),
  ].join('\n\n');
}

const EMAIL = /[\p{L}\p{N}._%+-]+@[\p{L}\p{N}.-]+\.[\p{L}]{2,}/gu;
// Seven or more digits (Western or Arabic-Indic), allowing spaces, dashes and a leading +.
const PHONE = /\+?[0-9٠-٩](?:[\s-]?[0-9٠-٩]){6,}/gu;

/** Removes email addresses and phone numbers before text leaves the server. */
export function redactPersonalData(text) {
  return text.replace(EMAIL, '[removed]').replace(PHONE, '[removed]');
}

/**
 * Validates `{ messages: [{ role: 'user' | 'assistant', text }] }`. The last
 * message must be the user's. Returns Gemini `contents` for the most recent
 * turns, with personal data removed.
 */
export function toGeminiContents(body) {
  const fail = (field) => new AppError(400, 'validation', { field });
  if (!body || typeof body !== 'object' || !Array.isArray(body.messages)) {
    throw fail('messages');
  }
  const { messages } = body;
  if (messages.length === 0 || messages.length > MAX_MESSAGES) throw fail('messages');
  for (const [index, message] of messages.entries()) {
    if (
      !message ||
      !['user', 'assistant'].includes(message.role) ||
      typeof message.text !== 'string' ||
      message.text.trim().length === 0 ||
      message.text.length > MAX_MESSAGE_LENGTH
    ) {
      throw fail(`messages[${index}]`);
    }
  }
  if (messages.at(-1).role !== 'user') throw fail('messages');
  return messages.slice(-TURNS_SENT).map((message) => ({
    role: message.role === 'assistant' ? 'model' : 'user',
    parts: [{ text: redactPersonalData(message.text.trim()) }],
  }));
}
