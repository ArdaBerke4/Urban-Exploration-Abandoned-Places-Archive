import { useEffect, useRef } from 'react';
import { Link } from 'react-router-dom';
import { MapContainer, TileLayer, CircleMarker, Circle, Popup, useMap, useMapEvents } from 'react-leaflet';

const COLORS = { low: '#3f8f5f', medium: '#c99a14', high: '#d9661f', critical: '#c0262d' };
const WORLD_BOUNDS = [[-65, -180], [82, 180]];

function calcWorldZoom(map) {
  const w = map.getContainer().clientWidth || 1024;
  return Math.max(1.5, Number(Math.log2(w / 256).toFixed(2)));
}

function Controller({ places, fit, onPick }) {
  const map = useMap();
  const baseZoomRef = useRef(2);

  const syncDragging = () => {
    const zoomedIn = map.getZoom() > baseZoomRef.current + 0.05;
    if (zoomedIn) map.dragging.enable();
    else map.dragging.disable();
  };

  useMapEvents({
    click: (e) => onPick?.(e.latlng),
    zoomend: syncDragging,
  });

  useEffect(() => {
    const updateMinZoom = () => {
      const z = calcWorldZoom(map);
      baseZoomRef.current = z;
      map.setMinZoom(z);
      if (map.getZoom() < z) map.setZoom(z, { animate: false });
      syncDragging();
    };
    updateMinZoom();
    window.addEventListener('resize', updateMinZoom);
    return () => window.removeEventListener('resize', updateMinZoom);
  }, [map]);

  const key = `${places.length}:${places[0]?.placeId ?? ''}:${places[places.length - 1]?.placeId ?? ''}`;
  useEffect(() => {
    if (!fit || !places.length) return;
    const z = calcWorldZoom(map);
    baseZoomRef.current = z;
    map.setMinZoom(z);
    if (places.length === 1) {
      map.setView([places[0].latitude, places[0].longitude], 11);
    } else {
      const lons = places.map((p) => p.longitude);
      const span = Math.max(...lons) - Math.min(...lons);
      if (span > 180) {
        map.setView([25, 10], z, { animate: false });
      } else {
        map.fitBounds(places.map((p) => [p.latitude, p.longitude]), { padding: [24, 24], maxZoom: 12 });
      }
    }
    syncDragging();
  }, [key, fit, map]);

  return null;
}

export default function MapView({ places = [], center, radiusKm, onPick, fit = true }) {
  const dense = places.length > 200;
  return (
    <MapContainer center={fit ? [25, 10] : [38.9, 35.2]} zoom={fit ? 2 : 5}
      minZoom={1.5} maxZoom={18} zoomSnap={0.25} zoomDelta={0.5}
      maxBounds={WORLD_BOUNDS} maxBoundsViscosity={1.0} worldCopyJump={false}
      preferCanvas className="map">
      <TileLayer noWrap bounds={WORLD_BOUNDS}
        attribution="Tiles &copy; Esri"
        url="https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}" />
      <Controller places={places} fit={fit} onPick={onPick} />
      {places.map((p) => (
        <CircleMarker key={p.placeId} center={[p.latitude, p.longitude]} radius={dense ? 6 : 9}
          pathOptions={{ color: '#fff', weight: dense ? 1 : 2, fillColor: COLORS[p.maxSeverity] || '#2f5d8c', fillOpacity: 0.92 }}>
          <Popup>
            <Link to={`/places/${p.placeId}`}>{p.name}</Link><br />
            {p.city}, {p.district}{p.country ? `, ${p.country}` : ''}
            {p.distanceKm != null && <> · {p.distanceKm.toFixed(1)} km</>}
          </Popup>
        </CircleMarker>
      ))}
      {center && <CircleMarker center={center} radius={5} pathOptions={{ color: '#111' }} />}
      {center && radiusKm > 0 && <Circle center={center} radius={radiusKm * 1000} pathOptions={{ color: '#2f5d8c', fillOpacity: 0.08 }} />}
    </MapContainer>
  );
}
