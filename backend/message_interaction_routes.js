'use strict';

function uniqueLikes(values) {
  return [...new Set((Array.isArray(values) ? values : [])
    .map((value) => String(value).trim())
    .filter(Boolean))];
}

function normalizeComment(comment) {
  return {
    id: String(comment?.id || comment?._id || ''),
    name: String(
      comment?.name || comment?.userName || comment?.studentName || '',
    ),
    text: String(comment?.text || comment?.comment || ''),
    createdAt: comment?.createdAt || null,
  };
}

function createMessageInteractionRouter({
  express,
  requirePtmReader,
  findMessage,
  getComments,
  saveComment,
}) {
  const router = express.Router();
  router.use(requirePtmReader);

  router.post('/:id/like', async (req, res) => {
    try {
      const target = await findMessage(req, req.params.id);
      const userId = String(req.auth?.userId || '').trim();
      if (!target || !userId) {
        return res.status(404).json({ message: 'Message not found.' });
      }

      const field = target.kind === 'group' ? 'likedBy' : 'likes';
      const currentLikes = uniqueLikes(target.message[field]);
      const alreadyLiked = currentLikes.includes(userId);
      const selector = alreadyLiked
        ? { ...target.selector, [field]: userId }
        : { ...target.selector, [field]: { $ne: userId } };
      const update = alreadyLiked
        ? {
            $pull: { [field]: userId },
            $set: { updatedAt: new Date().toISOString() },
          }
        : {
            $addToSet: { [field]: userId },
            $set: { updatedAt: new Date().toISOString() },
          };

      const result = await target.collection.updateOne(selector, update);
      if (!result.matchedCount) {
        const stillVisible = await findMessage(req, req.params.id);
        if (!stillVisible) {
          return res.status(404).json({ message: 'Message not found.' });
        }
      }

      const saved = await target.collection.findOne(target.selector, {
        projection: { [field]: 1 },
      });
      if (!saved) return res.status(404).json({ message: 'Message not found.' });
      const likes = uniqueLikes(saved[field]);
      return res.json({
        liked: likes.includes(userId),
        likeCount: likes.length,
        likes,
      });
    } catch (error) {
      console.error(
        'POST /api/messages/:id/like failed:',
        error instanceof Error ? error.name : 'Unknown error',
      );
      return res.status(500).json({ message: 'Unable to update like.' });
    }
  });

  router.get('/:id/comments', async (req, res) => {
    try {
      const target = await findMessage(req, req.params.id);
      if (!target) return res.status(404).json({ message: 'Message not found.' });
      const comments = await getComments(target);
      return res.json(comments.map(normalizeComment));
    } catch (error) {
      console.error(
        'GET /api/messages/:id/comments failed:',
        error instanceof Error ? error.name : 'Unknown error',
      );
      return res.status(500).json({ message: 'Unable to load comments.' });
    }
  });

  router.post('/:id/comments', async (req, res) => {
    try {
      const target = await findMessage(req, req.params.id);
      if (!target) return res.status(404).json({ message: 'Message not found.' });
      const text = String(req.body?.text || req.body?.comment || '').trim();
      if (!text) {
        return res.status(422).json({ message: 'Comment text is required.' });
      }
      const comment = await saveComment(target, req, text);
      return res.status(201).json(normalizeComment(comment));
    } catch (error) {
      if (error?.statusCode === 403) {
        return res.status(403).json({ message: error.message });
      }
      console.error(
        'POST /api/messages/:id/comments failed:',
        error instanceof Error ? error.name : 'Unknown error',
      );
      return res.status(500).json({ message: 'Unable to add comment.' });
    }
  });

  return router;
}

module.exports = { createMessageInteractionRouter };