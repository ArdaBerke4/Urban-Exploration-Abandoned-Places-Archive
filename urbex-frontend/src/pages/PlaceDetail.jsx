import { useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { api } from '../api';
import { useAuth } from '../auth';
import * as C from '../constants';
import { Badge, RecordForm, Table, useLoad } from '../components/ui';
import MapView from '../components/MapView';

const PLACE_EDITORS = ['Explorer', 'Researcher', 'Moderator', 'Administrator'];
const YEAR = { type: 'number', max: new Date().getFullYear() };

const safeUrl = (u) => (/^https?:/i.test(u) || u?.startsWith('/api/') ? u : undefined);

export default function PlaceDetail() {
  const { id } = useParams();
  const nav = useNavigate();
  const { user, hasRole } = useAuth();
  const { data: p, error, reload } = useLoad(() => api.getPlace(id), [id]);
  const sources = useLoad(() => api.sources(), []);
  const [tab, setTab] = useState('History');
  const [actionErr, setActionErr] = useState('');
  if (error) return <p className="error">{error}</p>;
  if (!p) return <p>Loading…</p>;

  const sourceOptions = (sources.data || []).map((s) => [s.sourceId, `${s.title} (${C.label(s.sourceType)})`]);
  const sourceFields = [
    { name: 'sourceId', label: 'Existing source (optional)', options: sourceOptions },
    { name: 'sourceType', label: 'New source type', options: C.SOURCE_TYPES },
    { name: 'sourceTitle', label: 'New source title', maxLength: 200 },
    { name: 'publisher', label: 'Publisher', maxLength: 150 },
    { name: 'sourceUrl', label: 'Source URL', type: 'url', maxLength: 500 },
  ];

  const add = (method) => async (d) => { await api[method](id, d); await Promise.all([reload(), sources.reload()]); };
  const form = (roles, props) => (hasRole(...roles) ? <RecordForm {...props} />
    : <p className="muted">{user ? `Only these roles can add records here: ${roles.join(', ')}.` : 'Log in to add records.'}</p>);
  const date = { type: 'date', max: C.today(), required: true };

  const detachTag = async (tagId) => {
    setActionErr('');
    try { await api.detachTag(id, tagId); await reload(); }
    catch (err) { setActionErr(err.message); }
  };

  const deactivate = async () => {
    if (!window.confirm('Deactivate this place? Its history is kept.')) return;
    setActionErr('');
    try { await api.deactivatePlace(id); nav('/'); }
    catch (err) { setActionErr(err.message); }
  };

  const tabs = {
    History: () => <>
      <Table rows={p.history} cols={[['Date', (r) => r.eventDate], ['Event', (r) => r.eventTitle], ['Details', (r) => r.details], ['Source', (r) => r.source]]} />
      {form(['Researcher', 'Administrator'], { title: 'Add historical record', onSubmit: add('addHistory'), fields: [
        { name: 'eventTitle', label: 'Event title', required: true, maxLength: 200 }, { name: 'eventDate', label: 'Event date', type: 'date' },
        { name: 'details', label: 'Details', type: 'textarea' }, ...sourceFields] })}
    </>,
    'Legal status': () => <>
      <Table rows={p.legal} cols={[['Category', (r) => <Badge value={r.legalCategory} />], ['Authority', (r) => r.authority], ['From', (r) => r.validFrom], ['Until', (r) => r.validUntil || 'Current'], ['Source', (r) => r.source]]} />
      {form(['Researcher', 'Moderator', 'Administrator'], { title: 'Add legal status', onSubmit: add('addLegal'), fields: [
        { name: 'legalCategory', label: 'Category', options: C.LEGAL_CATEGORIES, required: true }, { name: 'authority', label: 'Authority', required: true, maxLength: 150 },
        { name: 'validFrom', label: 'Valid from', type: 'date', required: true }, { name: 'validUntil', label: 'Valid until', type: 'date' }, ...sourceFields] })}
    </>,
    Hazards: () => <>
      <Table rows={p.hazards} cols={[['Date', (r) => r.reportDate], ['Type', (r) => C.label(r.hazardType)], ['Severity', (r) => <Badge value={r.severity} />], ['Status', (r) => <Badge value={r.reportStatus} />], ['Description', (r) => r.description], ['Reporter', (r) => r.reporter]]} />
      {form(['Explorer'], { title: 'Report a hazard', submit: 'Submit report', onSubmit: add('addHazard'), fields: [
        { name: 'hazardType', label: 'Type', options: C.HAZARD_TYPES, required: true }, { name: 'severity', label: 'Severity', options: C.SEVERITY, required: true },
        { name: 'description', label: 'Description', type: 'textarea', required: true }] })}
    </>,
    Condition: () => <>
      <Table rows={p.assessments} cols={[['Date', (r) => r.assessmentDate], ['Condition', (r) => C.label(r.structuralCondition)], ['Damage', (r) => <Badge value={r.damageLevel} />], ['Notes', (r) => r.notes], ['Assessor', (r) => r.assessor]]} />
      {form(['Explorer'], { title: 'Add condition assessment', onSubmit: add('addAssessment'), initial: { assessmentDate: C.today() }, fields: [
        { name: 'assessmentDate', label: 'Date', ...date }, { name: 'structuralCondition', label: 'Structural condition', options: C.CONDITIONS, required: true },
        { name: 'damageLevel', label: 'Damage level', options: C.SEVERITY, required: true }, { name: 'notes', label: 'Notes', type: 'textarea' }] })}
    </>,
    Explorations: () => <>
      <Table rows={p.explorations} cols={[['Date', (r) => r.explorationDate], ['Purpose', (r) => C.label(r.purpose)], ['Leader', (r) => r.leader], ['Participants', (r) => r.participants], ['Notes', (r) => r.notes]]} />
      {form(['Explorer'], { title: 'Log an exploration (you are the leader)', onSubmit: add('addExploration'), fields: [
        { name: 'explorationDate', label: 'Date', ...date }, { name: 'purpose', label: 'Purpose', options: C.PURPOSES, required: true },
        { name: 'participants', label: 'Other participants (user IDs, comma separated)' }, { name: 'notes', label: 'Notes', type: 'textarea' }] })}
    </>,
    Media: () => <>
      <Table rows={p.media} cols={[
        ['Preview', (r) => {
          const href = safeUrl(r.fileUrl);
          if (!href) return '—';
          return r.mediaType === 'video'
            ? <video className="thumb" src={href} controls preload="metadata" />
            : <a href={href} target="_blank" rel="noreferrer"><img className="thumb" src={href} alt={r.caption || r.mediaType} loading="lazy" /></a>;
        }],
        ['Type', (r) => C.label(r.mediaType)],
        ['Link', (r) => <a href={safeUrl(r.fileUrl)} target="_blank" rel="noreferrer">{r.fileUrl}</a>],
        ['Captured', (r) => r.captureDate], ['Caption', (r) => r.caption], ['Uploader', (r) => r.uploader],
      ]} />
      {form(['Explorer'], { title: 'Add photo / video', onSubmit: add('addMedia'), fields: [
        { name: 'mediaType', label: 'Type (required for URL only)', options: C.MEDIA_TYPES },
        { name: 'fileUrl', label: 'File URL (or choose a file)', type: 'url', maxLength: 500 },
        { name: 'file', label: 'Upload file (JPEG, PNG, WebP, MP4, WebM)', type: 'file', accept: 'image/jpeg,image/png,image/webp,video/mp4,video/webm' },
        { name: 'captureDate', label: 'Capture date', type: 'date', max: C.today() }, { name: 'caption', label: 'Caption', maxLength: 300 }] })}
    </>,
    Restoration: () => (p.projects.length ? p.projects.map((pr) => (
      <section key={pr.projectId} className="card">
        <h3>{pr.projectName} <Badge value={pr.projectStatus} /></h3>
        <p className="muted">{pr.organization} · {pr.startDate} → {pr.endDate || 'ongoing'}</p>
        <Table rows={pr.activities || []} empty="No activities yet." cols={[
          ['Date', (a) => a.activityDate], ['Type', (a) => C.label(a.activityType)], ['Description', (a) => a.description],
        ]} />
      </section>
    )) : <p className="muted">No restoration projects yet.</p>),
  };

  return (
    <>
      <div className="row">
        <div>
          <h1>{p.name}</h1>
          <p className="muted">{p.city}, {p.district}, {p.country} · Built {p.constructionYear ?? '?'} · Abandoned {p.abandonmentYear ?? '?'}</p>
          <p>{p.description}</p>
          <p>
            {(p.tagObjects || []).map((t) => (
              <span key={t.tagId} className="badge">
                {C.label(t.tagName)}
                {hasRole('Moderator', 'Administrator') && (
                  <button type="button" className="chip-x" title="Remove tag" onClick={() => detachTag(t.tagId)}>×</button>
                )}
              </span>
            ))}
          </p>
          {p.approximate && <p className="muted">Coordinates are approximate for this protected place. Log in to see exact coordinates.</p>}
          <p>Highest open hazard: <Badge value={p.maxSeverity} /> · Legal status: <Badge value={p.legalCategory} /></p>
          {actionErr && <p className="error">{actionErr}</p>}
          <div className="actions">
            {hasRole('Moderator', 'Administrator') && <button className="danger" onClick={deactivate}>Deactivate place</button>}
          </div>
          {hasRole(...PLACE_EDITORS) && (
            <>
              <details>
                <summary>Edit place details</summary>
                <RecordForm key={p.placeId} resetOnSubmit={false}
                  initial={{
                    name: p.name, country: p.country || '', city: p.city || '', district: p.district || '',
                    latitude: p.latitude, longitude: p.longitude,
                    constructionYear: p.constructionYear ?? '', abandonmentYear: p.abandonmentYear ?? '',
                    description: p.description || '',
                  }}
                  onSubmit={async (d) => { await api.updatePlace(id, d); await reload(); }}
                  fields={[
                    { name: 'name', label: 'Name', required: true, maxLength: 150 },
                    { name: 'country', label: 'Country', required: true, maxLength: 60 },
                    { name: 'city', label: 'City', required: true, maxLength: 60 },
                    { name: 'district', label: 'District', required: true, maxLength: 60 },
                    { name: 'latitude', label: 'Latitude', type: 'number', step: 'any', min: -90, max: 90, required: true },
                    { name: 'longitude', label: 'Longitude', type: 'number', step: 'any', min: -180, max: 180, required: true },
                    { name: 'constructionYear', label: 'Construction year', ...YEAR },
                    { name: 'abandonmentYear', label: 'Abandonment year', ...YEAR },
                    { name: 'description', label: 'Description', type: 'textarea' },
                  ]} />
              </details>
              <details>
                <summary>Add tags</summary>
                <RecordForm submit="Attach tags"
                  onSubmit={async (d) => { await api.attachTags(id, d.tags); await reload(); }}
                  fields={[{ name: 'tags', label: 'Tags (comma separated)', required: true }]} />
              </details>
            </>
          )}
        </div>
        <MapView places={[p]} />
      </div>
      <nav className="tabs">{Object.keys(tabs).map((t) => <button key={t} className={t === tab ? 'on' : ''} onClick={() => setTab(t)}>{t}</button>)}</nav>
      <div key={tab}>{tabs[tab]()}</div>
    </>
  );
}
