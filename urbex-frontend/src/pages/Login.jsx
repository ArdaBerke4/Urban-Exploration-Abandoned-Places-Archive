import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { api, isMock } from '../api';
import { useAuth } from '../auth';
import { RecordForm } from '../components/ui';

export default function Login() {
  const [register, setRegister] = useState(false);
  const { signIn } = useAuth();
  const nav = useNavigate();
  const fields = [
    { name: 'username', label: register ? 'Username' : 'Username or e-mail', required: true, minLength: 3, maxLength: 254, ...(register ? { maxLength: 30, pattern: '[A-Za-z0-9_.\\-]+', title: 'Letters, digits, _ . - only' } : {}) },
    ...(register ? [{ name: 'email', label: 'E-mail', type: 'email', required: true }] : []),
    { name: 'password', label: 'Password', type: 'password', required: true },
  ];
  return (
    <div className="narrow">
      <h1>{register ? 'Create account' : 'Log in'}</h1>
      {isMock && <p className="muted">Demo mode: any password. Users: explorer, researcher, moderator, orgrep, admin.</p>}
      <RecordForm key={String(register)} fields={fields} submit={register ? 'Register' : 'Log in'}
        onSubmit={async (d) => { signIn(await api[register ? 'register' : 'login'](d)); nav('/'); }} />
      {register && <p className="muted">Password: at least 8 characters with an uppercase letter, a lowercase letter, a digit and a special character.</p>}
      <button className="link" onClick={() => setRegister(!register)}>{register ? 'I already have an account' : 'Create a new account'}</button>
    </div>
  );
}
