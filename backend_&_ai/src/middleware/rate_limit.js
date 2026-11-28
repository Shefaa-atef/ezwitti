// AI-assisted change: Small in-memory per-user rate limiter for the single-instance demo server.

/**
 * Allows `limit` requests per `windowMs` for each signed-in user. Memory only,
 * which suits one local server; a deployed API would use a shared store.
 */
export function rateLimit({ limit, windowMs, now = () => Date.now() }) {
  const hits = new Map();
  return (request, response, next) => {
    const key = request.user?.id ?? request.ip;
    const time = now();
    const recent = (hits.get(key) ?? []).filter((t) => time - t < windowMs);
    if (recent.length >= limit) {
      const retryAfter = Math.ceil((windowMs - (time - recent[0])) / 1000);
      response.set('Retry-After', String(retryAfter));
      response.status(429).json({ error: 'tooManyRequests', retryAfter });
      return;
    }
    recent.push(time);
    hits.set(key, recent);
    next();
  };
}
