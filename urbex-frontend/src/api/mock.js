// In-browser stand-in for the Spring Boot API. Same method names and shapes as http.js.
import { seed } from './seed';
import { SEVERITY, today } from '../constants';

const KEY = 'urbex-mock-v1';
let db;
try { db = JSON.parse(localStorage.getItem(KEY)); } catch { db = null; }
db = db || seed();
const save = () => { try { localStorage.setItem(KEY, JSON.stringify(db)); } catch { /* storage unavailable */ } };

const nextId = (list, key) => list.reduce((m, x) => Math.max(m, x[key]), 0) + 1;
const insert = (table, key, row) => { const r = { ...row, [key]: nextId(db[table], key) }; db[table].push(r); save(); return r; };
const fail = (msg) => { throw new Error(msg); };
const me = () => { try { return JSON.parse(localStorage.getItem('urbex-user')); } catch { return null; } };
const userName = (id) => db.users.find((u) => u.userId === id)?.username ?? '—';
const orgName = (id) => db.organizations.find((o) => o.organizationId === id)?.name ?? '—';
const source = (id) => db.sources.find((s) => s.sourceId === id);

function km(a, b, c, d) {
  const r = (x) => (x * Math.PI) / 180;
  const h = Math.sin(r(c - a) / 2) ** 2 + Math.cos(r(a)) * Math.cos(r(c)) * Math.sin(r(d - b) / 2) ** 2;
  return 12742 * Math.asin(Math.sqrt(h));
}

function summary(p) {
  const open = db.hazards.filter((h) => h.placeId === p.placeId && ['open','under_review','confirmed'].includes(h.reportStatus));
  const legal = db.legal.filter((l) => l.placeId === p.placeId && (!l.validUntil || l.validUntil >= today()) && l.validFrom <= today())
    .sort((a, b) => b.validFrom.localeCompare(a.validFrom))[0];
  return {
    ...p,
    openHazards: open.length,
    maxSeverity: open.map((h) => h.severity).sort((a, b) => SEVERITY.indexOf(b) - SEVERITY.indexOf(a))[0] ?? null,
    legalCategory: legal?.legalCategory ?? null,
    projectStatuses: db.projects.filter((x) => x.placeId === p.placeId).map((x) => x.projectStatus),
  };
}

const newSource = (d) => insert('sources', 'sourceId', { sourceType: d.sourceType, title: d.sourceTitle, publisher: d.publisher, sourceUrl: d.sourceUrl }).sourceId;

