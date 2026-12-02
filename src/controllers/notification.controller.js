// Notifications: stored in `alerts` with alert_type = 'notification'.
const { query } = require('../config/db');
const AppError = require('../utils/app-error');
const check = require('../utils/validate');

// GET /api/notifications?unread=1&page=1
async function list(req, res) {
    const page = check.integer(req.query.page, 'Page', { fallback: 1, max: 100000 });
    const limit = check.integer(req.query.limit, 'Limit', { fallback: 20, max: 100 });
    const onlyUnread = req.query.unread === '1' || req.query.unread === 'true';

    const where = onlyUnread
        ? "alert_type = 'notification' AND user_id = ? AND is_read = 0"
        : "alert_type = 'notification' AND user_id = ?";
    const [totalRows, rows, unread] = await Promise.all([
        query(`SELECT COUNT(*) AS total FROM alerts WHERE ${where}`, [req.user.id]),
        query(
            `SELECT alert_id AS notification_id, body AS message, is_read, created_at
               FROM alerts
              WHERE ${where}
              ORDER BY created_at DESC, alert_id DESC
              LIMIT ? OFFSET ?`,
            [req.user.id, limit, (page - 1) * limit]
        ),
        query("SELECT COUNT(*) AS n FROM alerts WHERE alert_type = 'notification' AND user_id = ? AND is_read = 0", [req.user.id]),
    ]);

    const total = totalRows[0].total;
    res.json({ data: rows, page, limit, total, total_pages: Math.ceil(total / limit), unread_count: unread[0].n });
}

// PATCH /api/notifications/:id/read
async function markRead(req, res) {
    const id = check.integer(req.params.id, 'Notification id');
    const result = await query(
        "UPDATE alerts SET is_read = 1 WHERE alert_id = ? AND user_id = ? AND alert_type = 'notification'",
        [id, req.user.id]
    );
    if (result.affectedRows === 0) throw new AppError(404, 'Notification not found');
    res.json({ notification_id: id, is_read: 1 });
}

// PATCH /api/notifications/read-all
async function markAllRead(req, res) {
    const result = await query(
        "UPDATE alerts SET is_read = 1 WHERE user_id = ? AND alert_type = 'notification' AND is_read = 0",
        [req.user.id]
    );
    res.json({ marked: result.affectedRows });
}

module.exports = { list, markRead, markAllRead };
