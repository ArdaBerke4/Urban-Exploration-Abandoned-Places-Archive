import { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { api } from '../api';
import { useAuth } from '../auth';
import { ACTIVITY_TYPES, PROJECT_STATUS, label, today } from '../constants';
import { Badge, CountryFlag, RecordForm, Table, useLoad } from '../components/ui';

const PAGE_SIZE = 20;

export default function Restoration() {
  const { user, hasRole } = useAuth();
  const isAdmin = hasRole('Administrator');
  const { data, error, reload } = useLoad(() => api.projects(), []);
  const places = useLoad(() => api.searchPlaces({}), []);
  const orgs = useLoad(() => api.organizations(), []);

  const [showNew, setShowNew] = useState(false);
  const [statusFilter, setStatusFilter] = useState('');
  const [query, setQuery] = useState('');
  const [selectedCountry, setSelectedCountry] = useState(null);
  const [selectedCity, setSelectedCity] = useState('');
  const [page, setPage] = useState(0);

  const placeMap = useMemo(
    () => new Map((places.data || []).map((p) => [p.placeId, p])),
    [places.data]
  );

  const enriched = useMemo(() => {
    const base = isAdmin ? (data || []) : (data || []).filter((p) => p.organizationId === user.organizationId);
    const q = query.trim().toLowerCase();
    return base
      .map((p) => {
        const pl = placeMap.get(p.placeId);
        return { ...p, country: pl?.country || 'Unknown', city: pl?.city || 'Unknown' };
      })
      .filter((p) => (!statusFilter || p.projectStatus === statusFilter)
        && (!q || p.projectName.toLowerCase().includes(q) || (p.place || '').toLowerCase().includes(q) || p.city.toLowerCase().includes(q)));
  }, [data, isAdmin, user.organizationId, placeMap, statusFilter, query]);

  const byCountry = useMemo(() => {
    const map = new Map();
    for (const p of enriched) {
      if (!map.has(p.country)) map.set(p.country, []);
      map.get(p.country).push(p);
    }
    return [...map.entries()].sort((a, b) => b[1].length - a[1].length);
  }, [enriched]);

  const countryProjects = useMemo(
    () => (selectedCountry ? (byCountry.find(([c]) => c === selectedCountry)?.[1] || []) : []),
    [byCountry, selectedCountry]
  );

  const byCity = useMemo(() => {
    const map = new Map();
    for (const p of countryProjects) map.set(p.city, (map.get(p.city) || 0) + 1);
    return [...map.entries()].sort((a, b) => b[1] - a[1]);
  }, [countryProjects]);

  const filteredProjects = useMemo(
    () => (selectedCity ? countryProjects.filter((p) => p.city === selectedCity) : countryProjects),
    [countryProjects, selectedCity]
  );

  const totalPages = Math.max(1, Math.ceil(filteredProjects.length / PAGE_SIZE));
  const safePage = Math.min(page, totalPages - 1);
  const pageProjects = filteredProjects.slice(safePage * PAGE_SIZE, (safePage + 1) * PAGE_SIZE);

  const pickCountry = (country) => {
    setSelectedCountry((prev) => (prev === country ? null : country));
    setSelectedCity('');
    setPage(0);
  };

  const run = (fn) => async (d) => { await fn(d); await reload(); };

  return (
    <>
      <div className="row between">
        <div>
          <h1 style={{ margin: '0 0 4px' }}>Restoration projects</h1>
          <p className="muted" style={{ margin: 0 }}>
            {isAdmin ? 'Administrator view: showing all organizations\' projects.' : 'You can manage only your own organization\'s projects.'}
          </p>
        </div>
        <button type="button" className="add-btn" aria-expanded={showNew}
          onClick={() => setShowNew((v) => !v)}>
          {showNew ? '× Close' : '+ New project'}
        </button>
      </div>

      {!isAdmin && user.organizationId == null && (
        <p className="error">Your account is not linked to an organization yet. Ask an administrator, then log in again.</p>
      )}
      {error && <p className="error">{error}</p>}

      {showNew && (
        <div style={{ marginTop: 14 }}>
          <RecordForm title="New project" initial={{ projectStatus: 'planned' }}
            onSubmit={async (d) => { await api.createProject(d); await reload(); setShowNew(false); }}
            fields={[
              { name: 'projectName', label: 'Project name', required: true, maxLength: 150 },
              { name: 'placeId', label: 'Place', required: true, options: (places.data || []).map((p) => [p.placeId, `${p.name} (${p.city}, ${p.country})`]) },
              ...(isAdmin ? [{ name: 'organizationId', label: 'Organization', required: true, options: (orgs.data || []).map((o) => [o.organizationId, o.name]) }] : []),
              { name: 'startDate', label: 'Start date', type: 'date', required: true },
              { name: 'endDate', label: 'End date', type: 'date' },
              { name: 'projectStatus', label: 'Status', options: PROJECT_STATUS, required: true },
            ]} />
        </div>
      )}

      <div className="card filter-bar" style={{ marginTop: 14 }}>
        <label>
          Search project / place / city
          <input value={query} placeholder="Filter by name…" onChange={(e) => { setQuery(e.target.value); setPage(0); }} />
        </label>
        <label>
          Status
          <select value={statusFilter} onChange={(e) => { setStatusFilter(e.target.value); setPage(0); }}>
            <option value="">All statuses</option>
            {PROJECT_STATUS.map((s) => <option key={s} value={s}>{label(s)}</option>)}
          </select>
        </label>
        <span className="muted">{data ? `${enriched.length} project(s) matching` : 'Loading projects…'}</span>
      </div>

      <p className="muted">Select a country icon to browse its restoration projects (only one country is shown at a time).</p>
      <div className="country-grid">
        {byCountry.map(([country, list]) => {
          const active = selectedCountry === country;
          return (
            <button key={country} type="button" className={`country-btn${active ? ' on' : ''}`}
              aria-pressed={active} onClick={() => pickCountry(country)}>
              <CountryFlag country={country} />
              <span className="country-name">{country}</span>
              <span className="country-count">{list.length}</span>
            </button>
          );
        })}
      </div>

      {selectedCountry && (
        <>
          <div className="row between" style={{ marginBottom: 8 }}>
            <h2 className="country-heading">
              <CountryFlag country={selectedCountry} /> {selectedCountry} ({filteredProjects.length} projects)
            </h2>
            <button type="button" className="secondary" onClick={() => { setSelectedCountry(null); setSelectedCity(''); }}>Close</button>
          </div>

          {byCity.length > 1 && (
            <div className="city-grid">
              <button type="button" className={`city-btn${!selectedCity ? ' on' : ''}`}
                onClick={() => { setSelectedCity(''); setPage(0); }}>
                All cities <span className="country-count">{countryProjects.length}</span>
              </button>
              {byCity.map(([city, count]) => (
                <button key={city} type="button" className={`city-btn${selectedCity === city ? ' on' : ''}`}
                  onClick={() => { setSelectedCity((prev) => (prev === city ? '' : city)); setPage(0); }}>
                  {city} <span className="country-count">{count}</span>
                </button>
              ))}
            </div>
          )}

          {pageProjects.map((p) => (
            <section key={p.projectId} className="card">
              <h3>{p.projectName} <Badge value={p.projectStatus} /></h3>
              <p className="muted">
                <Link to={`/places/${p.placeId}`}>{p.place}</Link> · {p.city}, {p.country} · {p.organization} · {p.startDate} → {p.endDate || 'ongoing'}
              </p>
              <Table rows={p.activities || []} empty="No activities yet." cols={[
                ['Date', (a) => a.activityDate], ['Type', (a) => label(a.activityType)], ['Description', (a) => a.description],
              ]} />
              <details><summary>Update status</summary>
                <RecordForm initial={{ projectStatus: p.projectStatus, endDate: p.endDate || '' }}
                  onSubmit={run((d) => api.updateProject(p.projectId, { ...d, endDate: d.endDate || null }))}
                  fields={[{ name: 'projectStatus', label: 'Status', options: PROJECT_STATUS, required: true }, { name: 'endDate', label: 'End date', type: 'date' }]} />
              </details>
              <details><summary>Add activity</summary>
                <RecordForm initial={{ activityDate: today() }} onSubmit={run((d) => api.addActivity(p.projectId, d))} fields={[
                  { name: 'activityDate', label: 'Date', type: 'date', required: true },
                  { name: 'activityType', label: 'Type', options: ACTIVITY_TYPES, required: true },
                  { name: 'description', label: 'Description', type: 'textarea' }]} />
              </details>
            </section>
          ))}

          {totalPages > 1 && (
            <div className="pager">
              <button type="button" disabled={safePage <= 0} onClick={() => setPage((n) => Math.max(0, n - 1))}>Previous</button>
              <span className="muted">Page {safePage + 1} of {totalPages}</span>
              <button type="button" disabled={safePage + 1 >= totalPages} onClick={() => setPage((n) => Math.min(totalPages - 1, n + 1))}>Next</button>
            </div>
          )}
        </>
      )}
    </>
  );
}
