// AI-assisted change: Minimal request-body validators that fail with { error: 'validation', field }.
import { AppError } from './errors.js';

const invalid = (field) => new AppError(400, 'validation', { field });

export function requireObject(value, field = 'body') {
  if (value === null || typeof value !== 'object' || Array.isArray(value)) {
    throw invalid(field);
  }
  return value;
}

export function requireInt(value, field, { min, max } = {}) {
  if (!Number.isInteger(value)) throw invalid(field);
  if (min !== undefined && value < min) throw invalid(field);
  if (max !== undefined && value > max) throw invalid(field);
  return value;
}

export function requireString(value, field, { maxLength = 200 } = {}) {
  if (typeof value !== 'string' || value.trim().length === 0) {
    throw invalid(field);
  }
  if (value.length > maxLength) throw invalid(field);
  return value.trim();
}

export function optionalString(value, field, { maxLength = 200 } = {}) {
  if (value === undefined || value === null) return '';
  if (typeof value !== 'string' || value.length > maxLength) {
    throw invalid(field);
  }
  return value.trim();
}

export function optionalBoolean(value, field) {
  if (value === undefined) return undefined;
  if (typeof value !== 'boolean') throw invalid(field);
  return value;
}

export function requireEnum(value, field, allowed) {
  if (!allowed.includes(value)) throw invalid(field);
  return value;
}
