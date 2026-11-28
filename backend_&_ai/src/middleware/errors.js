// AI-assisted change: Sends every failure as { error, ...details } with a fitting status, and never leaks internal messages.
import { AppError } from '../errors.js';

export function notFound(_request, _response, next) {
  next(new AppError(404, 'notFound'));
}

// Express recognises error handlers by their four parameters.
// eslint-disable-next-line no-unused-vars
export function errorHandler(error, _request, response, _next) {
  if (error?.type === 'entity.parse.failed') {
    response.status(400).json({ error: 'validation', field: 'body' });
    return;
  }
  if (error instanceof AppError) {
    if (error.status >= 500 && error.cause) {
      console.error(error.code, error.cause);
    }
    response.status(error.status).json({ error: error.code, ...error.details });
    return;
  }
  console.error(error);
  response.status(500).json({ error: 'serverError' });
}
