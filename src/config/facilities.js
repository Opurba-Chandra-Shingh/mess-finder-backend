// Fixed list of mess facilities (stored as facility_ids JSON on messes).
const FACILITIES = [
    { facility_id: 1, facility_name: 'WiFi' },
    { facility_id: 2, facility_name: 'Gas supply' },
    { facility_id: 3, facility_name: 'Generator backup' },
    { facility_id: 4, facility_name: 'Lift' },
    { facility_id: 5, facility_name: 'Filtered water' },
    { facility_id: 6, facility_name: 'CCTV' },
    { facility_id: 7, facility_name: 'Security guard' },
    { facility_id: 8, facility_name: 'Washing machine' },
    { facility_id: 9, facility_name: 'Rooftop access' },
    { facility_id: 10, facility_name: 'Study table' },
];

const FACILITY_MAP = new Map(FACILITIES.map((f) => [f.facility_id, f]));

module.exports = { FACILITIES, FACILITY_MAP };
