// Small lists the website needs for its forms and filters.
const { query } = require('../config/db');
const { FACILITIES } = require('../config/facilities');
const check = require('../utils/validate');

function readSearch(req, nameColumns, idColumn) {
    const q = req.query;
    const where = ['1 = 1'];
    const params = [];

    if (q.id !== undefined) {
        where.push(`${idColumn} = ?`);
        params.push(check.integer(q.id, 'Id'));
    }
    if (q.q !== undefined && String(q.q).trim() !== '') {
        const word = check.text(String(q.q), 'Search word', { max: 100 });
        const like = `%${word.replace(/[\\%_]/g, '\\$&')}%`;
        where.push('(' + nameColumns.map((column) => `${column} LIKE ?`).join(' OR ') + ')');
        nameColumns.forEach(() => params.push(like));
    }

    let limitSql = '';
    if (q.limit !== undefined) {
        limitSql = ' LIMIT ?';
        params.push(check.integer(q.limit, 'Limit', { max: 50 }));
    }
    return { where: where.join(' AND '), params, limitSql };
}

// GET /api/reference/areas
async function areas(req, res) {
    const { where, params, limitSql } = readSearch(req, ['name'], 'location_id');
    res.json(await query(
        `SELECT location_id AS area_id, name AS area_name, city
           FROM locations
          WHERE location_type = 'area' AND ${where}
          ORDER BY name${limitSql}`,
        params
    ));
}

// GET /api/reference/universities
async function universities(req, res) {
    const { where, params, limitSql } = readSearch(req, ['un.short_name', 'un.name'], 'un.location_id');
    res.json(await query(
        `SELECT un.location_id AS university_id, un.name, un.short_name,
                un.parent_area_id AS area_id, a.name AS area_name, un.latitude, un.longitude
           FROM locations AS un
           JOIN locations AS a ON a.location_id = un.parent_area_id
          WHERE un.location_type = 'university' AND ${where}
          ORDER BY un.short_name${limitSql}`,
        params
    ));
}

// GET /api/reference/facilities
async function facilities(req, res) {
    res.json(FACILITIES.slice().sort((a, b) => a.facility_name.localeCompare(b.facility_name)));
}

module.exports = { areas, universities, facilities };
