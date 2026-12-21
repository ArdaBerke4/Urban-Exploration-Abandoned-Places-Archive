import { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { api } from '../api';
import { countryCode, label } from '../constants';
import { Badge, Table, useLoad } from '../components/ui';

function CountryFlag({ country }) {
  const code = countryCode(country);
  if (!code) return <span className="flag-fallback" aria-hidden="true">🌍</span>;
  return (
    <img className="flag" src={`https://flagcdn.com/24x18/${code}.png`}
      srcSet={`https://flagcdn.com/48x36/${code}.png 2x`} width="20" height="15" alt=""
      onError={(e) => { e.currentTarget.style.display = 'none'; }} />
  );
}

function Bars({ title, data, showFlag = false }) {
  const entries = Object.entries(data || {}).sort((a, b) => b[1] - a[1]);
  const max = Math.max(1, ...entries.map((e) => e[1]));
  return (
    <div className="card"><h3>{title}</h3>
      {entries.map(([k, v]) => (
        <div key={k} className="bar">
          <span className="bar-label">{showFlag && <CountryFlag country={k} />}{showFlag ? k : label(k)}</span>
          <i><b style={{ width: `${(v / max) * 100}%` }} /></i>
          <span>{v}</span>
        </div>
      ))}
    </div>
  );
}

function csv(rows, filename = 'place-summary.csv') {
  const cols = ['name', 'country', 'city', 'district', 'constructionYear', 'abandonmentYear', 'legalCategory', 'openHazards', 'maxSeverity', 'explorations', 'media'];
  // Leading = + - @ would be run as a formula by spreadsheet programs
  const cell = (v) => `"${String(v ?? '').replace(/^[=+\-@]/, "'$&").replace(/"/g, '""')}"`;
  const text = [cols.join(','), ...rows.map((r) => cols.map((c) => cell(r[c])).join(','))].join('\n');
  const a = document.createElement('a');
  a.href = URL.createObjectURL(new Blob([text], { type: 'text/csv' }));
  a.download = filename;
  a.click();
  URL.revokeObjectURL(a.href);
}

export default function Reports() {
  const { data: s, error } = useLoad(() => api.stats(), []);
  const [selectedCountry, setSelectedCountry] = useState(null);

  const byCountryGroups = useMemo(() => {
    const map = new Map();
    for (const r of s?.summary || []) {
      const c = r.country || 'Unknown';
      if (!map.has(c)) map.set(c, []);
      map.get(c).push(r);
    }
    return [...map.entries()].sort((a, b) => b[1].length - a[1].length);
  }, [s]);

  if (error) return <p className="error">{error}</p>;
  if (!s) return <p>Loading…</p>;

  const activeRows = selectedCountry ? (byCountryGroups.find(([c]) => c === selectedCountry)?.[1] || []) : [];

  return (
    <>
      <h1>Reports</h1>
      <div className="tiles">{Object.entries({ Places: s.totals.places, Explorations: s.totals.explorations, 'Media items': s.totals.media, 'Open hazards': s.totals.openHazards, 'Active projects': s.totals.activeProjects })
        .map(([k, v]) => <div key={k} className="card"><strong>{v}</strong><span>{k}</span></div>)}</div>
      <div className="cards">
        <Bars title="Places by country" data={s.byCountry} showFlag />
        <Bars title="Places by legal status" data={s.byLegal} />
        <Bars title="Places by highest open hazard" data={s.bySeverity} />
        {s.byProjectStatus && <Bars title="Projects by status" data={s.byProjectStatus} />}
      </div>
      <h2>Most explored places</h2>
      <Table rows={s.mostExplored || []} empty="No explorations recorded yet." cols={[
        ['Place', (r) => <Link to={`/places/${r.placeId}`}>{r.name}</Link>],
        ['City', (r) => r.city], ['Explorations', (r) => r.explorationCount], ['Media', (r) => r.mediaCount],
      ]} />
      <h2>Places with open hazards</h2>
      <Table rows={s.openHazardPlaces || []} empty="No open hazards." cols={[
        ['Place', (r) => <Link to={`/places/${r.placeId}`}>{r.placeName}</Link>],
        ['Open hazards', (r) => r.activeHazardCount], ['Max severity', (r) => <Badge value={r.maxSeverity} />],
      ]} />
      <h2>Places with active restorations</h2>
      <Table rows={s.activeRestorationPlaces || []} empty="No active restoration projects." cols={[
        ['Place', (r) => <Link to={`/places/${r.placeId}`}>{r.name}</Link>],
        ['City', (r) => r.city], ['Active projects', (r) => r.activeProjectCount],
      ]} />
      <div className="row between">
        <h2>Place summary by country</h2>
        <button onClick={() => csv(s.summary, 'place-summary-all.csv')}>Download all CSV</button>
      </div>
      <p className="muted">Select a country icon to view its place reports (only one country is shown at a time).</p>
      <div className="country-grid">
        {byCountryGroups.map(([country, rows]) => {
          const active = selectedCountry === country;
          return (
            <button key={country} type="button" className={`country-btn${active ? ' on' : ''}`}
              aria-pressed={active}
              onClick={() => setSelectedCountry((prev) => (prev === country ? null : country))}>
              <CountryFlag country={country} />
              <span className="country-name">{country}</span>
              <span className="country-count">{rows.length}</span>
            </button>
          );
        })}
      </div>
      {selectedCountry && (
        <section className="card">
          <div className="row between">
            <h3 className="country-heading">
              <CountryFlag country={selectedCountry} /> {selectedCountry} ({activeRows.length} places)
            </h3>
            <div className="actions">
              <button type="button" onClick={() => csv(activeRows, `place-summary-${selectedCountry.toLowerCase().replace(/\s+/g, '-')}.csv`)}>
                Download CSV
              </button>
              <button type="button" className="secondary" onClick={() => setSelectedCountry(null)}>Close</button>
            </div>
          </div>
          <Table rows={activeRows} cols={[
            ['Place', (r) => <Link to={`/places/${r.placeId}`}>{r.name}</Link>],
            ['City', (r) => r.city], ['Legal', (r) => <Badge value={r.legalCategory} />],
            ['Open hazards', (r) => r.openHazards], ['Max severity', (r) => <Badge value={r.maxSeverity} />],
            ['Explorations', (r) => r.explorations], ['Media', (r) => r.media],
          ]} />
        </section>
      )}
    </>
  );
}
