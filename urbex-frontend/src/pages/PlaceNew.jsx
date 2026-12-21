import { useNavigate } from 'react-router-dom';
import { useState } from 'react';
import { api } from '../api';
import { RecordForm } from '../components/ui';
import MapView from '../components/MapView';

const year = { type: 'number', max: new Date().getFullYear() };

export default function PlaceNew() {
  const nav = useNavigate();
  const [pos, setPos] = useState(null);
  return (
    <>
      <h1>Register a place</h1>
      <p className="muted">Click the map to fill in the coordinates.</p>
      <MapView fit={false} center={pos && [pos.latitude, pos.longitude]}
        onPick={(p) => setPos({ latitude: p.lat.toFixed(6), longitude: p.lng.toFixed(6) })} />
      <RecordForm position={pos} initial={{ country: 'Turkey' }}
        onSubmit={async (d) => { const p = await api.createPlace(d); nav(`/places/${p.placeId}`); }}
        fields={[
          { name: 'name', label: 'Name', required: true, maxLength: 150 }, { name: 'country', label: 'Country', required: true, maxLength: 60 },
          { name: 'city', label: 'City', required: true, maxLength: 60 }, { name: 'district', label: 'District', required: true, maxLength: 60 },
          { name: 'latitude', label: 'Latitude', type: 'number', step: 'any', min: -90, max: 90, required: true },
          { name: 'longitude', label: 'Longitude', type: 'number', step: 'any', min: -180, max: 180, required: true },
          { name: 'constructionYear', label: 'Construction year', ...year }, { name: 'abandonmentYear', label: 'Abandonment year', ...year },
          { name: 'tags', label: 'Tags (comma separated)' }, { name: 'description', label: 'Description', type: 'textarea' },
        ]} />
    </>
  );
}
