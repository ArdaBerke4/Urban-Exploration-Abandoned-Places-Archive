import { useState } from 'react';
import { Link } from 'react-router-dom';
import { api } from '../api';
import { REPORT_STATUS, label } from '../constants';
import { Badge, Table, useLoad } from '../components/ui';

export default function Moderation() {
  const [status, setStatus] = useState('open');
  const [actionErr, setActionErr] = useState('');
  const { data, error, reload } = useLoad(() => api.hazardQueue(status), [status]);
  const review = async (id, s) => {
    setActionErr('');
    try { await api.reviewHazard(id, s); await reload(); }
    catch (err) { setActionErr(err.message); }
  };
  return (
    <>
      <h1>Hazard moderation queue</h1>
      <label className="inline">Status <select value={status} onChange={(e) => setStatus(e.target.value)}>
        <option value="">All</option>{REPORT_STATUS.map((s) => <option key={s} value={s}>{label(s)}</option>)}
      </select></label>
      {(error || actionErr) && <p className="error">{error || actionErr}</p>}
      <Table rows={data || []} empty="No reports in this status." cols={[
        ['Place', (r) => <Link to={`/places/${r.placeId}`}>{r.place}</Link>], ['Type', (r) => label(r.hazardType)],
        ['Severity', (r) => <Badge value={r.severity} />], ['Description', (r) => r.description],
        ['Reported', (r) => `${r.reportDate} · ${r.reporter}`], ['Status', (r) => <Badge value={r.reportStatus} />],
        ['Reviewer', (r) => r.reviewer],
        ['Action', (r) => <div className="actions">{REPORT_STATUS.filter((s) => s !== 'open' && s !== r.reportStatus).map((s) =>
          <button key={s} onClick={() => review(r.hazardId, s)}>{label(s)}</button>)}</div>],
      ]} />
    </>
  );
}
