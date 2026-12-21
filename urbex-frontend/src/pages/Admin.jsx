import { useState } from 'react';
import { Link } from 'react-router-dom';
import { api } from '../api';
import { ROLES, label } from '../constants';
import { RecordForm, Table, useLoad } from '../components/ui';

const ORG_TYPES = ['ngo', 'municipality', 'foundation', 'government', 'volunteer_group', 'company', 'other'];

export default function Admin() {
  const users = useLoad(() => api.users(), []);
  const orgs = useLoad(() => api.organizations(), []);
  const log = useLoad(() => api.queryLog(), []);
  const [actionErr, setActionErr] = useState('');
  const [importRes, setImportRes] = useState(null);

  const toggle = async (u, role) => {
    setActionErr('');
    try {
      await api.setRoles(u.userId, u.roles.includes(role) ? u.roles.filter((r) => r !== role) : [...u.roles, role]);
      await users.reload();
    } catch (err) { setActionErr(err.message); }
  };

  const setOrg = async (u, orgId) => {
    setActionErr('');
    try { await api.setOrganization(u.userId, orgId); await users.reload(); }
    catch (err) { setActionErr(err.message); }
  };

  return (
    <>
      <h1>Administration</h1>
      {(users.error || orgs.error || log.error || actionErr) && (
        <p className="error">{actionErr || users.error || orgs.error || log.error}</p>
      )}

      <h2>Users, roles and organizations</h2>
      <p className="muted">Organization Representatives must be linked to an organization.</p>
      <Table rows={users.data || []} cols={[['ID', (u) => u.userId], ['User', (u) => u.username],
        ...ROLES.map((role) => [role, (u) =>
          <input type="checkbox" checked={u.roles.includes(role)} disabled={role === 'Explorer'} onChange={() => toggle(u, role)} aria-label={`${u.username} ${role}`} />]),
        ['Organization', (u) => (
          <select value={u.organizationId ?? ''} onChange={(e) => setOrg(u, e.target.value)} aria-label={`${u.username} organization`}>
            <option value="">None</option>
            {(orgs.data || []).map((o) => <option key={o.organizationId} value={o.organizationId}>{o.name}</option>)}
          </select>)]]} />

      <h2>Organizations</h2>
      {(orgs.data || []).map((o) => (
        <section key={o.organizationId} className="card">
          <strong>{o.name}</strong> <span className="muted">· {label(o.organizationType)}{o.contactEmail ? ` · ${o.contactEmail}` : ''}</span>
          <details>
            <summary>Edit organization</summary>
            <RecordForm resetOnSubmit={false}
              initial={{ organizationName: o.name, organizationType: o.organizationType || 'other', contactEmail: o.contactEmail || '' }}
              onSubmit={async (d) => { await api.updateOrganization(o.organizationId, d); await orgs.reload(); }}
              fields={[
                { name: 'organizationName', label: 'Name', required: true, maxLength: 150 },
                { name: 'organizationType', label: 'Type', options: ORG_TYPES, required: true },
                { name: 'contactEmail', label: 'Contact e-mail', type: 'email', maxLength: 254 },
              ]} />
          </details>
        </section>
      ))}
      <RecordForm title="New organization" onSubmit={async (d) => { await api.createOrganization(d); await orgs.reload(); }} fields={[
        { name: 'organizationName', label: 'Name', required: true, maxLength: 150 },
        { name: 'organizationType', label: 'Type', options: ORG_TYPES, required: true },
        { name: 'contactEmail', label: 'Contact e-mail', type: 'email', maxLength: 254 }]} />

      <h2>External data importer</h2>
      <div className="row">
        <RecordForm title="Import from Overpass (OSM)" submit="Run Overpass import" resetOnSubmit={false}
          initial={{ countryCode: 'TR', countryName: 'Turkey', limit: 25, dryRun: true }}
          onSubmit={async (d) => { setImportRes(await api.importOverpass(d)); }}
          fields={[
            { name: 'countryCode', label: 'Country code (ISO-2)', maxLength: 2, pattern: '[A-Za-z]{2}' },
            { name: 'countryName', label: 'Country name', maxLength: 60 },
            { name: 'city', label: 'City (optional)', maxLength: 60 },
            { name: 'limit', label: 'Limit (1-200)', type: 'number', min: 1, max: 200 },
            { name: 'dryRun', label: 'Dry run (preview only)', type: 'checkbox' },
          ]} />
        <RecordForm title="Import from Wikidata" submit="Run Wikidata import" resetOnSubmit={false}
          initial={{ countryCode: 'TR', countryName: 'Turkey', limit: 25, includeMedia: true, dryRun: true }}
          onSubmit={async (d) => { setImportRes(await api.importWikidata(d)); }}
          fields={[
            { name: 'countryCode', label: 'Country code (ISO-2)', maxLength: 2, pattern: '[A-Za-z]{2}' },
            { name: 'countryName', label: 'Country name', maxLength: 60 },
            { name: 'limit', label: 'Limit (1-200)', type: 'number', min: 1, max: 200 },
            { name: 'includeMedia', label: 'Include Wikimedia images', type: 'checkbox' },
            { name: 'dryRun', label: 'Dry run (preview only)', type: 'checkbox' },
          ]} />
      </div>
      {importRes && (
        <section className="card">
          <h3>Import result ({importRes.provider}{importRes.dryRun ? ' · dry run' : ''})</h3>
          <p className="muted">
            Fetched: {importRes.fetchedCount} · Imported: {importRes.importedCount} · Duplicates: {importRes.skippedDuplicateCount} · Invalid: {importRes.skippedInvalidCount}
          </p>
          <Table rows={importRes.items || []} empty="No items returned." cols={[
            ['Name', (x) => (x.placeId ? <Link to={`/places/${x.placeId}`}>{x.name}</Link> : x.name)],
            ['Location', (x) => [x.city, x.district, x.country].filter(Boolean).join(', ')],
            ['Status', (x) => label(x.status)],
            ['External ID', (x) => x.externalId],
          ]} />
        </section>
      )}

      <h2>SQL query log</h2>
      <Table rows={log.data || []} empty="No entries yet." cols={[['Time', (q) => q.executedAt], ['SQL', (q) => <code>{q.sqlQuery}</code>]]} />
    </>
  );
}
