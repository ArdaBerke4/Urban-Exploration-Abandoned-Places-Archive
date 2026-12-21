// Adapter for the Spring Boot backend (backend/ in the team repo).
// Pages use flat, simple shapes; this file translates to/from the backend DTOs.
import axios from 'axios';

const client = axios.create({ baseURL: '/api' });
client.interceptors.request.use((cfg) => {
  const token = localStorage.getItem('urbex-token');
  if (token && !cfg.headers.Authorization) cfg.headers.Authorization = `Bearer ${token}`;
  return cfg;
});
client.interceptors.response.use((r) => r.data, (e) => {
  const status = e.response?.status;
  const d = e.response?.data;
  if (status === 401 && localStorage.getItem('urbex-token') && !e.config.url.startsWith('/auth/')) {
    // token expired or revoked
    localStorage.removeItem('urbex-token'); localStorage.removeItem('urbex-user');
    window.location.assign('/login');
  }
  const fields = d?.fieldErrors ? Object.values(d.fieldErrors).join(' ') : '';
  const msg = status === 429 ? 'Too many attempts. Wait a minute and try again.'
    : status === 403 ? 'You do not have permission for this action.'
    : fields || d?.message || e.message;
  return Promise.reject(new Error(msg));
});

const nul = (v) => (v === '' || v === undefined ? null : v);
const clean = (o) => Object.fromEntries(Object.entries(o).map(([k, v]) => [k, nul(v)]));
const num = (v) => (v === '' || v == null ? null : +v);
const bool = (v) => (v === '' || v == null ? null : v === true || v === 'true');
const SEV = [null, 'low', 'medium', 'high', 'critical'];
const sev = (rank) => SEV[rank] ?? null;
const csvList = (s) => (s || '').split(',').map((x) => x.trim()).filter(Boolean);

const auth = async (path, body) => {
  const r = await client.post(path, body);
  localStorage.setItem('urbex-token', r.accessToken);
  return { ...r.user, roles: [...(r.user.roles || [])] };
};

const summary = (p) => ({
  placeId: p.placeId, name: p.name, country: p.country, city: p.city, district: p.district,
  constructionYear: p.constructionYear, abandonmentYear: p.abandonmentYear,
  latitude: +p.latitude, longitude: +p.longitude, approximate: p.coordinatesApproximate,
  distanceKm: p.distanceKm != null ? +p.distanceKm : null,
  tags: p.tags || [], legalCategory: p.currentLegalCategory, openHazards: p.activeHazardCount,
  maxSeverity: sev(p.maxHazardSeverityRank), explorations: p.explorationCount, media: p.mediaCount,
  activeProjects: p.activeProjectCount,
});

// The nearby endpoint ignores the other filters, so they are applied here.
function matches(p, f) {
  const has = (v, q) => !q || (v || '').toLowerCase().includes(q.toLowerCase());
  const openFlag = bool(f.hasOpenHazards);
  return has(p.name, f.name) && has(p.country, f.country) && has(p.city, f.city) && (!f.tag || p.tags.includes(f.tag))
    && (!f.builtFrom || p.constructionYear >= +f.builtFrom) && (!f.builtTo || p.constructionYear <= +f.builtTo)
    && (!f.abandonedFrom || p.abandonmentYear >= +f.abandonedFrom) && (!f.abandonedTo || p.abandonmentYear <= +f.abandonedTo)
    && (!f.severity || p.maxSeverity === f.severity)
    && (openFlag == null || (openFlag ? p.openHazards > 0 : p.openHazards === 0))
    && (!f.legalCategory || p.legalCategory === f.legalCategory)
    && (f.projectStatus !== 'active' || p.activeProjects > 0);
}

const searchParams = (f = {}) => clean({
  name: f.name, country: f.country, city: f.city, tag: f.tag,
  minConstructionYear: f.builtFrom, maxConstructionYear: f.builtTo,
  minAbandonmentYear: f.abandonedFrom, maxAbandonmentYear: f.abandonedTo,
  hazardSeverity: f.severity, hasOpenHazards: bool(f.hasOpenHazards),
  legalCategory: f.legalCategory, projectStatus: f.projectStatus,
});

