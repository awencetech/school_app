'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const express = require('express');
const { createMessageInteractionRouter } = require('../message_interaction_routes');

function createHarness() {
  const messages = new Map([
    ['direct-message', {
      id: 'direct-message',
      likes: [],
      comments: [{
        id: 'direct-comment',
        name: 'reader@example.test',
        text: 'Comment belongs to the direct message',
        createdAt: null,
      }],
    }],
    ['group-message', {
      id: 'group-message',
      likedBy: [],
      commentsAllowed: true,
      comments: [{
        id: 'group-comment',
        name: 'reader@example.test',
        text: 'Comment belongs to the group message',
        createdAt: null,
      }],
    }],
  ]);
  const collection = {
    async updateOne(selector, update) {
      const message = messages.get(selector._id);
      if (!message) return { matchedCount: 0 };
      for (const [field, value] of Object.entries(update.$set || {})) {
        message[field] = value;
      }
      for (const [field, value] of Object.entries(update.$addToSet || {})) {
        const values = Array.isArray(message[field]) ? message[field] : [];
        if (!values.includes(value)) values.push(value);
        message[field] = values;
      }
      for (const [field, value] of Object.entries(update.$pull || {})) {
        message[field] = (message[field] || []).filter((entry) => entry !== value);
      }
      return { matchedCount: 1 };
    },
    async findOne(selector) {
      const message = messages.get(selector._id);
      return message ? { likes: message.likes, likedBy: message.likedBy } : null;
    },
  };
  let commentSequence = 0;
  const app = express();
  app.use(express.json());
  const requirePtmReader = (req, res, next) => {
    const [scheme, userId] = (req.get('authorization') || '').split(' ');
    if (scheme !== 'Bearer' || !userId) {
      return res.status(401).json({ message: 'Authentication required.' });
    }
    req.auth = { userId, email: `${userId}@example.test`, role: 'student' };
    return next();
  };
  app.use('/api/messages', createMessageInteractionRouter({
    express,
    requirePtmReader,
    findMessage: async (req, id) => {
      if (req.auth.userId !== 'reader' || !messages.has(id)) return null;
      const message = messages.get(id);
      return {
        kind: id === 'group-message' ? 'group' : 'direct',
        message,
        collection,
        selector: { _id: id },
      };
    },
    getComments: async (target) => target.message.comments || [],
    saveComment: async (target, req, text) => {
      const comment = {
        id: `comment-${++commentSequence}`,
        name: req.auth.email,
        text,
        createdAt: new Date().toISOString(),
      };
      if (!Array.isArray(target.message.comments)) target.message.comments = [];
      target.message.comments.push(comment);
      return comment;
    },
  }));

  const server = app.listen(0);
  const address = server.address();
  return {
    messages,
    baseUrl: `http://127.0.0.1:${address.port}/api/messages`,
    close: () => new Promise((resolve, reject) =>
      server.close((error) => error ? reject(error) : resolve())),
  };
}

test('message likes toggle and remain unique for each authenticated user', async () => {
  const harness = createHarness();
  try {
    const url = `${harness.baseUrl}/direct-message/like`;
    const headers = { Authorization: 'Bearer reader' };
    const first = await fetch(url, { method: 'POST', headers });
    assert.equal(first.status, 200);
    assert.deepEqual(await first.json(), {
      liked: true,
      likeCount: 1,
      likes: ['reader'],
    });

    const second = await fetch(url, { method: 'POST', headers });
    assert.equal(second.status, 200);
    assert.deepEqual(await second.json(), {
      liked: false,
      likeCount: 0,
      likes: [],
    });

    await fetch(url, { method: 'POST', headers });
    assert.deepEqual(harness.messages.get('direct-message').likes, ['reader']);
  } finally {
    await harness.close();
  }
});

test('legacy group-message likes use the existing likedBy field', async () => {
  const harness = createHarness();
  try {
    const response = await fetch(`${harness.baseUrl}/group-message/like`, {
      method: 'POST',
      headers: { Authorization: 'Bearer reader' },
    });
    assert.equal(response.status, 200);
    assert.deepEqual((await response.json()).likes, ['reader']);
    assert.deepEqual(harness.messages.get('group-message').likedBy, ['reader']);
  } finally {
    await harness.close();
  }
});