export const mock = {
  async login({ username }) {
    // Demo only: passwords are checked by the real backend (BCrypt), never here.
    return db.users.find((u) => u.username === username) ?? fail('Unknown user. Try: explorer, researcher, moderator, orgrep, admin.');
  },
  async logout() {},
  async register({ username, email }) {
    if (db.users.some((u) => u.username === username || u.email === email)) fail('Username or e-mail already exists.');
    return insert('users', 'userId', { username, email, roles: ['Explorer'], organizationId: null });
  },
  async searchPlaces(f = {}) {
    const has = (v, q) => !q || v.toLowerCase().includes(q.toLowerCase());
    return db.places.filter((p) => p.isActive).map(summary).filter((p) =>
      has(p.name, f.name) && has(p.city, f.city) &&
      (!f.tag || p.tags.includes(f.tag)) &&
      (!f.builtFrom || p.constructionYear >= +f.builtFrom) && (!f.builtTo || p.constructionYear <= +f.builtTo) &&
      (!f.abandonedFrom || p.abandonmentYear >= +f.abandonedFrom) && (!f.abandonedTo || p.abandonmentYear <= +f.abandonedTo) &&
      (!f.severity || db.hazards.some((h) => h.placeId === p.placeId && h.severity === f.severity && ['open','under_review','confirmed'].includes(h.reportStatus))) &&
      (!f.legalCategory || p.legalCategory === f.legalCategory) &&
      (!f.projectStatus || p.projectStatuses.includes(f.projectStatus)) &&
      (!f.radiusKm || f.lat == null || km(f.lat, f.lng, p.latitude, p.longitude) <= +f.radiusKm));
  },
  async tags() { return [...new Set(db.places.flatMap((p) => p.tags))].sort(); },
  async users() { return db.users; },
  async organizations() { return db.organizations; },
  async getPlace(id) {
    const p = db.places.find((x) => x.placeId === +id && x.isActive) ?? fail('Place not found.');
    const of = (t) => db[t].filter((x) => x.placeId === p.placeId);
    return {
      ...summary(p),
      history: of('history').map((h) => ({ ...h, source: source(h.sourceId)?.title })),
      legal: of('legal').map((l) => ({ ...l, source: source(l.sourceId)?.title })),
      hazards: of('hazards').map((h) => ({ ...h, reporter: userName(h.reportedBy) })),
      assessments: of('assessments').sort((a, b) => b.assessmentDate.localeCompare(a.assessmentDate)).map((a) => ({ ...a, assessor: userName(a.assessedBy) })),
      media: of('media').map((m) => ({ ...m, uploader: userName(m.uploadedBy) })),
      explorations: of('explorations').map((e) => ({ ...e, leader: userName(e.leaderId), participants: e.participantIds.map(userName).join(', ') })),
      projects: of('projects').map((x) => ({ ...x, organization: orgName(x.organizationId) })),
    };
  },
  async createPlace(d) {
    if (d.constructionYear && d.abandonmentYear && +d.abandonmentYear < +d.constructionYear) fail('Abandonment year cannot precede construction year.');
    return insert('places', 'placeId', {
      ...d, latitude: +d.latitude, longitude: +d.longitude,
      constructionYear: d.constructionYear ? +d.constructionYear : null,
      abandonmentYear: d.abandonmentYear ? +d.abandonmentYear : null,
      tags: (d.tags || '').split(',').map((t) => t.trim().toLowerCase()).filter(Boolean), isActive: true,
    });
  },
  async deactivatePlace(id) { db.places.find((p) => p.placeId === +id).isActive = false; save(); },
  async addHazard(placeId, d) { return insert('hazards', 'hazardId', { ...d, placeId: +placeId, reportedBy: me().userId, reviewedBy: null, reviewedAt: null, reportDate: today(), reportStatus: 'open' }); },
  async addHistory(placeId, d) { return insert('history', 'recordId', { placeId: +placeId, sourceId: newSource(d), eventTitle: d.eventTitle, eventDate: d.eventDate || null, details: d.details }); },
  async addLegal(placeId, d) {
    if (d.validUntil && d.validUntil < d.validFrom) fail('"Valid until" cannot precede "Valid from".');
    return insert('legal', 'legalStatusId', { placeId: +placeId, sourceId: newSource(d), legalCategory: d.legalCategory, authority: d.authority, validFrom: d.validFrom, validUntil: d.validUntil || null });
  },
  async addAssessment(placeId, d) { return insert('assessments', 'assessmentId', { ...d, placeId: +placeId, assessedBy: me().userId }); },
  async addMedia(placeId, d) {
    if (!d.file && !d.fileUrl) fail('Provide a file URL or choose a file.');
    const { file, ...rest } = d;
    return insert('media', 'mediaId', { ...rest, fileUrl: file ? `uploaded:${file.name}` : d.fileUrl, placeId: +placeId, uploadedBy: me().userId });
  },
  async addExploration(placeId, d) {
    const names = (d.participants || '').split(',').map((n) => n.trim()).filter(Boolean);
    const ids = names.map((n) => (/^\d+$/.test(n) ? db.users.find((u) => u.userId === +n) : db.users.find((u) => u.username === n))?.userId ?? fail(`Unknown user: ${n}`));
    return insert('explorations', 'explorationId', { placeId: +placeId, leaderId: me().userId, participantIds: [...new Set([me().userId, ...ids])], explorationDate: d.explorationDate, purpose: d.purpose, notes: d.notes });
  },
  async hazardQueue(status) {
    return db.hazards.filter((h) => !status || h.reportStatus === status)
      .map((h) => ({ ...h, place: db.places.find((p) => p.placeId === h.placeId)?.name, reporter: userName(h.reportedBy), reviewer: h.reviewedBy ? userName(h.reviewedBy) : null }))
      .sort((a, b) => SEVERITY.indexOf(b.severity) - SEVERITY.indexOf(a.severity));
  },
  async reviewHazard(id, reportStatus) {
    Object.assign(db.hazards.find((h) => h.hazardId === id), { reportStatus, reviewedBy: me().userId, reviewedAt: new Date().toISOString() });
    save();
  },
  async projects() {
    return db.projects.map((x) => ({
      ...x, organization: orgName(x.organizationId), place: db.places.find((p) => p.placeId === x.placeId)?.name,
      activities: db.activities.filter((a) => a.projectId === x.projectId),
    }));
  },
  async createProject(d) {
    checkProject(d);
    return insert('projects', 'projectId', { ...d, placeId: +d.placeId, organizationId: me().organizationId, endDate: d.endDate || null });
  },
  async updateProject(id, d) {
    const p = db.projects.find((x) => x.projectId === id);
    checkProject({ ...p, ...d });
    Object.assign(p, d); save();
  },
  async addActivity(projectId, d) { return insert('activities', 'activityId', { ...d, projectId }); },
  async stats() {
    const places = db.places.filter((p) => p.isActive).map(summary);
    const count = (list, key) => list.reduce((m, x) => ({ ...m, [x[key] ?? 'none']: (m[x[key] ?? 'none'] || 0) + 1 }), {});
    const ids = new Set(places.map((p) => p.placeId));
    const hazards = db.hazards.filter((h) => ids.has(h.placeId));
    return {
      totals: { places: places.length, explorations: db.explorations.length, media: db.media.length, openHazards: places.reduce((n, p) => n + p.openHazards, 0), activeProjects: db.projects.filter((p) => p.projectStatus === 'active').length },
      byCity: count(places, 'city'), byLegal: count(places, 'legalCategory'),
      bySeverity: count(places, 'maxSeverity'), byProjectStatus: count(db.projects, 'projectStatus'),
      summary: places.map((p) => ({ ...p, explorations: db.explorations.filter((e) => e.placeId === p.placeId).length, media: db.media.filter((m) => m.placeId === p.placeId).length })),
    };
  },
  async setOrganization(userId, orgId) { db.users.find((u) => u.userId === userId).organizationId = orgId ? +orgId : null; save(); },
  async createOrganization(d) { return insert('organizations', 'organizationId', { name: d.organizationName }); },
  async setRoles(userId, roles) { db.users.find((u) => u.userId === userId).roles = roles; save(); },
  async queryLog() { return db.queryLog; },
};

function checkProject(d) {
  if (d.projectStatus === 'completed' && !d.endDate) fail('A completed project needs an end date.');
  if (d.endDate && d.endDate < d.startDate) fail('End date cannot precede start date.');
}
