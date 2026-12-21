import { api } from '../api';
import { useAuth } from '../auth';
import { ACTIVITY_TYPES, PROJECT_STATUS, label, today } from '../constants';
import { Badge, RecordForm, Table, useLoad } from '../components/ui';

export default function Restoration() {
  const { user } = useAuth();
  const { data, error, reload } = useLoad(() => api.projects(), []);
  const places = useLoad(() => api.searchPlaces({}), []);
  const own = (data || []).filter((p) => p.organizationId === user.organizationId);
  const run = (fn) => async (d) => { await fn(d); await reload(); };
  return (
    <>
      <h1>Restoration projects</h1>
      <p className="muted">You can manage only your own organization's projects.</p>
      {user.organizationId == null && <p className="error">Your account is not linked to an organization yet. Ask an administrator, then log in again.</p>}
      {error && <p className="error">{error}</p>}
      {own.map((p) => (
        <section key={p.projectId} className="card">
          <h3>{p.projectName} <Badge value={p.projectStatus} /></h3>
          <p className="muted">{p.place} · {p.organization} · {p.startDate} → {p.endDate || 'ongoing'}</p>
          <Table rows={p.activities} empty="No activities yet." cols={[['Date', (a) => a.activityDate], ['Type', (a) => label(a.activityType)], ['Description', (a) => a.description]]} />
          <details><summary>Update status</summary>
            <RecordForm initial={{ projectStatus: p.projectStatus, endDate: p.endDate || '' }} onSubmit={run((d) => api.updateProject(p.projectId, { ...d, endDate: d.endDate || null }))}
              fields={[{ name: 'projectStatus', label: 'Status', options: PROJECT_STATUS, required: true }, { name: 'endDate', label: 'End date', type: 'date' }]} />
          </details>
          <details><summary>Add activity</summary>
            <RecordForm initial={{ activityDate: today() }} onSubmit={run((d) => api.addActivity(p.projectId, d))} fields={[
              { name: 'activityDate', label: 'Date', type: 'date', required: true }, { name: 'activityType', label: 'Type', options: ACTIVITY_TYPES, required: true },
              { name: 'description', label: 'Description', type: 'textarea' }]} />
          </details>
        </section>
      ))}
      <RecordForm title="New project" initial={{ projectStatus: 'planned' }} onSubmit={run((d) => api.createProject(d))} fields={[
        { name: 'projectName', label: 'Project name', required: true, maxLength: 150 },
        { name: 'placeId', label: 'Place', required: true, options: (places.data || []).map((p) => [p.placeId, p.name]) },
        { name: 'startDate', label: 'Start date', type: 'date', required: true }, { name: 'endDate', label: 'End date', type: 'date' },
        { name: 'projectStatus', label: 'Status', options: PROJECT_STATUS, required: true }]} />
    </>
  );
}
