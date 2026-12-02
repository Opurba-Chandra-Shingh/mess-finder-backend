// The chat rules in one place. Both REST and Socket.io use this.
// Conversations are represented by deterministic id = mess_id * 1000000 + student_id.
const { query } = require('../config/db');
const AppError = require('./app-error');
const check = require('./validate');

const CONV_MULTIPLIER = 1000000;

function encodeConversationId(messId, studentId) {
    return Number(messId) * CONV_MULTIPLIER + Number(studentId);
}

function decodeConversationId(conversationId) {
    const id = Number(conversationId);
    const messId = Math.floor(id / CONV_MULTIPLIER);
    const studentId = id % CONV_MULTIPLIER;
    if (messId <= 0 || studentId <= 0) return null;
    return { mess_id: messId, student_id: studentId };
}

async function getConversationFor(conversationId, userId) {
    const decoded = decodeConversationId(conversationId);
    if (!decoded) throw new AppError(404, 'Conversation not found');

    const rows = await query(
        `SELECT me.mess_id, me.manager_id, me.mess_name,
                su.user_id AS student_id, su.full_name AS student_name, mu.full_name AS manager_name
           FROM messes AS me
           JOIN users AS su ON su.user_id = ?
           JOIN users AS mu ON mu.user_id = me.manager_id
          WHERE me.mess_id = ?`,
        [decoded.student_id, decoded.mess_id]
    );
    const chat = rows[0];
    if (!chat || (chat.student_id !== userId && chat.manager_id !== userId)) {
        throw new AppError(404, 'Conversation not found');
    }
    return {
        conversation_id: encodeConversationId(chat.mess_id, chat.student_id),
        ...chat,
        other_user_id: chat.student_id === userId ? chat.manager_id : chat.student_id,
    };
}

async function saveMessage(conversationId, senderId, body) {
    const decoded = decodeConversationId(conversationId);
    if (!decoded) throw new AppError(404, 'Conversation not found');
    const text = check.text(body, 'Message', { max: 1000 });

    const result = await query(
        'INSERT INTO messages (mess_id, student_id, sender_id, body) VALUES (?, ?, ?, ?)',
        [decoded.mess_id, decoded.student_id, senderId, text]
    );
    const rows = await query(
        `SELECT m.message_id, (m.mess_id * ${CONV_MULTIPLIER} + m.student_id) AS conversation_id,
                m.sender_id, u.full_name AS sender_name, m.body, m.is_read, m.sent_at
           FROM messages AS m
           JOIN users AS u ON u.user_id = m.sender_id
          WHERE m.message_id = ?`,
        [result.insertId]
    );
    return rows[0];
}

async function markRead(conversationId, userId) {
    const decoded = decodeConversationId(conversationId);
    if (!decoded) return 0;
    const result = await query(
        'UPDATE messages SET is_read = 1 WHERE mess_id = ? AND student_id = ? AND sender_id <> ? AND is_read = 0',
        [decoded.mess_id, decoded.student_id, userId]
    );
    return result.affectedRows;
}

module.exports = { encodeConversationId, decodeConversationId, getConversationFor, saveMessage, markRead };
