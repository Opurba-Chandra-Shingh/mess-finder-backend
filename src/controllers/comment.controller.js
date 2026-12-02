// Comments under the posts of the newsfeed. Both kinds of posts live in `posts`.
const { query, pool } = require('../config/db');
const AppError = require('../utils/app-error');
const check = require('../utils/validate');

async function findPost(req) {
    const postType = req.params.type;
    if (postType !== 'vacancy' && postType !== 'wanted') {
        throw new AppError(400, 'Post type must be vacancy or wanted');
    }
    const postId = check.integer(req.params.id, 'Post id');

    const rows = await query('SELECT status FROM posts WHERE post_id = ? AND post_type = ?', [postId, postType]);
    if (rows.length === 0 || rows[0].status === 'removed') throw new AppError(404, 'Post not found');
    return { postId };
}

async function loadComment(commentId, viewer) {
    const rows = await query(
        `SELECT c.comment_id, c.user_id, u.full_name, u.role, c.body, c.created_at
           FROM post_comments AS c
           JOIN users AS u ON u.user_id = c.user_id
          WHERE c.comment_id = ?`,
        [commentId]
    );
    return withCanDelete(rows, viewer)[0];
}

function withCanDelete(comments, viewer) {
    return comments.map((comment) => ({
        ...comment,
        can_delete: Boolean(viewer && (viewer.role === 'admin' || viewer.id === comment.user_id)),
    }));
}

// GET /api/posts/:type/:id/comments
async function list(req, res) {
    const { postId } = await findPost(req);
    const rows = await query(
        `SELECT c.comment_id, c.user_id, u.full_name, u.role, c.body, c.created_at
           FROM post_comments AS c
           JOIN users AS u ON u.user_id = c.user_id
          WHERE c.post_id = ? AND c.is_deleted = 0
          ORDER BY c.created_at ASC, c.comment_id ASC
          LIMIT 200`,
        [postId]
    );
    res.json(withCanDelete(rows, req.user));
}

// POST /api/posts/:type/:id/comments
async function create(req, res) {
    const { postId } = await findPost(req);
    const body = check.text((req.body || {}).body, 'Comment', { max: 500 });

    const [result] = await pool.query(
        'INSERT INTO post_comments (user_id, post_id, body) VALUES (?, ?, ?)',
        [req.user.id, postId, body]
    );
    res.status(201).json(await loadComment(result.insertId, req.user));
}

// DELETE /api/comments/:id
async function remove(req, res) {
    const commentId = check.integer(req.params.id, 'Comment id');
    const rows = await query('SELECT user_id, is_deleted FROM post_comments WHERE comment_id = ?', [commentId]);
    if (rows.length === 0 || rows[0].is_deleted) throw new AppError(404, 'Comment not found');

    if (rows[0].user_id !== req.user.id && req.user.role !== 'admin') {
        throw new AppError(403, 'You can delete only your own comments');
    }
    await query('UPDATE post_comments SET is_deleted = 1 WHERE comment_id = ?', [commentId]);
    res.json({ deleted: true });
}

module.exports = { list, create, remove };
