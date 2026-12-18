const ALLOWED_METHODS = ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'];
const ALLOWED_HEADERS = ['Content-Type', 'Authorization', 'X-Requested-With'];
const EXPOSED_HEADERS = [
  'X-Performance-Request-Id',
  'X-Performance-Total-Ms',
  'X-Performance-DB-Operations',
  'X-Performance-DB-Time-Ms',
  'Server-Timing',
];
const DEVELOPMENT_ORIGINS = [
  'http://localhost:8081',
  'http://127.0.0.1:8001',
  'http://localhost:8001',
  'http://localhost:8000',
  'http://127.0.0.1:8000',
];
const PRODUCTION_ORIGINS = ['https://mmhss-school-web.vercel.app'];

function parseAllowedOrigins(value = '') {
  return String(value)
    .split(',')
    .map((origin) => origin.trim().replace(/^-+\s*/, ''))
    .filter(Boolean);
}

function createCorsMiddleware({
  cors,
  allowedOrigins = [],
  onRejectedOrigin = (origin, method) => {
    console.warn(`Rejected CORS ${method} request from unconfigured origin: ${origin}`);
  },
}) {
  if (typeof cors !== 'function') {
    throw new TypeError('A CORS middleware factory is required.');
  }

  const originAllowlist = new Set([
    ...DEVELOPMENT_ORIGINS,
    ...PRODUCTION_ORIGINS,
    ...allowedOrigins,
  ]);
  const configuredCors = cors({
    origin(origin, callback) {
      if (!origin) return callback(null, false);
      callback(null, origin);
    },
    methods: ALLOWED_METHODS,
    allowedHeaders: ALLOWED_HEADERS,
    exposedHeaders: EXPOSED_HEADERS,
    optionsSuccessStatus: 204,
  });

  return (req, res, next) => {
    const origin = req.get('Origin');
    res.vary('Origin');
    if (origin && !originAllowlist.has(origin)) {
      onRejectedOrigin(origin, req.method);
      return res.status(403).json({ message: 'Origin is not allowed.' });
    }
    return configuredCors(req, res, next);
  };
}

module.exports = { createCorsMiddleware, parseAllowedOrigins };