async function allPlaces(params = {}) {
  const first = await client.get('/places', { params: { ...params, page: 0, size: 100 } });
  const totalPages = Math.min(first.totalPages || 1, 50);
  if (totalPages <= 1) return first.items.map(summary);
  const pages = Array.from({ length: totalPages - 1 }, (_, i) => i + 1);
  const rest = await Promise.all(pages.map((page) => client.get('/places', { params: { ...params, page, size: 100 } })));
  return [first, ...rest].flatMap((r) => r.items.map(summary));
}

const hazard = (h) => ({ ...h, place: h.placeName, reporter: h.reportedByUsername, reviewer: h.reviewedByUsername });
const project = (x) => ({ ...x, place: x.placeName, organization: x.organizationName });
const sourcePayload = (d) => {
  if (d.sourceId) return { sourceId: +d.sourceId };
  if (!d.sourceType || !d.sourceTitle) throw new Error('Select an existing source or provide source type and title.');
  return { source: { sourceType: d.sourceType, title: d.sourceTitle, publisher: nul(d.publisher), sourceUrl: nul(d.sourceUrl) } };
};
const count = (list, key) => list.reduce((m, x) => ({ ...m, [x[key] ?? 'none']: (m[x[key] ?? 'none'] || 0) + 1 }), {});
const coverCache = new Map();
const pickPhoto = (items) => {
  const photos = (items || []).filter((m) => m.mediaType === 'photo' && (/^https?:/i.test(m.fileUrl) || m.fileUrl?.startsWith('/api/')));
  return (photos.find((m) => !/example\.org/i.test(m.fileUrl)) || photos[0])?.fileUrl || null;
};

