// Values mirror the CHECK constraints in database/schema.sql
export const ROLES = ['Explorer', 'Researcher', 'Moderator', 'Administrator', 'Organization Representative'];
export const SEVERITY = ['low', 'medium', 'high', 'critical'];
export const HAZARD_TYPES = ['structural','asbestos','chemical','flooding','fire','electrical','fall','security','animal','other'];
export const REPORT_STATUS = ['open','under_review','confirmed','resolved','rejected'];
export const LEGAL_CATEGORIES = ['private_property','public_property','protected_heritage','scheduled_for_demolition','under_restoration','restricted_military','unknown'];
export const PROJECT_STATUS = ['planned','active','completed','cancelled'];
export const ACTIVITY_TYPES = ['cleaning','structural_repair','roof_repair','facade_restoration','documentation','survey','landscaping','other'];
export const PURPOSES = ['photography','documentation','research','recreation','survey','other'];
export const CONDITIONS = ['intact','good','fair','poor','ruined','demolished'];
export const SOURCE_TYPES = ['book','article','archive','website','official_document','newspaper','other'];
export const MEDIA_TYPES = ['photo','video'];
export const label = (s) => (s ? s.replace(/_/g, ' ').replace(/^./, (c) => c.toUpperCase()) : '—');
export const today = () => new Date().toISOString().slice(0, 10);
