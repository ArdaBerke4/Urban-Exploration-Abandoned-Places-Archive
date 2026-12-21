import { NavLink, Navigate, Route, Routes, useNavigate } from 'react-router-dom';
import { useAuth } from './auth';
import { isMock } from './api';
import Discover from './pages/Discover';
import PlaceDetail from './pages/PlaceDetail';
import PlaceNew from './pages/PlaceNew';
import Moderation from './pages/Moderation';
import Restoration from './pages/Restoration';
import Reports from './pages/Reports';
import Admin from './pages/Admin';
import Login from './pages/Login';

const PLACE_EDITORS = ['Explorer', 'Researcher', 'Moderator', 'Administrator'];
const RESTORATION_MANAGERS = ['Organization Representative', 'Administrator'];

export default function App() {
  const { user, signOut, hasRole } = useAuth();
  const nav = useNavigate();
  const guard = (roles, el) => (hasRole(...roles) ? el : <Navigate to="/login" replace />);
  return (
    <>
      <header>
        <strong>Urban Exploration Archive</strong>
        <nav>
          <NavLink to="/" end>Discover</NavLink>
          <NavLink to="/reports">Reports</NavLink>
          {hasRole(...PLACE_EDITORS) && <NavLink to="/places/new">Add place</NavLink>}
          {hasRole('Moderator', 'Administrator') && <NavLink to="/moderation">Moderation</NavLink>}
          {hasRole(...RESTORATION_MANAGERS) && <NavLink to="/restoration">Restoration</NavLink>}
          {hasRole('Administrator') && <NavLink to="/admin">Admin</NavLink>}
        </nav>
        <span>
          {isMock && <span className="badge">Sample data</span>}
          {user ? <>{user.username} <span className="muted">(ID {user.userId})</span> <button onClick={signOut}>Log out</button></> : <NavLink to="/login">Log in</NavLink>}
        </span>
      </header>
      <main>
        <Routes>
          <Route path="/" element={<Discover />} />
          <Route path="/places/new" element={guard(PLACE_EDITORS, <PlaceNew />)} />
          <Route path="/places/:id" element={<PlaceDetail />} />
          <Route path="/reports" element={<Reports />} />
          <Route path="/moderation" element={guard(['Moderator', 'Administrator'], <Moderation />)} />
          <Route path="/restoration" element={guard(RESTORATION_MANAGERS, <Restoration />)} />
          <Route path="/admin" element={guard(['Administrator'], <Admin />)} />
          <Route path="/login" element={<Login />} />
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </main>
      <button type="button" className="fab-discover"
        onClick={() => { nav('/'); window.scrollTo({ top: 0, behavior: 'smooth' }); }}>
        ← Discover more
      </button>
    </>
  );
}
