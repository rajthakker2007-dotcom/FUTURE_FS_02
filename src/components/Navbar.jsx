// src/components/Navbar.jsx
import { useState } from "react";
import { Link, useLocation, useNavigate } from "react-router-dom";
import { signOut } from "firebase/auth";
import { auth } from "../firebase";

const NAV_LINKS = [
  { to: "/dashboard",    label: "Home",        icon: "🏠" },
  { to: "/matches",      label: "Matches",     icon: "⚡" },
  { to: "/my-bookings",  label: "My Bookings", icon: "📋" },
];

export default function Navbar({ user }) {
  const location  = useLocation();
  const navigate  = useNavigate();
  const [menuOpen,   setMenuOpen]   = useState(false);
  const [loggingOut, setLoggingOut] = useState(false);

  const handleLogout = async () => {
    setLoggingOut(true);
    await signOut(auth);
    navigate("/auth");
  };

  const initials = (user?.displayName || user?.email || "U")
    .split(" ").map(n => n[0]).join("").toUpperCase().slice(0, 2);

  return (
    <nav className="sticky top-0 z-50 w-full">
      <div className="glass border-b border-white/5 px-4 md:px-8">
        <div className="max-w-7xl mx-auto flex items-center justify-between h-16">

          {/* Logo */}
          <Link to="/dashboard" className="flex items-center gap-3 group">
            <div className="w-9 h-9 rounded-xl bg-gradient-to-br from-green-500 to-sky-400
                            flex items-center justify-center text-lg shadow-md shadow-green-500/20
                            group-hover:shadow-green-500/40 transition-all duration-300">
              🏟️
            </div>
            <span className="font-bold text-lg tracking-tight text-white"
                  style={{fontFamily:"'Syne',sans-serif"}}>
              Court<span className="gradient-text-green">Connect</span>
            </span>
          </Link>

          {/* Desktop nav */}
          <div className="hidden md:flex items-center gap-1">
            {NAV_LINKS.map(({ to, label, icon }) => {
              const active = location.pathname === to;
              return (
                <Link key={to} to={to}
                  className={`flex items-center gap-2 px-4 py-2 rounded-xl text-sm font-medium transition-all duration-200 ${
                    active ? "bg-white/10 text-white" : "text-slate-400 hover:text-white hover:bg-white/5"
                  }`}>
                  <span>{icon}</span>{label}
                </Link>
              );
            })}
          </div>

          {/* Right side */}
          <div className="hidden md:flex items-center gap-3">
            <Link to="/profile"
              className={`flex items-center gap-2 px-3 py-1.5 rounded-xl transition-all ${
                location.pathname === "/profile" ? "bg-white/10" : "hover:bg-white/5"
              }`}>
              <div className="w-8 h-8 rounded-full bg-gradient-to-br from-green-500 to-sky-500
                              flex items-center justify-center text-xs font-bold text-white">
                {initials}
              </div>
              <span className="text-sm text-slate-300 max-w-[110px] truncate">
                {user?.displayName || user?.email?.split("@")[0]}
              </span>
            </Link>
            <button onClick={handleLogout} disabled={loggingOut}
              className="flex items-center gap-2 px-4 py-2 rounded-xl text-sm font-medium
                         text-slate-400 hover:text-red-400 hover:bg-red-500/10
                         border border-transparent hover:border-red-500/20 transition-all disabled:opacity-50">
              {loggingOut
                ? <div className="w-4 h-4 border-2 border-slate-400/30 border-t-slate-400 rounded-full animate-spin"/>
                : "↩ Logout"}
            </button>
          </div>

          {/* Mobile hamburger */}
          <button
            className="md:hidden p-2 rounded-xl text-slate-400 hover:text-white hover:bg-white/10 transition-all text-lg"
            onClick={() => setMenuOpen(!menuOpen)}>
            {menuOpen ? "✕" : "☰"}
          </button>
        </div>
      </div>

      {/* Mobile menu */}
      {menuOpen && (
        <div className="md:hidden glass border-b border-white/5 px-4 pb-4">
          <div className="flex flex-col gap-1 pt-2">
            <Link to="/profile" onClick={() => setMenuOpen(false)}
              className="flex items-center gap-3 px-4 py-3 rounded-xl text-sm font-medium text-slate-400 hover:text-white hover:bg-white/5 transition-all">
              <div className="w-7 h-7 rounded-full bg-gradient-to-br from-green-500 to-sky-500
                              flex items-center justify-center text-xs font-bold text-white">
                {initials}
              </div>
              {user?.displayName || user?.email?.split("@")[0]}
            </Link>
            <div className="divider-gradient my-1" />
            {NAV_LINKS.map(({ to, label, icon }) => (
              <Link key={to} to={to} onClick={() => setMenuOpen(false)}
                className={`flex items-center gap-3 px-4 py-3 rounded-xl text-sm font-medium transition-all ${
                  location.pathname === to ? "bg-white/10 text-white" : "text-slate-400 hover:text-white hover:bg-white/5"
                }`}>
                <span>{icon}</span>{label}
              </Link>
            ))}
            <div className="divider-gradient my-1" />
            <button onClick={handleLogout}
              className="flex items-center gap-3 px-4 py-3 rounded-xl text-sm font-medium text-red-400 hover:bg-red-500/10 transition-all text-left">
              ↩ Logout
            </button>
          </div>
        </div>
      )}
    </nav>
  );
}

