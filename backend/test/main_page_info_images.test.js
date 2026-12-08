'use strict';

const assert = require('node:assert/strict');
const test = require('node:test');
const {
  createMainPageInfoResponsePipeline,
  externalizeLargeSchoolPhotos,
  getMainPageInfoImageField,
  imageVersionToken,
  parseMainPageInfoImage,
} = require('../main_page_info_images');
const { detectImageContentType, parseBase64Image } = require('../image_optimizer');

const jpegBytes = Buffer.from([
  0xff, 0xd8, 0xff, 0xdb, 0x00, 0x43, 0x00, 0x01,
  0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09,
  0x0a, 0x0b, 0x0c, 0x0d,
]);
const jpegBase64 = jpegBytes.toString('base64');

test('large public profile photos become versioned URLs without changing response field types', () => {
  const document = {
    updatedAt: '2026-01-02T03:04:05.000Z',
    schoolContent: {
      founder: { name: 'Founder', photo: '' },
      secretary: { name: 'Secretary', photo: '' },
      headmaster: { name: 'Headmaster', photo: '' },
      members: [{ name: 'Member', photo: '' }],
    },
    _imageMetadata: {
      founder: true,
      secretary: false,
      headmaster: true,
      members: [true],
    },
  };

  const response = externalizeLargeSchoolPhotos(
    document,
    'https://school.example/api/mainpage-info/image',
  );
  assert.equal(typeof response.schoolContent.founder.photo, 'string');
  assert.match(response.schoolContent.founder.photo, /^https:\/\/school\.example\/api\/mainpage-info\/image\/founder\?v=[a-f0-9]{24}$/);
  assert.equal(response.schoolContent.secretary.photo, '');
  assert.match(response.schoolContent.headmaster.photo, /\/headmaster\?v=/);
  assert.match(response.schoolContent.members[0].photo, /\/member-0\?v=/);
  assert.equal(document.schoolContent.founder.photo, '');
  assert.equal('_imageMetadata' in response, false);
  assert.equal(imageVersionToken(document.updatedAt), new URL(response.schoolContent.founder.photo).searchParams.get('v'));
});

test('image lookup only permits public school profile fields and preserves narrow projections', () => {
  assert.deepEqual(getMainPageInfoImageField('founder').projection, {
    'schoolContent.founder.photo': 1,
    updatedAt: 1,
  });
  assert.deepEqual(getMainPageInfoImageField('member-2').projection, {
    'schoolContent.members': { $slice: [2, 1] },
    updatedAt: 1,
  });
  assert.equal(getMainPageInfoImageField('gradePage.grade10.students.0.photo'), null);
  assert.equal(getMainPageInfoImageField('member-10001'), null);
  assert.equal(parseMainPageInfoImage(null, 'founder'), null);

  const document = {
    schoolContent: { founder: { photo: jpegBase64 } },
  };
  assert.deepEqual(parseMainPageInfoImage(document, 'founder'), {
    buffer: jpegBytes,
    contentType: 'image/jpeg',
  });
});

test('Mongo response projection removes large raw base64 photos and returns presence metadata', () => {
  const pipeline = createMainPageInfoResponsePipeline();
  assert.deepEqual(pipeline[0], { $limit: 1 });
  assert.equal(pipeline[1].$set._imageMetadata.founder.$let.vars.value.$convert.input, '$schoolContent.founder.photo');
  assert.equal(pipeline[1].$set._imageMetadata.members.$cond[1].$map.input, '$schoolContent.members');
  assert.equal(pipeline[2].$set['schoolContent.headmaster.photo'].$let.in.$cond[1], '');
});

test('image data decoding validates image bytes and derives MIME types for legacy base64', () => {
  assert.deepEqual(parseBase64Image(jpegBase64), {
    buffer: jpegBytes,
    contentType: 'image/jpeg',
  });
  assert.deepEqual(parseBase64Image(`data:image/jpeg;base64,${jpegBase64}`), {
    buffer: jpegBytes,
    contentType: 'image/jpeg',
  });
  assert.equal(parseBase64Image('not-an-image'), null);
  assert.equal(detectImageContentType(Buffer.from('not an image'), 'application/octet-stream'), 'application/octet-stream');
});

test('image lookup decodes a percent-encoded legacy data URI', () => {
  const document = {
    schoolContent: {
      founder: {
        photo: encodeURIComponent(`data:image/jpeg;base64,${jpegBase64}`),
      },
    },
  };

  assert.deepEqual(parseMainPageInfoImage(document, 'founder'), {
    buffer: jpegBytes,
    contentType: 'image/jpeg',
  });
});
