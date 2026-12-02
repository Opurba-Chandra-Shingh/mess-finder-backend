// The Moderation page of the admin: take down posts that break the rules, see the latest comments.
const { query } = require('../config/db');
const AppError = require('../utils/app-error');
const check = require('../utils/validate');

function postType(word) {
    if (word !== 'vacancy' && word !== 'wanted') {
        throw new AppError(400, 'Post type must be vacancy or wanted');
    }
    return word;
}

// GET /api/admin/posts?type=vacancy&status=open&page=1
async function posts(req, res) {
    const q = req.query;
    const page = check.integer(q.page, 'Page', { fallback: 1, max: 100000 });
    const limit = check.integer(q.limit, 'Limit', { fallback: 20, max: 100 });
    const type = check.oneOf(q.type === undefined ? 'vacancy' : q.type, 'Type', ['vacancy', 'wanted']);
    const status = q.status === undefined ? null : check.oneOf(q.status, 'Status', ['open', 'closed', 'expired', 'removed']);

    const where = ['p.post_type = ?'];
    const params = [type];
    if (status !== null) {
        where.push('p.status = ?');
        params.push(status);
    }
    const condition = where.join(' AND ');

    const [totalRows, rows] = await Promise.all([
        query(`SELECT COUNT(*) AS total FROM posts AS p WHERE ${condition}`, params),
        query(
            `SELECT p.post_id, p.title, p.description, p.status, p.created_at,
                    IF(p.post_type = 'vacancy', me.manager_id, p.student_id) AS author_id,
                    IF(p.post_type = 'vacancy', me.mess_name, u.full_name) AS author_name,
                    (SELECT COUNT(*) FROM post_comments AS c WHERE c.post_id = p.post_id AND c.is_deleted = 0) AS comment_count
               FROM posts AS p
               LEFT JOIN messes AS me ON me.mess_id = p.mess_id
               LEFT JOIN users AS u ON u.user_id = p.student_id
              WHERE ${condition}
              ORDER BY p.created_at DESC, p.post_id DESC
              LIMIT ? OFFSET ?`,
            [...params, limit, (page - 1) * limit]
        ),
    ]);
    const total = totalRows[0].total;
    res.json({ data: rows, page, limit, total, total_pages: Math.ceil(total / limit) });
}

// PATCH /api/admin/posts/:type/:id/remove
async function removePost(req, res) {
    const type = postType(req.params.type);
    const postId = check.integer(req.params.id, 'Post id');

    const rows = await query('SELECT status FROM posts WHERE post_id = ? AND post_type = ?', [postId, type]);
    if (rows.length === 0) throw new AppError(404, 'Post not found');
    if (rows[0].status === 'removed') throw new AppError(400, 'This post is already removed');

    await query("UPDATE posts SET status = 'removed' WHERE post_id = ?", [postId]);
    res.json({ post_id: postId, status: 'removed' });
}

// GET /api/admin/comments?page=1
async function comments(req, res) {
    const page = check.integer(req.query.page, 'Page', { fallback: 1, max: 100000 });
    const limit = check.integer(req.query.limit, 'Limit', { fallback: 20, max: 100 });

    const [totalRows, rows] = await Promise.all([
        query('SELECT COUNT(*) AS total FROM post_comments WHERE is_deleted = 0'),
        query(
            `SELECT c.comment_id, c.body, c.created_at, u.user_id, u.full_name, u.role,
                    p.post_type, c.post_id, p.title AS post_title
               FROM post_comments AS c
               JOIN users AS u ON u.user_id = c.user_id
               JOIN posts AS p ON p.post_id = c.post_id
              WHERE c.is_deleted = 0
              ORDER BY c.created_at DESC, c.comment_id DESC
              LIMIT ? OFFSET ?`,
            [limit, (page - 1) * limit]
        ),
    ]);
    const total = totalRows[0].total;
    res.json({ data: rows, page, limit, total, total_pages: Math.ceil(total / limit) });
}

module.exports = { posts, removePost, comments };
