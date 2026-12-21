import { useEffect } from 'react';
import { Link } from 'react-router-dom';
import { MapContainer, TileLayer, CircleMarker, Circle, Popup, useMap, useMapEvents } from 'react-leaflet';

const COLORS = { low: '#3f8f5f', medium: '#c99a14', high: '#d9661f', critical: '#c0262d' };
const WORLD_BOUNDS = [[-85, -180], [85, 180]];

function Events({ onPick }) {
  useMapEvents({ click: (e) => onPick?.(e.latlng) });
  return null;
}
function Fit({ places }) {
  const map = useMap();
  const key = `${places.length}:${places[0]?.placeId ?? ''}:${places[places.length - 1]?.placeId ?? ''}`;
  useEffect(() => {
    if (!places.length) return;
    if (places.length === 1) {
      map.setView([places[0].latitude, places[0].longitude], 11);
    } else {
      map.fitBounds(places.map((p) => [p.latitude, p.longitude]), { padding: [24, 24], maxZoom: 12 });
    }
  }, [key]);
  return null;
}

export default function MapView({ places = [], center, radiusKm, onPick, fit = true }) {
  const dense = places.length > 200;
  return (
    <MapContainer center={[30, 15]} zoom={2} minZoom={2} maxZoom={18}
      maxBounds={WORLD_BOUNDS} maxBoundsViscosity={1.0} worldCopyJump={false}
      preferCanvas className="map">
      <TileLayer noWrap bounds={WORLD_BOUNDS}
        attribution="&copy; OpenStreetMap contributors"
        url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png" />
      <Events onPick={onPick} />
      {fit && <Fit places={places} />}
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
