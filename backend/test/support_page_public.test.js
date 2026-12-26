const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const path = require('node:path');
const test = require('node:test');

const serverSource = readFileSync(
  path.join(__dirname, '..', 'server.js'),
  'utf8',
);

const supportRoutes = serverSource.slice(
  serverSource.indexOf('// Support page CRUD'),
  serverSource.indexOf('// Support page CRUD end'),
);

test('public support-page GET has no authentication middleware', () => {
  assert.match(supportRoutes, /app\.get\('\/api\/support-page', async \(req, res\) =>/);
  assert.doesNotMatch(
    supportRoutes.slice(0, supportRoutes.indexOf("app.post('/api/support-page'")),
    /requireRecipientRole|requireAdmin|requireAuth/,
  );
});

test('support-page mutations remain admin-only', () => {
  assert.match(supportRoutes, /app\.post\('\/api\/support-page', requireAdmin,/);
  assert.match(supportRoutes, /app\.put\('\/api\/support-page\/\:id', requireAdmin,/);
  assert.match(supportRoutes, /app\.delete\('\/api\/support-page\/\:id', requireAdmin,/);
});

test('support-page public response excludes internal timestamps', () => {
  const sanitizer = supportRoutes.slice(
    supportRoutes.indexOf('function sanitizeSupportPageItem'),
    supportRoutes.indexOf("app.get('/api/support-page'"),
  );
  assert.doesNotMatch(sanitizer, /createdAt|updatedAt|password|credential|token|authorization/i);
  assert.match(sanitizer, /title:/);
  assert.match(sanitizer, /description:/);
  assert.match(sanitizer, /category:/);
});
