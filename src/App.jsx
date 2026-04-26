import { BrowserRouter, Routes, Route, Navigate } from "react-router-dom";
import { useEffect, useState } from "react";
import { onAuthStateChanged } from "firebase/auth";
import { auth } from "./firebase";

import Auth           from "./pages/Auth";
import Dashboard      from "./pages/Dashboard";
import BookCourt      from "./pages/BookCourt";
import Matches        from "./pages/Matches";
import MyBookings     from "./pages/MyBookings";
import Profile        from "./pages/Profile";
import ForgotPassword from "./pages/ForgotPassword";
import NotFound       from "./pages/NotFound";
import Navbar         from "./components/Navbar";

function BackgroundOrbs() {
  return (
    <>
      <div className="bg-orb bg-orb-1" />
      <div className="bg-orb bg-orb-2" />
      <div className="bg-orb bg-orb-3" />
    </>
  );
}

function PrivateRoute({ user, children }) {
  if (!user) return <Navigate to="/auth" replace />;
  return children;
}

export default function App() {
  const [user, setUser] = useState(undefined);

  useEffect(() => {
    const unsub = onAuthStateChanged(auth, (u) => setUser(u));
    return unsub;
  }, []);

  if (user === undefined) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-[#0f172a]">
        <BackgroundOrbs />
        <div className="relative z-10 flex flex-col items-center gap-4">
          <div className="w-14 h-14 rounded-2xl bg-gradient-to-br from-green-500 to-sky-400 flex items-center justify-center text-3xl animate-pulse shadow-lg shadow-green-500/20">
            🏟️
          </div>
          <p className="text-slate-400 text-sm tracking-widest uppercase font-medium">Loading CourtConnect...</p>
        </div>
      </div>
    );
  }

  return (
    <BrowserRouter>
      <BackgroundOrbs />
      <div className="relative z-10 min-h-screen">
        {user && <Navbar user={user} />}
        <Routes>
          <Route path="/auth"            element={user ? <Navigate to="/dashboard" replace /> : <Auth />} />
          <Route path="/forgot-password" element={<ForgotPassword />} />
          <Route path="/dashboard"       element={<PrivateRoute user={user}><Dashboard user={user} /></PrivateRoute>} />
          <Route path="/book/:sport"     element={<PrivateRoute user={user}><BookCourt user={user} /></PrivateRoute>} />
          <Route path="/matches"         element={<PrivateRoute user={user}><Matches user={user} /></PrivateRoute>} />
          <Route path="/my-bookings"     element={<PrivateRoute user={user}><MyBookings user={user} /></PrivateRoute>} />
          <Route path="/profile"         element={<PrivateRoute user={user}><Profile user={user} /></PrivateRoute>} />
          <Route path="/"                element={<Navigate to={user ? "/dashboard" : "/auth"} replace />} />
          <Route path="*"                element={<NotFound />} />
        </Routes>
      </div>
    </BrowserRouter>
  );
}
