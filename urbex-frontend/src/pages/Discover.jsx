import { useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { api } from '../api';
import { LEGAL_CATEGORIES, PROJECT_STATUS, SEVERITY, label } from '../constants';
import { Badge, useLoad } from '../components/ui';
import MapView from '../components/MapView';

const PAGE_SIZE = 24;

export default function Discover() {
  const [f, setF] = useState({ radiusKm: '' });
  const [debounced, setDebounced] = useState(f);
  const [page, setPage] = useState(0);
  const [covers, setCovers] = useState({});
  const [broken, setBroken] = useState({});

  useEffect(() => {
    const t = setTimeout(() => { setDebounced(f); setPage(0); }, 300);
    return () => clearTimeout(t);
  }, [f]);

  const tags = useLoad(() => api.tags(), []);
  const { data: allPlaces, error } = useLoad(() => api.searchPlaces(debounced), [debounced]);

  // Prioritize places that have photos first while keeping relative order within each group.
  const sortedPlaces = useMemo(() => (
    allPlaces ? [...allPlaces].sort((a, b) => (b.media > 0 ? 1 : 0) - (a.media > 0 ? 1 : 0)) : null
  ), [allPlaces]);

  const totalElements = sortedPlaces?.length ?? 0;
  const totalPages = Math.max(1, Math.ceil(totalElements / PAGE_SIZE));
  const safePage = Math.min(page, totalPages - 1);
  const places = useMemo(
    () => (sortedPlaces ? sortedPlaces.slice(safePage * PAGE_SIZE, (safePage + 1) * PAGE_SIZE) : null),
    [sortedPlaces, safePage]
  );

  const visiblePhotoIdsKey = (places || []).filter((p) => p.media > 0).map((p) => p.placeId).join(',');
  useEffect(() => {
    if (!visiblePhotoIdsKey) return;
    let active = true;
    const ids = visiblePhotoIdsKey.split(',').map(Number);
    api.placeCovers?.(ids).then((map) => {
      if (active && map) setCovers((prev) => ({ ...prev, ...map }));
    });
    return () => { active = false; };
  }, [visiblePhotoIdsKey]);

  const bind = (k) => ({ value: f[k] ?? '', onChange: (e) => setF({ ...f, [k]: e.target.value }) });
  const select = (k, text, options) => (
    <label>{text}<select {...bind(k)}><option value="">Any</option>{options.map((o) => {
      const [v, t] = Array.isArray(o) ? o : [o, label(o)];
      return <option key={v} value={v}>{t}</option>;
    })}</select></label>
  );
  const input = (k, text, type = 'text') => <label>{text}<input type={type} {...bind(k)} /></label>;
  const center = f.lat != null ? [f.lat, f.lng] : null;

  return (
    <div className="discover">
      <aside className="card filters">
        <h3>Search filters</h3>
        {input('name', 'Name')}
        {input('country', 'Country')}
        {input('city', 'City')}
        {select('tag', 'Tag', tags.data || [])}
        <div className="pair">{input('builtFrom', 'Built from', 'number')}{input('builtTo', 'Built to', 'number')}</div>
        <div className="pair">{input('abandonedFrom', 'Abandoned from', 'number')}{input('abandonedTo', 'Abandoned to', 'number')}</div>
        {select('severity', 'Open hazard severity', SEVERITY)}
        {select('hasOpenHazards', 'Has open hazards', [['true', 'Yes'], ['false', 'No']])}
        {select('legalCategory', 'Current legal status', LEGAL_CATEGORIES)}
        {select('projectStatus', 'Restoration status', PROJECT_STATUS)}
        {input('radiusKm', 'Radius (km)', 'number')}
        <p className="muted">{center ? `Centre: ${f.lat.toFixed(3)}, ${f.lng.toFixed(3)}` : 'Click the map to set the search centre.'}</p>
        <button type="button" onClick={() => setF({ radiusKm: '' })}>Clear filters</button>
      </aside>
      <section>
        <MapView places={allPlaces || []} center={center} radiusKm={+f.radiusKm} fit={!center}
          onPick={(p) => setF({ ...f, lat: p.lat, lng: p.lng, radiusKm: f.radiusKm || '25' })} />
        {error && <p className="error">{error}</p>}
        <p>{allPlaces ? `${totalElements} place(s) found` : 'Loading…'}</p>
        <div className="cards">
          {places?.map((p) => {
            const photo = covers[p.placeId];
            const showPhoto = Boolean(photo && !broken[p.placeId]);
            return (
              <Link key={p.placeId} to={`/places/${p.placeId}`} className="card place-card">
                {showPhoto && (
                  <div className="card-photo-wrap">
                    <img className="card-photo" src={photo} alt={p.name} loading="lazy"
                      onError={() => setBroken((prev) => ({ ...prev, [p.placeId]: true }))} />
                  </div>
                )}
                <h3>{p.name}</h3>
                <p className="muted">
                  {p.city}, {p.district}{p.country ? `, ${p.country}` : ''} · {p.constructionYear ?? '?'}–{p.abandonmentYear ?? '?'}
                  {p.distanceKm != null && <> · {p.distanceKm.toFixed(1)} km</>}
                </p>
                <p>{p.tags.map((t) => <span key={t} className="badge">{label(t)}</span>)}</p>
                <p>Hazard: <Badge value={p.maxSeverity} /> · Legal: <Badge value={p.legalCategory} /></p>
              </Link>
            );
          })}
        </div>
        {totalPages > 1 && (
          <div className="pager">
            <button type="button" disabled={safePage <= 0} onClick={() => setPage((n) => Math.max(0, n - 1))}>Previous</button>
            <span className="muted">Page {safePage + 1} of {totalPages}</span>
            <button type="button" disabled={safePage + 1 >= totalPages} onClick={() => setPage((n) => Math.min(totalPages - 1, n + 1))}>Next</button>
          </div>
        )}
      </section>
    </div>
  );
}