export const http = {
  login: ({ username, password }) => auth('/auth/login', { usernameOrEmail: username, password }),
  register: ({ username, email, password }) => auth('/auth/register', { username, email, password }),
  async me() {
    const u = await client.get('/auth/me');
    return { ...u, roles: [...(u.roles || [])] };
  },
  logout() {
    const token = localStorage.getItem('urbex-token');
    if (!token) return Promise.resolve();
    return client.post('/auth/logout', null, { headers: { Authorization: `Bearer ${token}` } }).catch(() => {});
  },

  async searchPlaces(f = {}) {
    if (f.lat != null && +f.radiusKm > 0) {
      const list = await client.get('/places/nearby', { params: { lat: f.lat, lon: f.lng, radiusKm: f.radiusKm } });
      return list.map(summary).filter((p) => matches(p, f));
    }
    return allPlaces(searchParams(f));
  },
  async searchPlacesPage(f = {}, page = 0, size = 24) {
    if (f.lat != null && +f.radiusKm > 0) {
      const list = await client.get('/places/nearby', { params: { lat: f.lat, lon: f.lng, radiusKm: f.radiusKm } });
      const filtered = list.map(summary).filter((p) => matches(p, f));
      const totalElements = filtered.length;
      const totalPages = Math.max(1, Math.ceil(totalElements / size));
      const safePage = Math.min(page, totalPages - 1);
      return {
        items: filtered.slice(safePage * size, (safePage + 1) * size),
        page: safePage, size, totalElements, totalPages,
      };
    }
    const r = await client.get('/places', { params: { ...searchParams(f), page, size } });
    return { ...r, items: r.items.map(summary) };
  },
  async tags() { return (await client.get('/tags')).map((t) => t.tagName); },
  async placeCovers(placeIds = []) {
    const missing = placeIds.filter((id) => !coverCache.has(id));
    await Promise.all(missing.map(async (id) => {
      try {
        const items = await client.get(`/places/${id}/media`);
        coverCache.set(id, pickPhoto(items));
      } catch {
        coverCache.set(id, null);
      }
    }));
    return Object.fromEntries(placeIds.map((id) => [id, coverCache.get(id) ?? null]));
  },
  async sources() { return client.get('/sources'); },
  async organizations() { return (await client.get('/organizations')).map((o) => ({ ...o, name: o.organizationName })); },
  async users() { return (await client.get('/users')).map((u) => ({ ...u, roles: [...u.roles] })); },

  async getPlace(id) {
    const at = (path) => client.get(`/places/${id}/${path}`);
    const [p, history, legal, hazards, assessments, media, explorations, projects] = await Promise.all([
      client.get(`/places/${id}`), at('history'), at('legal-statuses'), at('hazards'), at('assessments'),
      at('media'), at('explorations'), at('restoration-projects'),
    ]);
    const projectsWithActivities = await Promise.all(projects.map(async (x) => ({
      ...project(x),
      activities: x.activities ?? await client.get(`/restoration-projects/${x.projectId}/activities`),
    })));
    const legalAll = [...(legal.currentStatus ? [legal.currentStatus] : []), ...(legal.history || [])];
    const legalRows = legalAll.filter((l, i) => legalAll.findIndex((x) => x.legalStatusId === l.legalStatusId) === i)
      .sort((a, b) => b.validFrom.localeCompare(a.validFrom));
    return {
      ...summary({ ...p, ...p.location }), description: p.description, isActive: p.isActive,
      tags: (p.tags || []).map((t) => t.tagName),
      tagObjects: p.tags || [],
      history: history.map((h) => ({ ...h, source: h.source?.title })),
      legal: legalRows.map((l) => ({ ...l, source: l.source?.title })),
      hazards: hazards.map(hazard),
      assessments: assessments.map((a) => ({ ...a, assessor: a.assessedByUsername })),
      media: media.map((m) => ({ ...m, uploader: m.uploadedByUsername })),
      explorations: explorations.map((e) => ({ ...e, leader: e.leaderUsername, participants: (e.participants || []).map((u) => u.username).join(', ') })),
      projects: projectsWithActivities,
    };
  },
  createPlace: (d) => client.post('/places', {
    name: d.name, description: nul(d.description), constructionYear: num(d.constructionYear), abandonmentYear: num(d.abandonmentYear),
    latitude: +d.latitude, longitude: +d.longitude,
    location: { country: d.country, city: d.city, district: d.district },
    tagNames: csvList(d.tags).map((t) => t.toLowerCase()),
  }),
  updatePlace: (id, d) => client.put(`/places/${id}`, {
    name: d.name, description: nul(d.description), constructionYear: num(d.constructionYear), abandonmentYear: num(d.abandonmentYear),
    latitude: +d.latitude, longitude: +d.longitude,
    location: { country: d.country, city: d.city, district: d.district },
  }),
  attachTags: (id, tags) => client.post(`/places/${id}/tags`, { tagNames: csvList(tags).map((t) => t.toLowerCase()) }),
  detachTag: (id, tagId) => client.delete(`/places/${id}/tags/${tagId}`),
  deactivatePlace: (id) => client.delete(`/places/${id}`),

  addHazard: (id, d) => client.post(`/places/${id}/hazards`, { hazardType: d.hazardType, severity: d.severity, description: d.description }),
  addHistory: (id, d) => client.post(`/places/${id}/history`, { eventTitle: d.eventTitle, eventDate: nul(d.eventDate), details: nul(d.details), ...sourcePayload(d) }),
  addLegal: (id, d) => client.post(`/places/${id}/legal-statuses`, {
    legalCategory: d.legalCategory, authority: d.authority, validFrom: d.validFrom, validUntil: nul(d.validUntil), ...sourcePayload(d),
  }),
  addAssessment: (id, d) => client.post(`/places/${id}/assessments`, {
    assessmentDate: nul(d.assessmentDate), structuralCondition: d.structuralCondition, damageLevel: d.damageLevel, notes: nul(d.notes),
  }),
  addMedia(id, d) {
    if (d.file) {
      const form = new FormData();
      form.append('file', d.file);
      if (d.captureDate) form.append('captureDate', d.captureDate);
      if (d.caption) form.append('caption', d.caption);
      return client.post(`/places/${id}/media/upload`, form);
    }
    if (!d.fileUrl) throw new Error('Provide a file URL or choose a file.');
    if (!d.mediaType) throw new Error('Select a media type (photo or video) when using a URL.');
    return client.post(`/places/${id}/media`, { mediaType: d.mediaType, fileUrl: d.fileUrl, captureDate: nul(d.captureDate), caption: nul(d.caption) });
  },
  addExploration(id, d) {
    const ids = csvList(d.participants).map((x) => {
      if (!/^\d+$/.test(x)) throw new Error('Enter participants as numeric user IDs, e.g. 3, 7.');
      return +x;
    });
    return client.post(`/places/${id}/explorations`, { explorationDate: d.explorationDate, purpose: d.purpose, notes: nul(d.notes), participantUserIds: ids });
  },

  async hazardQueue(status) {
    return (await client.get('/hazards/moderation-queue', { params: clean({ status }) })).map(hazard);
  },
  reviewHazard: (id, reportStatus) => client.patch(`/hazards/${id}/review`, { reportStatus }),

  // There is no "all projects" endpoint, so projects are collected place by place.
  async projects() {
    const places = await allPlaces();
    const lists = await Promise.all(places.map((p) => client.get(`/places/${p.placeId}/restoration-projects`)));
    return Promise.all(lists.flat().map(async (x) => ({
      ...project(x), activities: x.activities ?? await client.get(`/restoration-projects/${x.projectId}/activities`),
    })));
  },
  createProject: (d) => client.post(`/places/${d.placeId}/restoration-projects`, clean({
    organizationId: num(d.organizationId),
    projectName: d.projectName, startDate: d.startDate, endDate: nul(d.endDate), projectStatus: d.projectStatus,
  })),
  updateProject: (id, d) => client.patch(`/restoration-projects/${id}`, { projectStatus: d.projectStatus, endDate: nul(d.endDate) }),
  addActivity: (id, d) => client.post(`/restoration-projects/${id}/activities`, { activityDate: d.activityDate, activityType: d.activityType, description: nul(d.description) }),

  async stats() {
    const [s, places] = await Promise.all([client.get('/reports/summary'), allPlaces()]);
    return {
      totals: { places: s.totalActivePlaces, explorations: s.totalExplorations, media: s.totalMediaItems, openHazards: s.totalOpenHazards, activeProjects: s.totalActiveRestorationProjects },
      byCountry: count(places, 'country'),
      byCity: Object.fromEntries(s.placesPerCity.map((c) => [c.city, c.placeCount])),
      byLegal: count(places, 'legalCategory'), bySeverity: count(places, 'maxSeverity'),
      mostExplored: s.mostExploredPlaces || [],
      openHazardPlaces: (s.placesWithOpenHazards || []).map((x) => ({ ...x, maxSeverity: sev(x.maxSeverityRank) })),
      activeRestorationPlaces: s.placesWithActiveRestorations || [],
      summary: places,
    };
  },

  async setRoles(userId, roles) {
    const [users, all] = await Promise.all([client.get('/users'), client.get('/roles')]);
    const current = [...users.find((u) => u.userId === userId).roles];
    const id = (name) => all.find((r) => r.roleName === name).roleId;
    for (const r of roles.filter((x) => !current.includes(x))) await client.post(`/users/${userId}/roles`, { roleId: id(r) });
    for (const r of current.filter((x) => !roles.includes(x))) await client.delete(`/users/${userId}/roles/${id(r)}`);
  },
  setOrganization: (userId, organizationId) => client.put(`/users/${userId}/organization`, { organizationId: num(organizationId) }),
  createOrganization: (d) => client.post('/organizations', { organizationName: d.organizationName, organizationType: d.organizationType, contactEmail: nul(d.contactEmail) }),
  updateOrganization: (orgId, d) => client.put(`/organizations/${orgId}`, { organizationName: d.organizationName, organizationType: d.organizationType, contactEmail: nul(d.contactEmail) }),
  importOverpass: (d) => client.post('/admin/import/overpass', clean({
    countryCode: d.countryCode?.trim().toUpperCase(), countryName: d.countryName, city: d.city,
    limit: num(d.limit), dryRun: Boolean(d.dryRun),
  })),
  importWikidata: (d) => client.post('/admin/import/wikidata', clean({
    countryCode: d.countryCode?.trim().toUpperCase(), countryName: d.countryName,
    limit: num(d.limit), includeMedia: d.includeMedia !== false, dryRun: Boolean(d.dryRun),
  })),
  async queryLog() { return (await client.get('/admin/query-logs', { params: { size: 100 } })).items; },
};
