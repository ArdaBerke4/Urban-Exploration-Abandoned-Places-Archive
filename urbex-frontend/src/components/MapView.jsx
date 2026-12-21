import { useEffect } from 'react';
import { Link } from 'react-router-dom';
import { MapContainer, TileLayer, CircleMarker, Circle, Popup, useMap, useMapEvents } from 'react-leaflet';

const COLORS = { low: '#3f8f5f', medium: '#c99a14', high: '#d9661f', critical: '#c0262d' };

function Events({ onPick }) {
  useMapEvents({ click: (e) => onPick?.(e.latlng) });
  return null;
}
function Fit({ places }) {
  const map = useMap();
  const key = places.map((p) => p.placeId).join();
  useEffect(() => {
    if (places.length) map.fitBounds(places.map((p) => [p.latitude, p.longitude]), { padding: [30, 30], maxZoom: 12 });
  }, [key]);
  return null;
}

export default function MapView({ places = [], center, radiusKm, onPick, fit = true }) {
  return (
    <MapContainer center={[38.6, 27.8]} zoom={7} className="map">
      <TileLayer attribution="&copy; OpenStreetMap contributors" url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png" />
      <Events onPick={onPick} />
      {fit && <Fit places={places} />}
      {places.map((p) => (
        <CircleMarker key={p.placeId} center={[p.latitude, p.longitude]} radius={9}
          pathOptions={{ color: '#fff', weight: 2, fillColor: COLORS[p.maxSeverity] || '#2f5d8c', fillOpacity: 1 }}>
          <Popup>
            <Link to={`/places/${p.placeId}`}>{p.name}</Link><br />
            {p.city}, {p.district}
            {p.distanceKm != null && <> · {p.distanceKm.toFixed(1)} km</>}
          </Popup>
        </CircleMarker>
      ))}
      {center && <CircleMarker center={center} radius={5} pathOptions={{ color: '#111' }} />}
      {center && radiusKm > 0 && <Circle center={center} radius={radiusKm * 1000} pathOptions={{ color: '#2f5d8c', fillOpacity: 0.08 }} />}
    </MapContainer>
  );
}
