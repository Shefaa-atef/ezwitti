// AI-assisted change: The only file that talks to Google's Gemini API. Loads the SDK lazily and turns quota and service failures into friendly error codes.
//
// TODO(setup): needs GEMINI_API_KEY (free from https://aistudio.google.com)
// in backend_&_ai/.env. On the free tier Google may use prompts to improve its
// products, which is why prompt.js never sends names, emails or phone numbers.
import { AppError } from '../../../../src/errors.js';
import { requireConfig } from '../../../../src/config/env.js';

let client;

async function geminiClient(apiKey) {
  if (!client) {
    const { GoogleGenAI } = await import('@google/genai');
    client = new GoogleGenAI({ apiKey });
  }
  return client;
}

/** Sends one conversation to Gemini and returns the reply text. */
export async function askGemini({ systemInstruction, contents }) {
  const { geminiApiKey, geminiModel } = requireConfig(['geminiApiKey']);
  const ai = await geminiClient(geminiApiKey);
  try {
    const response = await ai.models.generateContent({
      model: geminiModel,
      contents,
      config: { systemInstruction, temperature: 0.3, maxOutputTokens: 700 },
    });
    const text = response.text?.trim();
    if (!text) throw new AppError(502, 'assistantUnavailable');
    return text;
  } catch (error) {
    if (error instanceof AppError) throw error;
    // 429: the free-tier quota ran out for now.
    const busy = error?.status === 429 || /RESOURCE_EXHAUSTED/.test(String(error?.message));
    const failure = new AppError(busy ? 503 : 502, busy ? 'assistantBusy' : 'assistantUnavailable');
    failure.cause = error;
    throw failure;
  }
}
