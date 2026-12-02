// Helpers to expand JSON columns (facilities, nearby_universities) on messes
// into the exact object shapes expected by the API and frontend.
const { query } = require('../config/db');
const { FACILITY_MAP } = require('../config/facilities');

function parseJsonArray(value) {
    if (Array.isArray(value)) return value;
    if (typeof value === 'string') {
        try { return JSON.parse(value); } catch { return []; }
    }
    return [];
}

function expandFacilities(facilityIds) {
    return parseJsonArray(facilityIds)
        .map((id) => FACILITY_MAP.get(Number(id)))
        .filter(Boolean)
        .sort((a, b) => a.facility_name.localeCompare(b.facility_name));
}

async function expandUniversities(nearbyUniversities) {
    const items = parseJsonArray(nearbyUniversities);
    if (items.length === 0) return [];
    const ids = items.map((u) => Number(u.university_id)).filter(Boolean);
    if (ids.length === 0) return [];

    const rows = await query(
        `SELECT location_id AS university_id, name, short_name
           FROM locations
          WHERE location_type = 'university' AND location_id IN (?)`,
        [ids]
    );
    const byId = new Map(rows.map((r) => [r.university_id, r]));
    return items
        .map((u) => {
            const info = byId.get(Number(u.university_id));
            if (!info) return null;
            return {
                university_id: info.university_id,
                short_name: info.short_name,
                name: info.name,
                distance_km: Number(u.distance_km),
            };
        })
        .filter(Boolean)
        .sort((a, b) => a.distance_km - b.distance_km);
}

module.exports = { parseJsonArray, expandFacilities, expandUniversities };
