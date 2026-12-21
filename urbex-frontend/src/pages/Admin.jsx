import { api } from '../api';
import { ROLES } from '../constants';
import { RecordForm, Table, useLoad } from '../components/ui';

const ORG_TYPES = ['ngo', 'municipality', 'foundation', 'government', 'volunteer_group', 'company', 'other'];

export default function Admin() {
  const users = useLoad(() => api.users(), []);
  const orgs = useLoad(() => api.organizations(), []);
  const log = useLoad(() => api.queryLog(), []);
  const toggle = async (u, role) => {
    await api.setRoles(u.userId, u.roles.includes(role) ? u.roles.filter((r) => r !== role) : [...u.roles, role]);
    users.reload();
  };
  const setOrg = async (u, orgId) => { await api.setOrganization(u.userId, orgId); users.reload(); };
  return (
    <>
      <h1>Administration</h1>
      {(users.error || orgs.error) && <p className="error">{users.error || orgs.error}</p>}
      <h2>Users, roles and organizations</h2>
      <p className="muted">Organization Representatives must be linked to an organization; they need to log in again after the change.</p>
      <Table rows={users.data || []} cols={[['ID', (u) => u.userId], ['User', (u) => u.username],
        ...ROLES.map((role) => [role, (u) =>
          <input type="checkbox" checked={u.roles.includes(role)} disabled={role === 'Explorer'} onChange={() => toggle(u, role)} aria-label={`${u.username} ${role}`} />]),
        ['Organization', (u) => (
          <select value={u.organizationId ?? ''} onChange={(e) => setOrg(u, e.target.value)} aria-label={`${u.username} organization`}>
            <option value="">None</option>
            {(orgs.data || []).map((o) => <option key={o.organizationId} value={o.organizationId}>{o.name}</option>)}
          </select>)]]} />
      <RecordForm title="New organization" onSubmit={async (d) => { await api.createOrganization(d); orgs.reload(); }} fields={[
        { name: 'organizationName', label: 'Name', required: true, maxLength: 150 },
        { name: 'organizationType', label: 'Type', options: ORG_TYPES, required: true },
        { name: 'contactEmail', label: 'Contact e-mail', type: 'email' }]} />
      <h2>SQL query log</h2>
      <Table rows={log.data || []} empty="No entries yet." cols={[['Time', (q) => q.executedAt], ['SQL', (q) => <code>{q.sqlQuery}</code>]]} />
    </>
  );
}
