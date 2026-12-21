import { Link } from 'react-router-dom';
import { api } from '../api';
import { label } from '../constants';
import { Badge, Table, useLoad } from '../components/ui';

function Bars({ title, data }) {
  const entries = Object.entries(data).sort((a, b) => b[1] - a[1]);
  const max = Math.max(1, ...entries.map((e) => e[1]));
  return (
    <div className="card"><h3>{title}</h3>
      {entries.map(([k, v]) => (
        <div key={k} className="bar"><span>{label(k)}</span><i><b style={{ width: `${(v / max) * 100}%` }} /></i><span>{v}</span></div>
      ))}
    </div>
  );
}

function csv(rows) {
  const cols = ['name','city','district','constructionYear','abandonmentYear','legalCategory','openHazards','maxSeverity','explorations','media'];
  // Leading = + - @ would be run as a formula by spreadsheet programs
  const cell = (v) => `"${String(v ?? '').replace(/^[=+\-@]/, "'$&").replace(/"/g, '""')}"`;
  const text = [cols.join(','), ...rows.map((r) => cols.map((c) => cell(r[c])).join(','))].join('\n');
  const a = document.createElement('a');
  a.href = URL.createObjectURL(new Blob([text], { type: 'text/csv' }));
  a.download = 'place-summary.csv';
  a.click();
  URL.revokeObjectURL(a.href);
}

export default function Reports() {
  const { data: s, error } = useLoad(() => api.stats(), []);
  if (error) return <p className="error">{error}</p>;
  if (!s) return <p>Loading…</p>;
  return (
    <>
      <h1>Reports</h1>
      <div className="tiles">{Object.entries({ Places: s.totals.places, Explorations: s.totals.explorations, 'Media items': s.totals.media, 'Open hazards': s.totals.openHazards, 'Active projects': s.totals.activeProjects })
        .map(([k, v]) => <div key={k} className="card"><strong>{v}</strong><span>{k}</span></div>)}</div>
      <div className="cards">
        <Bars title="Places by city" data={s.byCity} />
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
      <div className="row between"><h2>Place summary</h2><button onClick={() => csv(s.summary)}>Download CSV</button></div>
      <Table rows={s.summary} cols={[['Place', (r) => <Link to={`/places/${r.placeId}`}>{r.name}</Link>], ['City', (r) => r.city], ['Legal', (r) => <Badge value={r.legalCategory} />], ['Open hazards', (r) => r.openHazards], ['Max severity', (r) => <Badge value={r.maxSeverity} />], ['Explorations', (r) => r.explorations], ['Media', (r) => r.media]]} />
    </>
  );
}
