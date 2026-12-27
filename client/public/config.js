// Global Configuration for RhinoVoyage Frontend
(function () {
  const isDirectBackend = window.location.port === '5000';
  const forceLocal =
    typeof localStorage !== 'undefined' &&
    localStorage.getItem('RHINO_USE_LOCAL_API') === 'true';
  const isHttpsHosted =
    window.location.protocol === 'https:' &&
    window.location.hostname !== 'localhost' &&
    window.location.hostname !== '127.0.0.1';

  if (isDirectBackend || forceLocal) {
    window.API_BASE_URL = 'http://localhost:5000/api';
  } else if (isHttpsHosted) {
    // Same-origin Vercel Serverless API (24x7, zero CORS, no credit card, no Render sleep)
    window.API_BASE_URL = `${window.location.origin}/api`;
  } else {
    // Local file:/// or Live Server preview fallback
    window.API_BASE_URL = 'https://rhinovoyage.com/api';
  }

  // Global helper guaranteeing safe API URL
  window.getRhinoApiUrl = function () {
    return window.API_BASE_URL || `${window.location.origin}/api`;
  };
})();
