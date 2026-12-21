import { useState } from 'react';
import { Link } from 'react-router-dom';
import { api } from '../api';
import { LEGAL_CATEGORIES, PROJECT_STATUS, SEVERITY, label } from '../constants';
import { Badge, useLoad } from '../components/ui';
import MapView from '../components/MapView';

export default function Discover() {
  const [f, setF] = useState({ radiusKm: '' });
  const tags = useLoad(() => api.tags(), []);
  const { data: places, error } = useLoad(() => api.searchPlaces(f), [f]);
  const bind = (k) => ({ value: f[k] ?? '', onChange: (e) => setF({ ...f, [k]: e.target.value }) });
  const select = (k, text, options) => (
    <label>{text}<select {...bind(k)}><option value="">Any</option>{options.map((o) => <option key={o} value={o}>{label(o)}</option>)}</select></label>
  );
  const input = (k, text, type = 'text') => <label>{text}<input type={type} {...bind(k)} /></label>;
  const center = f.lat != null ? [f.lat, f.lng] : null;

  return (
    <div className="discover">
      <aside className="card filters">
        <h3>Search filters</h3>
        {input('name', 'Name')}
        {input('city', 'City')}
        {select('tag', 'Tag', tags.data || [])}
        <div className="pair">{input('builtFrom', 'Built from', 'number')}{input('builtTo', 'Built to', 'number')}</div>
        <div className="pair">{input('abandonedFrom', 'Abandoned from', 'number')}{input('abandonedTo', 'Abandoned to', 'number')}</div>
        {select('severity', 'Open hazard severity', SEVERITY)}
        {select('legalCategory', 'Current legal status', LEGAL_CATEGORIES)}
        {select('projectStatus', 'Restoration status', PROJECT_STATUS)}
        {input('radiusKm', 'Radius (km)', 'number')}
        <p className="muted">{center ? `Centre: ${f.lat.toFixed(3)}, ${f.lng.toFixed(3)}` : 'Click the map to set the search centre.'}</p>
        <button type="button" onClick={() => setF({ radiusKm: '' })}>Clear filters</button>
      </aside>
      <section>
        <MapView places={places || []} center={center} radiusKm={+f.radiusKm} fit={!center}
          onPick={(p) => setF({ ...f, lat: p.lat, lng: p.lng, radiusKm: f.radiusKm || '25' })} />
        {error && <p className="error">{error}</p>}
        <p>{places ? `${places.length} place(s) found` : 'Loading…'}</p>
        <div className="cards">
          {places?.map((p) => (
            <Link key={p.placeId} to={`/places/${p.placeId}`} className="card">
              <h3>{p.name}</h3>
              <p className="muted">{p.city}, {p.district} · {p.constructionYear ?? '?'}–{p.abandonmentYear ?? '?'}</p>
              <p>{p.tags.map((t) => <span key={t} className="badge">{label(t)}</span>)}</p>
              <p>Hazard: <Badge value={p.maxSeverity} /> · Legal: <Badge value={p.legalCategory} /></p>
            </Link>
          ))}
        </div>
      </section>
    </div>
  );
}
