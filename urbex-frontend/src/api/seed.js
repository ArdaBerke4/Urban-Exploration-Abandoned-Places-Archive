// SAMPLE DATA ONLY: fictional places used while the backend is not available.
const place = (placeId, name, city, district, latitude, longitude, constructionYear, abandonmentYear, tags, description) =>
  ({ placeId, name, country: 'Turkey', city, district, latitude, longitude, constructionYear, abandonmentYear, tags, description, isActive: true });

export const seed = () => ({
  users: [
    { userId: 1, username: 'explorer', email: 'explorer@demo.local', roles: ['Explorer'], organizationId: null },
    { userId: 2, username: 'researcher', email: 'researcher@demo.local', roles: ['Explorer','Researcher'], organizationId: null },
    { userId: 3, username: 'moderator', email: 'moderator@demo.local', roles: ['Explorer','Moderator'], organizationId: null },
    { userId: 4, username: 'orgrep', email: 'orgrep@demo.local', roles: ['Explorer','Organization Representative'], organizationId: 1 },
    { userId: 5, username: 'admin', email: 'admin@demo.local', roles: ['Explorer','Administrator'], organizationId: null },
  ],
  organizations: [
    { organizationId: 1, name: 'Sample Heritage Foundation' },
    { organizationId: 2, name: 'Sample Municipality Office' },
  ],
  places: [
    place(1, 'Old Tobacco Warehouse (sample)', 'Izmir', 'Konak', 38.4310, 27.1420, 1912, 1994, ['factory','warehouse'], 'Brick warehouse with timber roof trusses.'),
    place(2, 'Hillside Sanatorium (sample)', 'Izmir', 'Buca', 38.3705, 27.1900, 1938, 1987, ['hospital'], 'Three-storey sanatorium surrounded by pines.'),
    place(3, 'Branch Line Station (sample)', 'Manisa', 'Turgutlu', 38.4950, 27.7000, 1890, 2002, ['railway_station'], 'Stone station building and water tower.'),
    place(4, 'Stone Village School (sample)', 'Aydin', 'Soke', 37.7500, 27.4100, 1955, 2009, ['school'], 'Single-storey school with a collapsed annex.'),
    place(5, 'Riverside Textile Mill (sample)', 'Bursa', 'Osmangazi', 40.1950, 29.0600, 1926, 2001, ['factory'], 'Large mill complex beside a stream.'),
  ],
  sources: [
    { sourceId: 1, sourceType: 'archive', title: 'Sample municipal archive file', publisher: 'Sample Archive', sourceUrl: '' },
  ],
  history: [
    { recordId: 1, placeId: 1, sourceId: 1, eventTitle: 'Production ended', eventDate: '1994-06-01', details: 'Sample record.' },
  ],
  legal: [
    { legalStatusId: 1, placeId: 1, sourceId: 1, legalCategory: 'protected_heritage', authority: 'Sample Heritage Board', validFrom: '2005-03-10', validUntil: null },
    { legalStatusId: 2, placeId: 2, sourceId: 1, legalCategory: 'public_property', authority: 'Sample Municipality', validFrom: '1990-01-01', validUntil: null },
    { legalStatusId: 3, placeId: 5, sourceId: 1, legalCategory: 'private_property', authority: 'Sample Registry', validFrom: '2003-05-05', validUntil: null },
  ],
  hazards: [
    { hazardId: 1, placeId: 1, reportedBy: 1, reviewedBy: 3, reportDate: '2026-09-02', hazardType: 'structural', severity: 'high', description: 'Roof beams sagging in the east wing.', reportStatus: 'confirmed', reviewedAt: '2026-09-03T10:00:00' },
    { hazardId: 2, placeId: 2, reportedBy: 1, reviewedBy: null, reportDate: '2026-11-20', hazardType: 'fall', severity: 'critical', description: 'Open lift shaft on the second floor.', reportStatus: 'open', reviewedAt: null },
    { hazardId: 3, placeId: 5, reportedBy: 2, reviewedBy: null, reportDate: '2026-12-01', hazardType: 'asbestos', severity: 'medium', description: 'Damaged pipe insulation.', reportStatus: 'open', reviewedAt: null },
  ],
  assessments: [
    { assessmentId: 1, placeId: 1, assessedBy: 2, assessmentDate: '2025-10-01', structuralCondition: 'fair', damageLevel: 'medium', notes: '' },
    { assessmentId: 2, placeId: 1, assessedBy: 2, assessmentDate: '2026-09-02', structuralCondition: 'poor', damageLevel: 'high', notes: 'Roof deterioration.' },
  ],
  media: [],
  explorations: [
    { explorationId: 1, placeId: 1, leaderId: 1, participantIds: [1, 2], explorationDate: '2026-09-02', purpose: 'documentation', notes: 'Facade survey.' },
  ],
  projects: [
    { projectId: 1, placeId: 1, organizationId: 1, projectName: 'Warehouse roof stabilisation', startDate: '2026-10-01', endDate: null, projectStatus: 'active' },
  ],
  activities: [
    { activityId: 1, projectId: 1, activityDate: '2026-10-15', activityType: 'survey', description: 'Initial roof survey.' },
  ],
  queryLog: [],
});