test('comments are validated, saved, and returned on a later read', async () => {
  const harness = createHarness();
  try {
    const url = `${harness.baseUrl}/direct-message/comments`;
    const headers = {
      Authorization: 'Bearer reader',
      'Content-Type': 'application/json',
    };
    const empty = await fetch(url, {
      method: 'POST',
      headers,
      body: JSON.stringify({ text: '   ' }),
    });
    assert.equal(empty.status, 422);
    assert.equal(harness.messages.get('direct-message').comments.length, 1);

    const posted = await fetch(url, {
      method: 'POST',
      headers,
      body: JSON.stringify({ text: ' Saved comment ' }),
    });
    assert.equal(posted.status, 201);
    const savedComment = await posted.json();
    assert.deepEqual(savedComment, {
      id: 'comment-1',
      name: 'reader@example.test',
      text: 'Saved comment',
      createdAt: harness.messages.get('direct-message').comments.at(-1).createdAt,
    });

    const reopened = await fetch(url, {
      headers: { Authorization: 'Bearer reader' },
    });
    assert.equal(reopened.status, 200);
    assert.deepEqual(await reopened.json(), harness.messages.get('direct-message').comments);

    const otherMessage = await fetch(
      `${harness.baseUrl}/group-message/comments`,
      { headers: { Authorization: 'Bearer reader' } },
    );
    assert.equal(otherMessage.status, 200);
    assert.deepEqual(await otherMessage.json(), [{
      id: 'group-comment',
      name: 'reader@example.test',
      text: 'Comment belongs to the group message',
      createdAt: null,
    }]);
  } finally {
    await harness.close();
  }
});

test('message interactions require authentication and inbox visibility', async () => {
  const harness = createHarness();
  try {
    const unauthenticated = await fetch(`${harness.baseUrl}/direct-message/comments`);
    assert.equal(unauthenticated.status, 401);

    const unauthenticatedLike = await fetch(
      `${harness.baseUrl}/direct-message/like`,
      { method: 'POST' },
    );
    assert.equal(unauthenticatedLike.status, 401);

    const outsideInbox = await fetch(`${harness.baseUrl}/direct-message/comments`, {
      headers: { Authorization: 'Bearer other-user' },
    });
    assert.equal(outsideInbox.status, 404);

    const invalidIdLike = await fetch(`${harness.baseUrl}/not-an-object-id/like`, {
      method: 'POST',
      headers: { Authorization: 'Bearer reader' },
    });
    assert.equal(invalidIdLike.status, 404);
    assert.deepEqual(await invalidIdLike.json(), { message: 'Message not found.' });

    const invalidIdComments = await fetch(
      `${harness.baseUrl}/not-an-object-id/comments`,
      { headers: { Authorization: 'Bearer reader' } },
    );
    assert.equal(invalidIdComments.status, 404);
    assert.deepEqual(await invalidIdComments.json(), { message: 'Message not found.' });

    const invalidIdCommentPost = await fetch(
      `${harness.baseUrl}/not-an-object-id/comments`,
      {
        method: 'POST',
        headers: {
          Authorization: 'Bearer reader',
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ text: 'Should not persist' }),
      },
    );
    assert.equal(invalidIdCommentPost.status, 404);
    assert.deepEqual(await invalidIdCommentPost.json(), { message: 'Message not found.' });
  } finally {
    await harness.close();
  }
});

test('Render starts the backend server that mounts the message interaction router', () => {
  const serverSource = fs.readFileSync(
    path.join(__dirname, '..', 'server.js'),
    'utf8',
  );
  const routerSource = fs.readFileSync(
    path.join(__dirname, '..', 'message_interaction_routes.js'),
    'utf8',
  );
  const renderConfig = fs.readFileSync(
    path.join(__dirname, '..', '..', 'render.yaml'),
    'utf8',
  );
  const packageConfig = JSON.parse(fs.readFileSync(
    path.join(__dirname, '..', 'package.json'),
    'utf8',
  ));

  assert.match(serverSource, /require\(['"]\.\/message_interaction_routes['"]\)/);
  assert.match(routerSource, /router\.post\(['"]\/:id\/like['"]/);
  assert.match(routerSource, /router\.get\(['"]\/:id\/comments['"]/);
  assert.match(routerSource, /router\.post\(['"]\/:id\/comments['"]/);
  assert.match(
    serverSource,
    /app\.use\(['"]\/api\/messages['"],\s*createMessageInteractionRouter\(/,
  );
  assert.equal(packageConfig.scripts.start, 'node server.js');
  assert.match(renderConfig, /rootDir:\s*backend/);
  assert.match(renderConfig, /startCommand:\s*npm start/);
});