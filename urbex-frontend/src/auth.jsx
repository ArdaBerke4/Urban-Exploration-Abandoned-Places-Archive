import { createContext, useContext, useState } from 'react';
import { api } from './api';

const Ctx = createContext(null);
export const useAuth = () => useContext(Ctx);

export function AuthProvider({ children }) {
  const [user, setUser] = useState(() => { try { return JSON.parse(localStorage.getItem('urbex-user')); } catch { return null; } });
  const signIn = (u) => { localStorage.setItem('urbex-user', JSON.stringify(u)); setUser(u); };
  const signOut = () => {
    api.logout?.(); localStorage.removeItem('urbex-user'); localStorage.removeItem('urbex-token'); setUser(null); };
  const hasRole = (...roles) => roles.some((r) => !!user?.roles.includes(r));
  return <Ctx.Provider value={{ user, signIn, signOut, hasRole }}>{children}</Ctx.Provider>;
}
