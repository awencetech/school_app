'use strict';

const { createHash } = require('node:crypto');
const { parseBase64Image } = require('./image_optimizer');
const { normalizeImageReference } = require('./main_page_info_normalization');

const LARGE_PHOTO_CHARACTERS = 32 * 1024;
const PROFILE_PHOTO_FIELDS = ['founder', 'secretary', 'headmaster'];

function photoString(input) {
  return {
    $convert: {
      input,
      to: 'string',
      onError: '',
      onNull: '',
    },
  };
}

function isLargeBase64Image(input) {
  return {
    $let: {
      vars: { value: photoString(input) },
      in: {
        $and: [
          { $gt: [{ $strLenBytes: '$$value' }, LARGE_PHOTO_CHARACTERS] },
          {
            $regexMatch: {
              input: '$$value',
              regex: '^(?:data:image/[A-Za-z0-9.+-]+;base64,)?[A-Za-z0-9+/\\r\\n]+={0,2}$',
            },
          },
        ],
      },
    },
  };
}

function withoutLargeBase64Image(input) {
  return {
    $let: {
      vars: { value: input },
      in: { $cond: [isLargeBase64Image('$$value'), '', '$$value'] },
    },
  };
}

function createMainPageInfoResponsePipeline() {
  const metadataStage = {
    _imageMetadata: {
      founder: isLargeBase64Image('$schoolContent.founder.photo'),
      secretary: isLargeBase64Image('$schoolContent.secretary.photo'),
      headmaster: isLargeBase64Image('$schoolContent.headmaster.photo'),
      members: {
        $cond: [
          { $isArray: '$schoolContent.members' },
          {
            $map: {
              input: '$schoolContent.members',
              as: 'member',
              in: {
                $cond: [
                  { $eq: [{ $type: '$$member' }, 'object'] },
                  isLargeBase64Image('$$member.photo'),
                  false,
                ],
              },
            },
          },
          [],
        ],
      },
    },
  };

  const cleanPhotoStage = {
    'schoolContent.founder.photo': withoutLargeBase64Image('$schoolContent.founder.photo'),
    'schoolContent.secretary.photo': withoutLargeBase64Image('$schoolContent.secretary.photo'),
    'schoolContent.headmaster.photo': withoutLargeBase64Image('$schoolContent.headmaster.photo'),
    'schoolContent.members': {
      $cond: [
        { $isArray: '$schoolContent.members' },
        {
          $map: {
            input: '$schoolContent.members',
            as: 'member',
            in: {
              $cond: [
                { $eq: [{ $type: '$$member' }, 'object'] },
                {
                  $mergeObjects: [
                    '$$member',
                    { photo: withoutLargeBase64Image('$$member.photo') },
                  ],
                },
                '$$member',
              ],
            },
          },
        },
        '$schoolContent.members',
      ],
    },
  };

  return [{ $limit: 1 }, { $set: metadataStage }, { $set: cleanPhotoStage }];
}

function imageVersionToken(updatedAt) {
  return createHash('sha256')
    .update(String(updatedAt ?? 'unversioned'))
    .digest('hex')
    .slice(0, 24);
}

function mainPageImageUrl(baseUrl, key, updatedAt) {
  return `${baseUrl}/${key}?v=${imageVersionToken(updatedAt)}`;
}

function externalizeLargeSchoolPhotos(document, imageBaseUrl) {
  if (!document || typeof document !== 'object') return document;

  const result = { ...document };
  const metadata = result._imageMetadata || {};
  delete result._imageMetadata;

  if (!result.schoolContent || typeof result.schoolContent !== 'object') return result;
  const schoolContent = { ...result.schoolContent };
  result.schoolContent = schoolContent;

  for (const field of PROFILE_PHOTO_FIELDS) {
    const profile = schoolContent[field];
    if (metadata[field] === true && profile && typeof profile === 'object') {
      schoolContent[field] = {
        ...profile,
        photo: mainPageImageUrl(imageBaseUrl, field, result.updatedAt),
      };
    }
  }

  if (Array.isArray(schoolContent.members)) {
    schoolContent.members = schoolContent.members.map((member, index) => {
      if (metadata.members?.[index] !== true || !member || typeof member !== 'object') {
        return member;
      }
      return {
        ...member,
        photo: mainPageImageUrl(imageBaseUrl, `member-${index}`, result.updatedAt),
      };
    });
  }

  return result;
}

function getMainPageInfoImageField(key) {
  if (PROFILE_PHOTO_FIELDS.includes(key)) {
    return {
      projection: { [`schoolContent.${key}.photo`]: 1, updatedAt: 1 },
      getValue: (document) => document.schoolContent?.[key]?.photo,
    };
  }

  const memberMatch = String(key).match(/^member-(0|[1-9]\d*)$/);
  if (!memberMatch) return null;
  const index = Number(memberMatch[1]);
  if (!Number.isSafeInteger(index) || index > 10000) return null;

  return {
    projection: { 'schoolContent.members': { $slice: [index, 1] }, updatedAt: 1 },
    getValue: (document) => document.schoolContent?.members?.[0]?.photo,
  };
}

function parseMainPageInfoImage(document, key) {
  const field = getMainPageInfoImageField(key);
  if (!field || !document || typeof document !== 'object') return null;
  return parseBase64Image(normalizeImageReference(field.getValue(document)));
}

module.exports = {
  createMainPageInfoResponsePipeline,
  externalizeLargeSchoolPhotos,
  getMainPageInfoImageField,
  imageVersionToken,
  mainPageImageUrl,
  parseMainPageInfoImage,
};
