// The admin handles the complaints (stored in `alerts` with alert_type = 'complaint').
const { query } = require('../config/db');
const AppError = require('../utils/app-error');
const check = require('../utils/validate');

const STATUSES = ['open', 'in_review', 'resolved', 'dismissed'];

// GET /api/admin/complaints?status=open&page=1
async function list(req, res) {
    const q = req.query;
    const page = check.integer(q.page, 'Page', { fallback: 1, max: 100000 });
    const limit = check.integer(q.limit, 'Limit', { fallback: 20, max: 100 });

    const where = ["c.alert_type = 'complaint'"];
    const params = [];
    if (q.status !== undefined) {
        where.push('c.status = ?');
        params.push(check.oneOf(q.status, 'Status', STATUSES));
    }
    const condition = where.join(' AND ');

    const [totalRows, rows] = await Promise.all([
        query(`SELECT COUNT(*) AS total FROM alerts AS c WHERE ${condition}`, params),
        query(
            `SELECT c.alert_id AS complaint_id, c.subject, c.body AS description, c.status, c.admin_note,
                    c.created_at, c.resolved_at,
                    c.user_id AS complainant_id, cu.full_name AS complainant_name, cu.role AS complainant_role,
                    c.against_user_id, au.full_name AS against_name,
                    c.mess_id, me.mess_name
               FROM alerts AS c
               JOIN users AS cu ON cu.user_id = c.user_id
               LEFT JOIN users AS au ON au.user_id = c.against_user_id
               LEFT JOIN messes AS me ON me.mess_id = c.mess_id
              WHERE ${condition}
              ORDER BY (c.status IN ('open', 'in_review')) DESC, c.created_at DESC, c.alert_id DESC
              LIMIT ? OFFSET ?`,
            [...params, limit, (page - 1) * limit]
        ),
    ]);

    const total = totalRows[0].total;
    res.json({ data: rows, page, limit, total, total_pages: Math.ceil(total / limit) });
}

// PATCH /api/admin/complaints/:id
async function update(req, res) {
    const complaintId = check.integer(req.params.id, 'Complaint id');
    const body = req.body || {};
    if (body.status === undefined && body.admin_note === undefined) {
        throw new AppError(400, 'Send a status or a note');
    }

    const rows = await query(
        "SELECT user_id, subject, status, admin_note FROM alerts WHERE alert_id = ? AND alert_type = 'complaint'",
        [complaintId]
    );
    if (rows.length === 0) throw new AppError(404, 'Complaint not found');

    const status = body.status === undefined ? rows[0].status : check.oneOf(body.status, 'Status', STATUSES);
    const note = body.admin_note === undefined ? rows[0].admin_note : check.optionalText(body.admin_note, 'Note', { max: 255 });

    await query(
        `UPDATE alerts
            SET status = ?, admin_note = ?,
                resolved_at = IF(? IN ('resolved', 'dismissed'), COALESCE(resolved_at, NOW()), NULL)
          WHERE alert_id = ?`,
        [status, note, status, complaintId]
    );

    if (status !== rows[0].status) {
        await query(
            "INSERT INTO alerts (alert_type, user_id, body) VALUES ('notification', ?, ?)",
            [rows[0].user_id, `Your complaint "${rows[0].subject}" is now ${status.replace('_', ' ')}.`]
        );
    }

    const updated = await query(
        'SELECT alert_id AS complaint_id, status, admin_note, resolved_at FROM alerts WHERE alert_id = ?',
        [complaintId]
    );
    res.json(updated[0]);
}

module.exports = { list, update };
