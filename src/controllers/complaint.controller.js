// Complaints: stored in `alerts` with alert_type = 'complaint'.
const { query, pool } = require('../config/db');
const AppError = require('../utils/app-error');
const check = require('../utils/validate');

// POST /api/complaints
async function create(req, res) {
    const body = req.body || {};
    const subject = check.text(body.subject, 'Subject', { min: 3, max: 150 });
    const description = check.text(body.description, 'Description', { min: 5, max: 2000 });
    let messId = check.optionalInteger(body.mess_id, 'Mess');
    const againstUserId = check.optionalInteger(body.against_user_id, 'User');

    if (req.user.role === 'manager' && messId === null) {
        const own = await query('SELECT mess_id FROM messes WHERE manager_id = ?', [req.user.id]);
        if (own.length > 0) messId = own[0].mess_id;
    }
    if (messId === null && againstUserId === null) {
        throw new AppError(400, 'Choose a mess or a user to complain about');
    }
    if (againstUserId === req.user.id) {
        throw new AppError(400, 'You cannot complain about yourself');
    }

    const [result] = await pool.query(
        `INSERT INTO alerts (alert_type, user_id, against_user_id, mess_id, subject, body, status)
         VALUES ('complaint', ?, ?, ?, ?, ?, 'open')`,
        [req.user.id, againstUserId, messId, subject, description]
    );

    // notify active admins
    await pool.query(
        `INSERT INTO alerts (alert_type, user_id, body)
         SELECT 'notification', user_id, CONCAT('New complaint: ', ?)
           FROM users WHERE role = 'admin' AND is_active = 1`,
        [subject]
    );

    const rows = await query(
        `SELECT alert_id AS complaint_id, user_id AS complainant_id, against_user_id, mess_id,
                subject, body AS description, status, admin_note, created_at, resolved_at
           FROM alerts WHERE alert_id = ?`,
        [result.insertId]
    );
    res.status(201).json(rows[0]);
}

// GET /api/complaints/my
async function mine(req, res) {
    res.json(await query(
        `SELECT c.alert_id AS complaint_id, c.subject, c.body AS description, c.status, c.admin_note,
                c.created_at, c.resolved_at, c.mess_id, me.mess_name, c.against_user_id, u.full_name AS against_name
           FROM alerts AS c
           LEFT JOIN messes AS me ON me.mess_id = c.mess_id
           LEFT JOIN users AS u ON u.user_id = c.against_user_id
          WHERE c.alert_type = 'complaint' AND c.user_id = ?
          ORDER BY c.created_at DESC, c.alert_id DESC`,
        [req.user.id]
    ));
}

module.exports = { create, mine };
