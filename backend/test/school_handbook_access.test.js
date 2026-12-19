const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const path = require('node:path');
const test = require('node:test');

const { authorizeRequestRole } = require('../authorization');

const serverSource = readFileSync(
  path.join(__dirname, '..', 'server.js'),
  'utf8',
);
const handbookRoutes = serverSource.slice(
  serverSource.indexOf('// Staff handbook CRUD'),
  serverSource.indexOf('// Demography CRUD'),
);

function authorize(role, allowedRoles) {
  let statusCode = 200;
  let nextCalled = false;
  const res = {
    status(code) {
      statusCode = code;
      return this;
    },
    json() {
      return this;
    },
  };

  authorizeRequestRole({
    req: { auth: { userId: `${role}-1`, role } },
    res,
    next: () => { nextCalled = true; },
    authenticate: (_req, _res, next) => next(),
    allowedRoles,
    normalizeRole: (value) => String(value || '').trim().toLowerCase(),
  });

  return { statusCode, nextCalled };
}

test('Students may read the handbook while all mutations remain Admin-only', () => {
  const getRoute = handbookRoutes.match(
    /app\.get\('\/api\/school-handbook\/:schoolId',\s*requireRecipientRole\((\[[^\]]+\])\)/,
  );
  assert.ok(getRoute, 'handbook GET route should declare recipient roles');
  const readRoles = [...getRoute[1].matchAll(/'([^']+)'/g)].map(
    (match) => match[1],
  );
  assert.deepEqual(readRoles, ['admin', 'staff', 'student']);

  const getHandler = handbookRoutes.slice(
    handbookRoutes.indexOf("app.get('/api/school-handbook/:schoolId'"),
    handbookRoutes.indexOf("app.post('/api/school-handbook'"),
  );
  assert.doesNotMatch(getHandler, /\.insertOne\(/);
  assert.match(
    handbookRoutes,
    /app\.post\('\/api\/school-handbook',\s*requireAdmin,/,
  );
  assert.match(
    handbookRoutes,
    /app\.put\('\/api\/school-handbook\/:handbookId',\s*requireAdmin,/,
  );
  assert.match(
    handbookRoutes,
    /app\.delete\('\/api\/school-handbook\/:handbookId',\s*requireAdmin,/,
  );
  assert.doesNotMatch(handbookRoutes, /app\.patch\('\/api\/school-handbook/);

  const studentRead = authorize('student', readRoles);
  assert.equal(studentRead.statusCode, 200);
  assert.equal(studentRead.nextCalled, true);

  for (const role of ['student', 'staff']) {
    const mutation = authorize(role, ['admin']);
    assert.equal(mutation.statusCode, 403, `${role} mutations are denied`);
    assert.equal(mutation.nextCalled, false);
  }

  const adminMutation = authorize('admin', ['admin']);
  assert.equal(adminMutation.statusCode, 200);
  assert.equal(adminMutation.nextCalled, true);
});