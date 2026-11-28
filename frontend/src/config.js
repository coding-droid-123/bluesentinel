/**
 * Application Configuration
 * Provides centralized backend API and WebSocket endpoints with environment variable overrides.
 */

const isSecurePage = window.location.protocol === 'https:';
const defaultApiPort = isSecurePage ? ':8443' : ':8000';
const defaultApiUrl = `${window.location.protocol}//${window.location.hostname}${defaultApiPort}`;

export const API_BASE_URL = (
  import.meta.env.VITE_API_URL || defaultApiUrl
).replace(/\/+$/, '');

export const WS_BASE_URL = (
  import.meta.env.VITE_WS_URL || API_BASE_URL.replace(/^http/, 'ws')
).replace(/\/+$/, '');
