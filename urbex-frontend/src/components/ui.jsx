import { useCallback, useEffect, useState } from 'react';
import { countryCode, label } from '../constants';

export function CountryFlag({ country }) {
  const code = countryCode(country);
  if (!code) return <span className="flag-fallback" aria-hidden="true">🌍</span>;
  return (
    <img className="flag" src={`https://flagcdn.com/24x18/${code}.png`}
      srcSet={`https://flagcdn.com/48x36/${code}.png 2x`} width="20" height="15" alt=""
      onError={(e) => { e.currentTarget.style.display = 'none'; }} />
  );
}

export function useLoad(fn, deps) {
  const [state, set] = useState({ data: null, error: '' });
  const reload = useCallback(() => fn().then((data) => set({ data, error: '' }), (e) => set({ data: null, error: e.message })), deps);
  useEffect(() => { reload(); }, [reload]);
  return { ...state, reload };
}

export const Badge = ({ value }) => (value ? <span className={`badge ${value}`}>{label(value)}</span> : <span className="muted">—</span>);

export function Table({ cols, rows, empty = 'No records yet.' }) {
  if (!rows.length) return <p className="muted">{empty}</p>;
  return (
    <div className="scroll"><table>
      <thead><tr>{cols.map((c) => <th key={c[0]}>{c[0]}</th>)}</tr></thead>
      <tbody>{rows.map((r, i) => <tr key={i}>{cols.map((c) => <td key={c[0]}>{c[1](r) ?? '—'}</td>)}</tr>)}</tbody>
    </table></div>
  );
}

// fields: { name, label, type?, options?, required?, ...inputProps }
export function RecordForm({ title, fields, onSubmit, submit = 'Save', initial = {}, position, resetOnSubmit = true }) {
  const [values, set] = useState(initial);
  const [msg, setMsg] = useState(null);
  const [round, setRound] = useState(0);
  useEffect(() => { if (position) set((v) => ({ ...v, ...position })); }, [position]);
  const send = async (e) => {
    e.preventDefault();
    try {
      await onSubmit(values);
      if (resetOnSubmit) { set(initial); setRound((n) => n + 1); }
      setMsg({ ok: true, text: 'Saved.' });
    } catch (err) { setMsg({ ok: false, text: err.message }); }
  };
  return (
    <form className="card form" onSubmit={send}>
      {title && <h3>{title}</h3>}
      <div className="grid">
        {fields.map(({ name, label: text, options, type = 'text', ...rest }) => {
          if (type === 'file') {
            return <label key={name}>{text}<input key={round} type="file" accept={rest.accept} onChange={(e) => set({ ...values, [name]: e.target.files[0] })} /></label>;
          }
          if (type === 'checkbox') {
            return (
              <label key={name} className="check">
                <input type="checkbox" checked={Boolean(values[name])} onChange={(e) => set({ ...values, [name]: e.target.checked })} {...rest} />
                <span>{text}</span>
              </label>
            );
          }
          const props = { ...rest, value: values[name] ?? '', onChange: (e) => set({ ...values, [name]: e.target.value }) };
          return (
            <label key={name} className={type === 'textarea' ? 'wide' : ''}>{text}
              {options ? (
                <select {...props}><option value="">Select…</option>{options.map((o) => {
                  const [v, t] = Array.isArray(o) ? o : [o, label(o)];
                  return <option key={v} value={v}>{t}</option>;
                })}</select>
              ) : type === 'textarea' ? <textarea rows="3" {...props} /> : <input type={type} {...props} />}
            </label>
          );
        })}
      </div>
      <button>{submit}</button>
      {msg && <span className={msg.ok ? 'ok' : 'error'}> {msg.text}</span>}
    </form>
  );
}
