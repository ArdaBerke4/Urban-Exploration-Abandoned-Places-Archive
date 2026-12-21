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
    activeProjects: db.projects.filter((x) => x.placeId === p.placeId && x.projectStatus === 'active').length,
    explorations: db.explorations.filter((e) => e.placeId === p.placeId).length,
    media: db.media.filter((m) => m.placeId === p.placeId).length,
  };
}

const resolveSourceId = (d) => {
  if (d.sourceId) return +d.sourceId;
  if (!d.sourceType || !d.sourceTitle) fail('Select an existing source or provide source type and title.');
  return insert('sources', 'sourceId', { sourceType: d.sourceType, title: d.sourceTitle, publisher: d.publisher, sourceUrl: d.sourceUrl }).sourceId;
};

export const mock = {
  async login({ username }) {
    // Demo only: passwords are checked by the real backend (BCrypt), never here.
    return db.users.find((u) => u.username === username) ?? fail('Unknown user. Try: explorer, researcher, moderator, orgrep, admin.');
  },
  async me() {
    const cur = me();
    return cur ? (db.users.find((u) => u.userId === cur.userId) ?? cur) : fail('Not authenticated.');
  },
  async logout() {},
  async register({ username, email }) {
    if (db.users.some((u) => u.username === username || u.email === email)) fail('Username or e-mail already exists.');
    return insert('users', 'userId', { username, email, roles: ['Explorer'], organizationId: null });
  },
  async searchPlaces(f = {}) {
    const has = (v, q) => !q || (v || '').toLowerCase().includes(q.toLowerCase());
    const openFlag = f.hasOpenHazards === '' || f.hasOpenHazards == null ? null : f.hasOpenHazards === true || f.hasOpenHazards === 'true';
    return db.places.filter((p) => p.isActive).map((p) => {
      const s = summary(p);
      const distanceKm = f.lat != null && +f.radiusKm > 0 ? km(f.lat, f.lng, p.latitude, p.longitude) : null;
      return { ...s, distanceKm };
    }).filter((p) =>
      has(p.name, f.name) && has(p.country, f.country) && has(p.city, f.city) &&
      (!f.tag || p.tags.includes(f.tag)) &&
      (!f.builtFrom || p.constructionYear >= +f.builtFrom) && (!f.builtTo || p.constructionYear <= +f.builtTo) &&
      (!f.abandonedFrom || p.abandonmentYear >= +f.abandonedFrom) && (!f.abandonedTo || p.abandonmentYear <= +f.abandonedTo) &&
      (!f.severity || db.hazards.some((h) => h.placeId === p.placeId && h.severity === f.severity && ['open','under_review','confirmed'].includes(h.reportStatus))) &&
      (openFlag == null || (openFlag ? p.openHazards > 0 : p.openHazards === 0)) &&
      (!f.legalCategory || p.legalCategory === f.legalCategory) &&
      (!f.projectStatus || p.projectStatuses.includes(f.projectStatus)) &&
      (!f.radiusKm || f.lat == null || p.distanceKm <= +f.radiusKm));
  },
  async searchPlacesPage(f = {}, page = 0, size = 24) {
    const all = await this.searchPlaces(f);
    const totalElements = all.length;
    const totalPages = Math.max(1, Math.ceil(totalElements / size));
    const safePage = Math.min(page, totalPages - 1);
    return { items: all.slice(safePage * size, (safePage + 1) * size), page: safePage, size, totalElements, totalPages };
  },
  async tags() { return [...new Set(db.places.flatMap((p) => p.tags))].sort(); },
  async placeCovers(placeIds = []) {
    return Object.fromEntries(placeIds.map((id) => {
      const m = db.media.find((x) => x.placeId === +id && x.mediaType === 'photo' && (/^https?:/i.test(x.fileUrl) || x.fileUrl?.startsWith('/api/')));
      return [id, m?.fileUrl || null];
    }));
  },
  async sources() { return db.sources; },
  async users() { return db.users; },
  async organizations() { return db.organizations.map((o) => ({ organizationType: 'ngo', contactEmail: '', ...o, organizationName: o.organizationName || o.name, name: o.name || o.organizationName })); },
  async getPlace(id) {
    const p = db.places.find((x) => x.placeId === +id && x.isActive) ?? fail('Place not found.');
    const of = (t) => db[t].filter((x) => x.placeId === p.placeId);
    return {
      ...summary(p),
      tagObjects: (p.tags || []).map((tagName, idx) => ({ tagId: idx + 1, tagName })),
      history: of('history').map((h) => ({ ...h, source: source(h.sourceId)?.title })),
      legal: of('legal').map((l) => ({ ...l, source: source(l.sourceId)?.title })),
      hazards: of('hazards').map((h) => ({ ...h, reporter: userName(h.reportedBy) })),
      assessments: of('assessments').sort((a, b) => b.assessmentDate.localeCompare(a.assessmentDate)).map((a) => ({ ...a, assessor: userName(a.assessedBy) })),
      media: of('media').map((m) => ({ ...m, uploader: userName(m.uploadedBy) })),
      explorations: of('explorations').map((e) => ({ ...e, leader: userName(e.leaderId), participants: e.participantIds.map(userName).join(', ') })),
      projects: of('projects').map((x) => ({
        ...x, organization: orgName(x.organizationId),
        activities: db.activities.filter((a) => a.projectId === x.projectId),
      })),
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
  async updatePlace(id, d) {
    if (d.constructionYear && d.abandonmentYear && +d.abandonmentYear < +d.constructionYear) fail('Abandonment year cannot precede construction year.');
    const p = db.places.find((x) => x.placeId === +id) ?? fail('Place not found.');
    Object.assign(p, {
      name: d.name, description: d.description || null,
      country: d.country, city: d.city, district: d.district,
      latitude: +d.latitude, longitude: +d.longitude,
      constructionYear: d.constructionYear ? +d.constructionYear : null,
      abandonmentYear: d.abandonmentYear ? +d.abandonmentYear : null,
    });
    save();
    return p;
  },
  async attachTags(id, tags) {
    const p = db.places.find((x) => x.placeId === +id) ?? fail('Place not found.');
    const added = (tags || '').split(',').map((t) => t.trim().toLowerCase()).filter(Boolean);
    p.tags = [...new Set([...(p.tags || []), ...added])];
    save();
  },
  async detachTag(id, tagId) {
    const p = db.places.find((x) => x.placeId === +id) ?? fail('Place not found.');
    p.tags = (p.tags || []).filter((_, idx) => idx + 1 !== +tagId);
    save();
  },
  async deactivatePlace(id) { db.places.find((p) => p.placeId === +id).isActive = false; save(); },
  async addHazard(placeId, d) { return insert('hazards', 'hazardId', { ...d, placeId: +placeId, reportedBy: me().userId, reviewedBy: null, reviewedAt: null, reportDate: today(), reportStatus: 'open' }); },
  async addHistory(placeId, d) { return insert('history', 'recordId', { placeId: +placeId, sourceId: resolveSourceId(d), eventTitle: d.eventTitle, eventDate: d.eventDate || null, details: d.details }); },
  async addLegal(placeId, d) {
    if (d.validUntil && d.validUntil < d.validFrom) fail('"Valid until" cannot precede "Valid from".');
    return insert('legal', 'legalStatusId', { placeId: +placeId, sourceId: resolveSourceId(d), legalCategory: d.legalCategory, authority: d.authority, validFrom: d.validFrom, validUntil: d.validUntil || null });
  },
  async addAssessment(placeId, d) { return insert('assessments', 'assessmentId', { ...d, placeId: +placeId, assessedBy: me().userId }); },
  async addMedia(placeId, d) {
    if (!d.file && !d.fileUrl) fail('Provide a file URL or choose a file.');
    if (!d.file && !d.mediaType) fail('Select a media type (photo or video) when using a URL.');
    const { file, ...rest } = d;
    const mediaType = file ? (file.type?.startsWith('video/') ? 'video' : 'photo') : d.mediaType;
    return insert('media', 'mediaId', { ...rest, mediaType, fileUrl: file ? `uploaded:${file.name}` : d.fileUrl, placeId: +placeId, uploadedBy: me().userId });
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
    const orgId = d.organizationId ? +d.organizationId : me().organizationId;
    if (!orgId) fail('Select an organization.');
    return insert('projects', 'projectId', { ...d, placeId: +d.placeId, organizationId: orgId, endDate: d.endDate || null });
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
    return {
      totals: { places: places.length, explorations: db.explorations.length, media: db.media.length, openHazards: places.reduce((n, p) => n + p.openHazards, 0), activeProjects: db.projects.filter((p) => p.projectStatus === 'active').length },
      byCountry: count(places, 'country'),
      byCity: count(places, 'city'), byLegal: count(places, 'legalCategory'),
      bySeverity: count(places, 'maxSeverity'), byProjectStatus: count(db.projects, 'projectStatus'),
      mostExplored: [...places].sort((a, b) => b.explorations - a.explorations).slice(0, 5)
        .map((p) => ({ placeId: p.placeId, name: p.name, city: p.city, explorationCount: p.explorations, mediaCount: p.media })),
      openHazardPlaces: places.filter((p) => p.openHazards > 0)
        .map((p) => ({ placeId: p.placeId, placeName: p.name, activeHazardCount: p.openHazards, maxSeverity: p.maxSeverity })),
      activeRestorationPlaces: places.filter((p) => p.activeProjects > 0)
        .map((p) => ({ placeId: p.placeId, name: p.name, city: p.city, activeProjectCount: p.activeProjects })),
      summary: places,
    };
  },
  async setOrganization(userId, orgId) { db.users.find((u) => u.userId === userId).organizationId = orgId ? +orgId : null; save(); },
  async createOrganization(d) { return insert('organizations', 'organizationId', { name: d.organizationName, organizationName: d.organizationName, organizationType: d.organizationType, contactEmail: d.contactEmail || null }); },
  async updateOrganization(orgId, d) {
    const o = db.organizations.find((x) => x.organizationId === +orgId) ?? fail('Organization not found.');
    Object.assign(o, { name: d.organizationName, organizationName: d.organizationName, organizationType: d.organizationType, contactEmail: d.contactEmail || null });
    save();
    return o;
  },
  async importOverpass(d) { return { provider: 'overpass', dryRun: Boolean(d.dryRun), fetchedCount: 0, importedCount: 0, skippedDuplicateCount: 0, skippedInvalidCount: 0, items: [] }; },
  async importWikidata(d) { return { provider: 'wikidata', dryRun: Boolean(d.dryRun), fetchedCount: 0, importedCount: 0, skippedDuplicateCount: 0, skippedInvalidCount: 0, items: [] }; },
  async setRoles(userId, roles) { db.users.find((u) => u.userId === userId).roles = roles; save(); },
  async queryLog() { return db.queryLog; },
};

function checkProject(d) {
  if (d.projectStatus === 'completed' && !d.endDate) fail('A completed project needs an end date.');
  if (d.endDate && d.endDate < d.startDate) fail('End date cannot precede start date.');
}
