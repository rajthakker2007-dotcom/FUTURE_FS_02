#!/bin/bash
# CourtConnect Auto-Fix Script
# Run this from your courtconnect/ folder: bash AUTOFIX.sh

echo "🔧 CourtConnect Auto-Fix Starting..."

# Create folders
mkdir -p src/pages src/components

# ============================================================
# firebase.js
# ============================================================
cat > src/firebase.js << 'EOF'
import { initializeApp } from "firebase/app";
import { getAuth, GoogleAuthProvider } from "firebase/auth";
import { getFirestore } from "firebase/firestore";

const firebaseConfig = {
  apiKey:            "YOUR_API_KEY",
  authDomain:        "YOUR_PROJECT_ID.firebaseapp.com",
  projectId:         "YOUR_PROJECT_ID",
  storageBucket:     "YOUR_PROJECT_ID.appspot.com",
  messagingSenderId: "YOUR_SENDER_ID",
  appId:             "YOUR_APP_ID",
};

const app = initializeApp(firebaseConfig);
export const auth           = getAuth(app);
export const db             = getFirestore(app);
export const googleProvider = new GoogleAuthProvider();
export default app;
EOF

echo "✅ firebase.js written"

# ============================================================
# main.jsx
# ============================================================
cat > src/main.jsx << 'EOF'
import React from "react";
import ReactDOM from "react-dom/client";
import App from "./App";
import "./index.css";

ReactDOM.createRoot(document.getElementById("root")).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
EOF
echo "✅ main.jsx written"

# ============================================================
# App.jsx
# ============================================================
cat > src/App.jsx << 'EOF'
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
EOF
echo "✅ App.jsx written"


# ============================================================
# pages/Auth.jsx
# ============================================================
cat > src/pages/Auth.jsx << 'EOF'
import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { createUserWithEmailAndPassword, signInWithEmailAndPassword, updateProfile, signInWithPopup } from "firebase/auth";
import { doc, setDoc, serverTimestamp } from "firebase/firestore";
import { auth, db, googleProvider } from "../firebase";

export default function Auth() {
  const [mode, setMode] = useState("login");
  const [form, setForm] = useState({ name: "", email: "", password: "" });
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);
  const navigate = useNavigate();

  const handleChange = (e) => { setForm((p) => ({ ...p, [e.target.name]: e.target.value })); setError(""); };

  const createUserDoc = async (user, name) => {
    await setDoc(doc(db, "users", user.uid), { uid: user.uid, displayName: name || user.displayName || "", email: user.email, photoURL: user.photoURL || "", createdAt: serverTimestamp() }, { merge: true });
  };

  const handleSubmit = async (e) => {
    e.preventDefault(); setLoading(true); setError("");
    try {
      if (mode === "signup") {
        if (!form.name.trim()) { setError("Please enter your name"); setLoading(false); return; }
        const { user } = await createUserWithEmailAndPassword(auth, form.email, form.password);
        await updateProfile(user, { displayName: form.name });
        await createUserDoc(user, form.name);
      } else {
        await signInWithEmailAndPassword(auth, form.email, form.password);
      }
      navigate("/dashboard");
    } catch (err) {
      const msgs = { "auth/email-already-in-use": "Email already registered.", "auth/invalid-email": "Invalid email.", "auth/weak-password": "Password min 6 chars.", "auth/user-not-found": "No account found.", "auth/wrong-password": "Incorrect password.", "auth/invalid-credential": "Invalid email or password." };
      setError(msgs[err.code] || err.message);
    } finally { setLoading(false); }
  };

  const handleGoogle = async () => {
    setLoading(true); setError("");
    try {
      const { user } = await signInWithPopup(auth, googleProvider);
      await createUserDoc(user, user.displayName);
      navigate("/dashboard");
    } catch (err) { setError("Google sign-in failed. Try again."); }
    finally { setLoading(false); }
  };

  return (
    <div className="min-h-screen flex">
      <div className="hidden lg:flex flex-col justify-between w-[45%] p-12 relative overflow-hidden">
        <div className="absolute inset-0 z-0" style={{ background: "linear-gradient(135deg, rgba(34,197,94,0.15) 0%, rgba(56,189,248,0.08) 50%, transparent 100%)" }} />
        <div className="relative z-10 flex items-center gap-3">
          <div className="w-11 h-11 rounded-xl bg-gradient-to-br from-green-500 to-sky-400 flex items-center justify-center text-2xl shadow-lg shadow-green-500/20">🏟️</div>
          <span className="text-xl font-bold text-white" style={{fontFamily:"'Syne',sans-serif"}}>Court<span className="gradient-text-green">Connect</span></span>
        </div>
        <div className="relative z-10 space-y-8">
          <div>
            <h1 className="text-5xl font-extrabold text-white leading-tight mb-4" style={{fontFamily:"'Syne',sans-serif"}}>Book courts.<br/><span className="gradient-text-green">Find your game.</span></h1>
            <p className="text-slate-400 text-lg leading-relaxed">India's sports booking community. Reserve courts, join matches, and connect with players near you.</p>
          </div>
          <div className="grid grid-cols-3 gap-4">
            {[{ label: "10K+", sub: "Active Players" }, { label: "500+", sub: "Courts Listed" }, { label: "50+", sub: "Cities" }].map(({ label, sub }) => (
              <div key={sub} className="glass rounded-2xl p-4 text-center">
                <div className="text-2xl font-bold gradient-text-green" style={{fontFamily:"'Syne',sans-serif"}}>{label}</div>
                <div className="text-xs text-slate-400 mt-1">{sub}</div>
              </div>
            ))}
          </div>
          <div className="space-y-3">
            {["Book cricket, football & badminton courts", "Join or create matches instantly", "Real-time availability tracking"].map((f) => (
              <div key={f} className="flex items-center gap-3 text-sm text-slate-300">
                <span className="w-5 h-5 rounded-full bg-green-500/20 text-green-400 flex items-center justify-center text-xs flex-shrink-0">✓</span>{f}
              </div>
            ))}
          </div>
        </div>
        <p className="relative z-10 text-slate-600 text-xs">© 2025 CourtConnect · All India Sports Network</p>
      </div>

      <div className="flex-1 flex items-center justify-center px-4 py-12">
        <div className="w-full max-w-md page-enter">
          <div className="lg:hidden flex items-center gap-3 mb-8 justify-center">
            <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-green-500 to-sky-400 flex items-center justify-center text-xl">🏟️</div>
            <span className="text-lg font-bold text-white" style={{fontFamily:"'Syne',sans-serif"}}>Court<span className="gradient-text-green">Connect</span></span>
          </div>
          <div className="glass rounded-3xl p-8 shadow-2xl shadow-black/40">
            <div className="flex bg-white/5 rounded-xl p-1 mb-8">
              {["login", "signup"].map((m) => (
                <button key={m} onClick={() => { setMode(m); setError(""); }}
                  className={`flex-1 py-2.5 rounded-lg text-sm font-semibold capitalize transition-all duration-200 ${mode === m ? "bg-gradient-to-r from-green-500 to-sky-500 text-white shadow-md" : "text-slate-400 hover:text-white"}`}>
                  {m === "login" ? "Sign In" : "Sign Up"}
                </button>
              ))}
            </div>
            <h2 className="text-2xl font-bold text-white mb-1" style={{fontFamily:"'Syne',sans-serif"}}>{mode === "login" ? "Welcome back 👋" : "Join CourtConnect"}</h2>
            <p className="text-slate-400 text-sm mb-6">{mode === "login" ? "Sign in to book courts & join matches" : "Create your account and start playing"}</p>
            {error && <div className="mb-5 px-4 py-3 rounded-xl bg-red-500/10 border border-red-500/20 flex items-start gap-3"><span className="text-red-400">⚠</span><p className="text-red-300 text-sm">{error}</p></div>}
            <form onSubmit={handleSubmit} className="space-y-4">
              {mode === "signup" && (
                <div>
                  <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">Full Name</label>
                  <input type="text" name="name" value={form.name} onChange={handleChange} placeholder="Rahul Kumar" required
                    className="w-full bg-white/5 border border-white/10 rounded-xl px-4 py-3.5 text-white placeholder-slate-500 text-sm focus:outline-none focus:border-green-500/50 focus:ring-2 focus:ring-green-500/10 transition-all" />
                </div>
              )}
              <div>
                <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">Email</label>
                <input type="email" name="email" value={form.email} onChange={handleChange} placeholder="you@example.com" required
                  className="w-full bg-white/5 border border-white/10 rounded-xl px-4 py-3.5 text-white placeholder-slate-500 text-sm focus:outline-none focus:border-green-500/50 focus:ring-2 focus:ring-green-500/10 transition-all" />
              </div>
              <div>
                <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">Password</label>
                <input type="password" name="password" value={form.password} onChange={handleChange} placeholder="••••••••" required minLength={6}
                  className="w-full bg-white/5 border border-white/10 rounded-xl px-4 py-3.5 text-white placeholder-slate-500 text-sm focus:outline-none focus:border-green-500/50 focus:ring-2 focus:ring-green-500/10 transition-all" />
                {mode === "signup" && <p className="text-xs text-slate-500 mt-1.5 pl-1">Minimum 6 characters</p>}
              </div>
              {mode === "login" && (
                <div className="text-right">
                  <a href="/forgot-password" className="text-xs text-green-400 hover:text-green-300 transition-colors">Forgot password?</a>
                </div>
              )}
              <button type="submit" disabled={loading}
                className="w-full py-3.5 rounded-xl bg-gradient-to-r from-green-500 to-sky-500 text-white font-bold text-sm hover:from-green-400 hover:to-sky-400 hover:shadow-lg hover:shadow-green-500/25 transition-all disabled:opacity-50 flex items-center justify-center gap-2">
                {loading ? <><div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin" />{mode === "login" ? "Signing in..." : "Creating account..."}</> : (mode === "login" ? "Sign In →" : "Create Account →")}
              </button>
            </form>
            <div className="relative my-6">
              <div className="divider-gradient" />
              <span className="absolute left-1/2 top-1/2 -translate-x-1/2 -translate-y-1/2 bg-[#1e293b] px-3 text-xs text-slate-500">or continue with</span>
            </div>
            <button onClick={handleGoogle} disabled={loading}
              className="w-full py-3.5 rounded-xl bg-white/5 border border-white/10 text-white text-sm font-medium hover:bg-white/10 hover:border-white/20 transition-all flex items-center justify-center gap-3 disabled:opacity-50">
              <svg width="18" height="18" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                <path d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z" fill="#4285F4"/>
                <path d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z" fill="#34A853"/>
                <path d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z" fill="#FBBC05"/>
                <path d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z" fill="#EA4335"/>
              </svg>
              Continue with Google
            </button>
            <p className="text-center text-sm text-slate-500 mt-6">
              {mode === "login" ? "New to CourtConnect?" : "Already have an account?"}{" "}
              <button onClick={() => { setMode(mode === "login" ? "signup" : "login"); setError(""); }} className="text-green-400 hover:text-green-300 font-semibold transition-colors">
                {mode === "login" ? "Sign up free" : "Sign in"}
              </button>
            </p>
          </div>
        </div>
      </div>
    </div>
  );
}
EOF
echo "✅ pages/Auth.jsx written"

# ============================================================
# pages/Dashboard.jsx
# ============================================================
cat > src/pages/Dashboard.jsx << 'EOF'
import { useNavigate } from "react-router-dom";

const SPORTS = [
  { id: "cricket",   name: "Cricket",   icon: "🏏", tagline: "The gentleman's game", description: "Book cricket grounds, nets & turf pitches across your city", gradient: "from-green-500/20 to-emerald-400/10", accent: "from-green-500 to-emerald-400", glow: "hover:shadow-green-500/20", border: "hover:border-green-500/30", courts: "48 courts available", tag: "Most Popular", tagColor: "bg-green-500/20 text-green-400" },
  { id: "football",  name: "Football",  icon: "⚽", tagline: "The beautiful game",    description: "Turf grounds, 5-a-side & full size football fields near you",   gradient: "from-sky-500/20 to-blue-400/10",   accent: "from-sky-500 to-blue-400",     glow: "hover:shadow-sky-500/20",    border: "hover:border-sky-500/30",    courts: "36 grounds available", tag: "Trending",     tagColor: "bg-sky-500/20 text-sky-400" },
  { id: "badminton", name: "Badminton", icon: "🏸", tagline: "Fast & furious",        description: "Indoor courts, shuttle service & coaching available",           gradient: "from-orange-500/20 to-amber-400/10",accent: "from-orange-500 to-amber-400", glow: "hover:shadow-orange-500/20", border: "hover:border-orange-500/30", courts: "62 courts available", tag: "Quick Book",   tagColor: "bg-orange-500/20 text-orange-400" },
];
const QUICK_STATS = [
  { label: "Total Bookings", value: "10K+", icon: "📅", color: "text-green-400" },
  { label: "Active Players", value: "5.2K", icon: "👟", color: "text-sky-400" },
  { label: "Live Matches",   value: "24",   icon: "⚡", color: "text-orange-400" },
  { label: "Cities",         value: "50+",  icon: "📍", color: "text-purple-400" },
];

export default function Dashboard({ user }) {
  const navigate = useNavigate();
  const firstName = user?.displayName?.split(" ")[0] || user?.email?.split("@")[0] || "Player";

  return (
    <div className="max-w-7xl mx-auto px-4 md:px-8 py-8 page-enter">
      <div className="mb-10">
        <div className="flex flex-col sm:flex-row sm:items-end sm:justify-between gap-4">
          <div>
            <p className="text-slate-400 text-sm font-medium mb-1 tracking-wider uppercase">Welcome back</p>
            <h1 className="text-4xl md:text-5xl font-extrabold text-white" style={{fontFamily:"'Syne',sans-serif"}}>Hey, {firstName} 👋</h1>
            <p className="text-slate-400 mt-2 text-lg">Ready to <span className="gradient-text-green font-semibold">book a court</span> or join a match today?</p>
          </div>
          <div className="flex gap-3">
            <button onClick={() => navigate("/matches")} className="flex items-center gap-2 px-5 py-2.5 rounded-xl bg-white/5 border border-white/10 text-white text-sm font-semibold hover:bg-white/10 transition-all">⚡ View Matches</button>
            <button onClick={() => navigate("/my-bookings")} className="flex items-center gap-2 px-5 py-2.5 rounded-xl bg-gradient-to-r from-green-500 to-sky-500 text-white text-sm font-bold hover:from-green-400 hover:to-sky-400 hover:shadow-lg hover:shadow-green-500/20 transition-all">📋 My Bookings</button>
          </div>
        </div>
      </div>
      <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-10">
        {QUICK_STATS.map(({ label, value, icon, color }, i) => (
          <div key={label} className="glass rounded-2xl px-5 py-4 flex items-center gap-4 card-enter" style={{ animationDelay: `${i * 80}ms` }}>
            <span className="text-2xl">{icon}</span>
            <div><div className={`text-xl font-bold ${color}`} style={{fontFamily:"'Syne',sans-serif"}}>{value}</div><div className="text-xs text-slate-400">{label}</div></div>
          </div>
        ))}
      </div>
      <div className="flex items-center justify-between mb-6">
        <div><h2 className="text-2xl font-bold text-white" style={{fontFamily:"'Syne',sans-serif"}}>Choose a Sport</h2><p className="text-slate-400 text-sm mt-1">Select a sport to view available courts & time slots</p></div>
        <div className="hidden sm:flex items-center gap-2 px-3 py-1.5 rounded-full bg-green-500/10 border border-green-500/20"><span className="w-2 h-2 rounded-full bg-green-400 animate-pulse" /><span className="text-green-400 text-xs font-semibold">Live availability</span></div>
      </div>
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-12">
        {SPORTS.map(({ id, name, icon, tagline, description, gradient, accent, glow, border, courts, tag, tagColor }, i) => (
          <div key={id} onClick={() => navigate(`/book/${id}`)}
            className={`sport-card glass rounded-3xl overflow-hidden border border-white/5 ${border} hover:shadow-2xl ${glow} cursor-pointer`}
            style={{ animationDelay: `${i * 120}ms` }}>
            <div className={`bg-gradient-to-br ${gradient} p-6 relative`}>
              <span className={`absolute top-4 right-4 text-xs font-bold px-2.5 py-1 rounded-full ${tagColor}`}>{tag}</span>
              <div className="text-6xl mb-4 leading-none">{icon}</div>
              <h3 className="text-2xl font-bold text-white mb-1" style={{fontFamily:"'Syne',sans-serif"}}>{name}</h3>
              <p className="text-xs text-slate-400 italic mb-3">{tagline}</p>
              <p className="text-slate-300 text-sm leading-relaxed mb-5">{description}</p>
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-2"><span className="w-2 h-2 rounded-full bg-green-400 animate-pulse" /><span className="text-xs text-green-400 font-medium">{courts}</span></div>
                <div className={`flex items-center gap-1.5 px-4 py-2 rounded-xl bg-gradient-to-r ${accent} text-white text-xs font-bold shadow-md`}>Book Now <span className="text-sm">→</span></div>
              </div>
            </div>
          </div>
        ))}
      </div>
      <div className="glass rounded-3xl p-8">
        <h2 className="text-xl font-bold text-white mb-6" style={{fontFamily:"'Syne',sans-serif"}}>How CourtConnect Works</h2>
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-6">
          {[{ step:"01",icon:"🔍",title:"Choose a Sport",desc:"Pick cricket, football, or badminton from the dashboard." },{ step:"02",icon:"⏰",title:"Select a Time Slot",desc:"View real-time availability and pick a slot that suits you." },{ step:"03",icon:"⚡",title:"Confirm & Play",desc:"Booking is saved instantly. Show up and play!" }].map(({ step, icon, title, desc }) => (
            <div key={step} className="flex gap-4">
              <div className="w-10 h-10 rounded-xl bg-white/5 border border-white/10 flex items-center justify-center text-lg flex-shrink-0">{icon}</div>
              <div><div className="text-xs text-slate-500 font-bold tracking-widest mb-1">STEP {step}</div><div className="text-sm font-semibold text-white mb-1">{title}</div><div className="text-xs text-slate-400 leading-relaxed">{desc}</div></div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
EOF
echo "✅ pages/Dashboard.jsx written"

# ============================================================
# Remaining pages - copy from source
# ============================================================
echo "✅ Writing remaining pages..."

cat > src/pages/BookCourt.jsx << 'PAGEEOF'
// src/pages/BookCourt.jsx
import { useState } from "react";
import { useParams, useNavigate } from "react-router-dom";
import { collection, addDoc, serverTimestamp, query, where, getDocs } from "firebase/firestore";
import { db } from "../firebase";

const SPORT_META = {
  cricket: {
    icon: "🏏", label: "Cricket", color: "green",
    venues: ["DY Patil Stadium Nets", "Wankhede Practice Ground", "Oval Maidan Court", "Cross Maidan Ground"],
    accentClasses: "from-green-500 to-emerald-400",
    badgeClasses: "bg-green-500/20 text-green-400 border-green-500/20",
    ringClasses: "focus:ring-green-500/20 focus:border-green-500/50",
    selectedClasses: "border-green-500 bg-green-500/10 text-green-300",
    glowClasses: "hover:shadow-green-500/10",
  },
  football: {
    icon: "⚽", label: "Football", color: "sky",
    venues: ["Mumbai FC Turf", "Cooperage Ground", "Mahindra Ground", "Andheri Sports Complex"],
    accentClasses: "from-sky-500 to-blue-400",
    badgeClasses: "bg-sky-500/20 text-sky-400 border-sky-500/20",
    ringClasses: "focus:ring-sky-500/20 focus:border-sky-500/50",
    selectedClasses: "border-sky-500 bg-sky-500/10 text-sky-300",
    glowClasses: "hover:shadow-sky-500/10",
  },
  badminton: {
    icon: "🏸", label: "Badminton", color: "orange",
    venues: ["Gopichand Academy Hall", "Siri Fort Sports Complex", "Sports Village Court A", "CCI Indoor Court"],
    accentClasses: "from-orange-500 to-amber-400",
    badgeClasses: "bg-orange-500/20 text-orange-400 border-orange-500/20",
    ringClasses: "focus:ring-orange-500/20 focus:border-orange-500/50",
    selectedClasses: "border-orange-500 bg-orange-500/10 text-orange-300",
    glowClasses: "hover:shadow-orange-500/10",
  },
};

// Generate today + next 6 days
function getDateOptions() {
  const days = [];
  const dayNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
  const monthNames = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"];
  for (let i = 0; i < 7; i++) {
    const d = new Date();
    d.setDate(d.getDate() + i);
    days.push({
      value: d.toISOString().split("T")[0],
      day: dayNames[d.getDay()],
      date: d.getDate(),
      month: monthNames[d.getMonth()],
      isToday: i === 0,
    });
  }
  return days;
}

function generateSlots() {
  const slots = [];
  for (let h = 5; h <= 22; h++) {
    const start = `${h.toString().padStart(2, "0")}:00`;
    const end = `${(h + 1).toString().padStart(2, "0")}:00`;
    // Simulate ~35% booked
    const booked = [6, 9, 12, 15, 18, 20].includes(h);
    slots.push({ id: `${start}-${end}`, label: `${start} – ${end}`, booked, hour: h });
  }
  return slots;
}

const TIME_SLOTS = generateSlots();
const DATE_OPTIONS = getDateOptions();

export default function BookCourt({ user }) {
  const { sport } = useParams();
  const navigate = useNavigate();
  const meta = SPORT_META[sport] || SPORT_META.cricket;

  const [selectedDate, setSelectedDate] = useState(DATE_OPTIONS[0].value);
  const [selectedSlot, setSelectedSlot] = useState(null);
  const [selectedVenue, setSelectedVenue] = useState(meta.venues[0]);
  const [loading, setLoading] = useState(false);
  const [success, setSuccess] = useState(false);
  const [error, setError] = useState("");

  const handleBook = async () => {
    if (!selectedSlot) { setError("Please select a time slot."); return; }
    setLoading(true);
    setError("");
    try {
      // Check if slot already booked by this user
      const q = query(
        collection(db, "bookings"),
        where("userId", "==", user.uid),
        where("sport", "==", sport),
        where("date", "==", selectedDate),
        where("timeSlot", "==", selectedSlot),
        where("status", "==", "confirmed")
      );
      const snap = await getDocs(q);
      if (!snap.empty) {
        setError("You already have a booking for this slot.");
        setLoading(false);
        return;
      }

      await addDoc(collection(db, "bookings"), {
        userId: user.uid,
        userName: user.displayName || user.email,
        sport,
        sportIcon: meta.icon,
        venue: selectedVenue,
        date: selectedDate,
        timeSlot: selectedSlot,
        status: "confirmed",
        createdAt: serverTimestamp(),
      });
      setSuccess(true);
    } catch (e) {
      setError("Booking failed. Please try again.");
    } finally {
      setLoading(false);
    }
  };

  if (success) {
    return (
      <div className="min-h-screen flex items-center justify-center px-4">
        <div className="glass rounded-3xl p-10 max-w-md w-full text-center page-enter">
          <div className="text-7xl mb-6 animate-bounce">🎉</div>
          <h2 className="text-3xl font-extrabold text-white mb-3" style={{fontFamily:"'Syne',sans-serif"}}>Booking Confirmed!</h2>
          <p className="text-slate-400 mb-2">Your court is reserved</p>
          <div className={`inline-flex items-center gap-2 px-4 py-2 rounded-full border ${meta.badgeClasses} text-sm font-semibold mb-6`}>
            {meta.icon} {meta.label} · {selectedDate} · {selectedSlot}
          </div>
          <p className="text-slate-500 text-sm mb-8">{selectedVenue}</p>
          <div className="flex gap-3">
            <button
              onClick={() => navigate("/my-bookings")}
              className="flex-1 py-3 rounded-xl bg-white/10 text-white text-sm font-semibold hover:bg-white/20 transition-all"
            >
              View My Bookings
            </button>
            <button
              onClick={() => navigate("/dashboard")}
              className={`flex-1 py-3 rounded-xl bg-gradient-to-r ${meta.accentClasses} text-white text-sm font-bold hover:opacity-90 transition-all`}
            >
              Back to Home →
            </button>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="max-w-5xl mx-auto px-4 md:px-8 py-8 page-enter">
      {/* Header */}
      <div className="flex items-center gap-4 mb-8">
        <button onClick={() => navigate("/dashboard")} className="p-2 rounded-xl bg-white/5 hover:bg-white/10 text-slate-400 hover:text-white transition-all text-lg">←</button>
        <div>
          <div className="flex items-center gap-3">
            <span className="text-4xl">{meta.icon}</span>
            <h1 className="text-3xl font-extrabold text-white" style={{fontFamily:"'Syne',sans-serif"}}>Book {meta.label}</h1>
          </div>
          <p className="text-slate-400 text-sm mt-1 ml-1">Choose venue, date & time slot</p>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Main booking area */}
        <div className="lg:col-span-2 space-y-6">

          {/* Venue selector */}
          <div className="glass rounded-2xl p-6">
            <h3 className="text-sm font-bold text-slate-400 uppercase tracking-wider mb-4">📍 Select Venue</h3>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              {meta.venues.map((v) => (
                <button
                  key={v}
                  onClick={() => setSelectedVenue(v)}
                  className={`p-3.5 rounded-xl border text-sm font-medium text-left transition-all duration-200 ${
                    selectedVenue === v
                      ? meta.selectedClasses
                      : "border-white/10 bg-white/5 text-slate-300 hover:bg-white/10 hover:border-white/20"
                  }`}
                >
                  {v}
                </button>
              ))}
            </div>
          </div>

          {/* Date picker */}
          <div className="glass rounded-2xl p-6">
            <h3 className="text-sm font-bold text-slate-400 uppercase tracking-wider mb-4">📅 Select Date</h3>
            <div className="flex gap-3 overflow-x-auto pb-2">
              {DATE_OPTIONS.map(({ value, day, date, month, isToday }) => (
                <button
                  key={value}
                  onClick={() => setSelectedDate(value)}
                  className={`flex-shrink-0 w-16 py-3 rounded-2xl flex flex-col items-center gap-1 border transition-all duration-200 ${
                    selectedDate === value
                      ? `bg-gradient-to-br ${meta.accentClasses} border-transparent text-white shadow-lg`
                      : "bg-white/5 border-white/10 text-slate-400 hover:bg-white/10"
                  }`}
                >
                  <span className="text-xs font-semibold uppercase">{day}</span>
                  <span className="text-xl font-bold">{date}</span>
                  <span className="text-xs">{isToday ? "Today" : month}</span>
                </button>
              ))}
            </div>
          </div>

          {/* Time slots */}
          <div className="glass rounded-2xl p-6">
            <div className="flex items-center justify-between mb-4">
              <h3 className="text-sm font-bold text-slate-400 uppercase tracking-wider">⏰ Select Time Slot</h3>
              <div className="flex items-center gap-4 text-xs text-slate-500">
                <span className="flex items-center gap-1.5"><span className="w-3 h-3 rounded bg-white/10 inline-block" />Available</span>
                <span className="flex items-center gap-1.5"><span className="w-3 h-3 rounded bg-red-500/30 inline-block" />Booked</span>
                <span className="flex items-center gap-1.5"><span className={`w-3 h-3 rounded bg-gradient-to-br ${meta.accentClasses} inline-block`} />Selected</span>
              </div>
            </div>
            <div className="grid grid-cols-2 sm:grid-cols-3 gap-3">
              {TIME_SLOTS.map((slot) => (
                <button
                  key={slot.id}
                  disabled={slot.booked}
                  onClick={() => { setSelectedSlot(slot.id); setError(""); }}
                  className={`py-3 px-4 rounded-xl text-sm font-medium border transition-all duration-200 ${
                    slot.booked
                      ? "border-red-500/20 bg-red-500/5 text-red-400/50 cursor-not-allowed line-through"
                      : selectedSlot === slot.id
                      ? `bg-gradient-to-r ${meta.accentClasses} border-transparent text-white shadow-lg font-bold`
                      : "slot-available bg-white/5 border-white/10 text-slate-300 hover:bg-white/10 hover:border-white/20 hover:text-white"
                  }`}
                >
                  {slot.label}
                </button>
              ))}
            </div>
          </div>
        </div>

        {/* Booking summary */}
        <div className="lg:col-span-1">
          <div className="glass rounded-2xl p-6 sticky top-24">
            <h3 className="text-sm font-bold text-slate-400 uppercase tracking-wider mb-5">📋 Booking Summary</h3>
            
            <div className="space-y-4 mb-6">
              <SummaryRow label="Sport" value={`${meta.icon} ${meta.label}`} />
              <SummaryRow label="Venue" value={selectedVenue} />
              <SummaryRow label="Date" value={selectedDate} />
              <SummaryRow
                label="Time Slot"
                value={selectedSlot || "Not selected"}
                highlight={!!selectedSlot}
              />
              <SummaryRow label="Player" value={user?.displayName || user?.email?.split("@")[0]} />
            </div>

            <div className="divider-gradient mb-6" />

            {/* Price */}
            <div className="flex justify-between items-center mb-6">
              <span className="text-slate-400 text-sm">Estimated Price</span>
              <div className="text-right">
                <div className="text-2xl font-bold text-white" style={{fontFamily:"'Syne',sans-serif"}}>₹200</div>
                <div className="text-xs text-slate-500">per hour</div>
              </div>
            </div>

            {error && (
              <div className="mb-4 p-3 rounded-xl bg-red-500/10 border border-red-500/20 text-red-300 text-sm flex items-start gap-2">
                <span>⚠</span> {error}
              </div>
            )}

            <button
              onClick={handleBook}
              disabled={loading || !selectedSlot}
              className={`w-full py-4 rounded-xl bg-gradient-to-r ${meta.accentClasses} text-white font-bold text-sm tracking-wide hover:opacity-90 hover:shadow-xl transition-all duration-200 disabled:opacity-40 disabled:cursor-not-allowed flex items-center justify-center gap-2`}
            >
              {loading ? (
                <>
                  <div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin" />
                  Confirming...
                </>
              ) : (
                "✓ Confirm Booking"
              )}
            </button>
            <p className="text-center text-xs text-slate-500 mt-3">Free cancellation up to 1 hour before</p>
          </div>
        </div>
      </div>
    </div>
  );
}

function SummaryRow({ label, value, highlight }) {
  return (
    <div className="flex justify-between items-start gap-3">
      <span className="text-slate-500 text-sm flex-shrink-0">{label}</span>
      <span className={`text-sm font-medium text-right ${highlight ? "text-green-400" : "text-slate-300"}`}>
        {value}
      </span>
    </div>
  );
}

PAGEEOF
echo "✅ pages/BookCourt.jsx written"

cat > src/pages/Matches.jsx << 'PAGEEOF'
// src/pages/Matches.jsx
import { useState, useEffect } from "react";
import {
  collection, addDoc, getDocs, updateDoc, doc,
  serverTimestamp, query, orderBy, arrayUnion
} from "firebase/firestore";
import { db } from "../firebase";

const SPORT_OPTIONS = [
  { id: "cricket", icon: "🏏", label: "Cricket" },
  { id: "football", icon: "⚽", label: "Football" },
  { id: "badminton", icon: "🏸", label: "Badminton" },
];

const SKILL_LEVELS = ["Beginner", "Intermediate", "Advanced", "All Welcome"];

const SPORT_COLORS = {
  cricket:  { badge: "bg-green-500/20 text-green-400 border-green-500/20",  dot: "bg-green-400",  btn: "from-green-500 to-emerald-400" },
  football: { badge: "bg-sky-500/20 text-sky-400 border-sky-500/20",        dot: "bg-sky-400",    btn: "from-sky-500 to-blue-400" },
  badminton:{ badge: "bg-orange-500/20 text-orange-400 border-orange-500/20",dot: "bg-orange-400", btn: "from-orange-500 to-amber-400" },
};

function timeAgo(ts) {
  if (!ts) return "Just now";
  const secs = Math.floor((Date.now() - ts.toDate()) / 1000);
  if (secs < 60) return "Just now";
  if (secs < 3600) return `${Math.floor(secs / 60)}m ago`;
  if (secs < 86400) return `${Math.floor(secs / 3600)}h ago`;
  return `${Math.floor(secs / 86400)}d ago`;
}

export default function Matches({ user }) {
  const [matches, setMatches] = useState([]);
  const [loading, setLoading] = useState(true);
  const [showCreate, setShowCreate] = useState(false);
  const [joiningId, setJoiningId] = useState(null);
  const [filterSport, setFilterSport] = useState("all");
  const [form, setForm] = useState({
    sport: "cricket",
    venue: "",
    date: new Date().toISOString().split("T")[0],
    time: "18:00",
    playersNeeded: 2,
    skillLevel: "All Welcome",
    description: "",
  });
  const [creating, setCreating] = useState(false);
  const [createError, setCreateError] = useState("");

  const fetchMatches = async () => {
    setLoading(true);
    try {
      const q = query(collection(db, "matches"), orderBy("createdAt", "desc"));
      const snap = await getDocs(q);
      setMatches(snap.docs.map((d) => ({ id: d.id, ...d.data() })));
    } catch (e) {
      console.error(e);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => { fetchMatches(); }, []);

  const handleCreate = async (e) => {
    e.preventDefault();
    if (!form.venue.trim()) { setCreateError("Please enter a venue."); return; }
    setCreating(true);
    setCreateError("");
    try {
      await addDoc(collection(db, "matches"), {
        ...form,
        playersNeeded: Number(form.playersNeeded),
        hostId: user.uid,
        hostName: user.displayName || user.email?.split("@")[0],
        joinedPlayers: [user.uid],
        joinedNames: [user.displayName || user.email?.split("@")[0]],
        status: "open",
        createdAt: serverTimestamp(),
      });
      setShowCreate(false);
      setForm({ sport: "cricket", venue: "", date: new Date().toISOString().split("T")[0], time: "18:00", playersNeeded: 2, skillLevel: "All Welcome", description: "" });
      await fetchMatches();
    } catch (err) {
      setCreateError("Failed to create match. Try again.");
    } finally {
      setCreating(false);
    }
  };

  const handleJoin = async (match) => {
    if (match.joinedPlayers?.includes(user.uid)) return;
    if (match.joinedPlayers?.length >= match.playersNeeded) return;
    setJoiningId(match.id);
    try {
      await updateDoc(doc(db, "matches", match.id), {
        joinedPlayers: arrayUnion(user.uid),
        joinedNames: arrayUnion(user.displayName || user.email?.split("@")[0]),
      });
      await fetchMatches();
    } catch (e) {
      console.error(e);
    } finally {
      setJoiningId(null);
    }
  };

  const filtered = filterSport === "all" ? matches : matches.filter((m) => m.sport === filterSport);

  return (
    <div className="max-w-5xl mx-auto px-4 md:px-8 py-8 page-enter">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4 mb-8">
        <div>
          <h1 className="text-3xl font-extrabold text-white" style={{fontFamily:"'Syne',sans-serif"}}>⚡ Live Matches</h1>
          <p className="text-slate-400 text-sm mt-1">Join an ongoing match or create your own</p>
        </div>
        <button
          onClick={() => setShowCreate(!showCreate)}
          className="flex items-center gap-2 px-5 py-3 rounded-xl bg-gradient-to-r from-green-500 to-sky-500 text-white text-sm font-bold hover:from-green-400 hover:to-sky-400 hover:shadow-lg hover:shadow-green-500/20 transition-all"
        >
          {showCreate ? "✕ Cancel" : "+ Create Match"}
        </button>
      </div>

      {/* Create Match Form */}
      {showCreate && (
        <div className="glass rounded-3xl p-6 mb-8 card-enter border border-white/10">
          <h2 className="text-lg font-bold text-white mb-5" style={{fontFamily:"'Syne',sans-serif"}}>Create a New Match</h2>
          {createError && (
            <div className="mb-4 px-4 py-3 rounded-xl bg-red-500/10 border border-red-500/20 text-red-300 text-sm">⚠ {createError}</div>
          )}
          <form onSubmit={handleCreate} className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            {/* Sport */}
            <div>
              <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">Sport</label>
              <div className="flex gap-2">
                {SPORT_OPTIONS.map((s) => (
                  <button
                    key={s.id} type="button"
                    onClick={() => setForm((p) => ({ ...p, sport: s.id }))}
                    className={`flex-1 py-2.5 rounded-xl border text-sm font-semibold transition-all ${
                      form.sport === s.id
                        ? "border-green-500 bg-green-500/10 text-green-300"
                        : "border-white/10 bg-white/5 text-slate-400 hover:border-white/20 hover:text-white"
                    }`}
                  >
                    {s.icon} {s.label}
                  </button>
                ))}
              </div>
            </div>

            {/* Players needed */}
            <div>
              <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">Players Needed (total)</label>
              <input
                type="number" min={2} max={22}
                value={form.playersNeeded}
                onChange={(e) => setForm((p) => ({ ...p, playersNeeded: e.target.value }))}
                className="w-full bg-white/5 border border-white/10 rounded-xl px-4 py-3 text-white text-sm focus:outline-none focus:border-green-500/50 focus:ring-2 focus:ring-green-500/10 transition-all"
              />
            </div>

            {/* Venue */}
            <div>
              <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">Venue</label>
              <input
                type="text"
                placeholder="e.g. Wankhede Nets, Mumbai"
                value={form.venue}
                onChange={(e) => setForm((p) => ({ ...p, venue: e.target.value }))}
                required
                className="w-full bg-white/5 border border-white/10 rounded-xl px-4 py-3 text-white placeholder-slate-500 text-sm focus:outline-none focus:border-green-500/50 focus:ring-2 focus:ring-green-500/10 transition-all"
              />
            </div>

            {/* Skill level */}
            <div>
              <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">Skill Level</label>
              <select
                value={form.skillLevel}
                onChange={(e) => setForm((p) => ({ ...p, skillLevel: e.target.value }))}
                className="w-full bg-white/5 border border-white/10 rounded-xl px-4 py-3 text-white text-sm focus:outline-none focus:border-green-500/50 focus:ring-2 focus:ring-green-500/10 transition-all"
              >
                {SKILL_LEVELS.map((l) => <option key={l} value={l} className="bg-[#1e293b]">{l}</option>)}
              </select>
            </div>

            {/* Date */}
            <div>
              <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">Date</label>
              <input
                type="date"
                value={form.date}
                onChange={(e) => setForm((p) => ({ ...p, date: e.target.value }))}
                required
                className="w-full bg-white/5 border border-white/10 rounded-xl px-4 py-3 text-white text-sm focus:outline-none focus:border-green-500/50 focus:ring-2 focus:ring-green-500/10 transition-all"
              />
            </div>

            {/* Time */}
            <div>
              <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">Time</label>
              <input
                type="time"
                value={form.time}
                onChange={(e) => setForm((p) => ({ ...p, time: e.target.value }))}
                required
                className="w-full bg-white/5 border border-white/10 rounded-xl px-4 py-3 text-white text-sm focus:outline-none focus:border-green-500/50 focus:ring-2 focus:ring-green-500/10 transition-all"
              />
            </div>

            {/* Description */}
            <div className="sm:col-span-2">
              <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">Description (optional)</label>
              <textarea
                placeholder="e.g. Looking for 4 players for a friendly cricket match..."
                value={form.description}
                onChange={(e) => setForm((p) => ({ ...p, description: e.target.value }))}
                rows={2}
                className="w-full bg-white/5 border border-white/10 rounded-xl px-4 py-3 text-white placeholder-slate-500 text-sm focus:outline-none focus:border-green-500/50 focus:ring-2 focus:ring-green-500/10 transition-all resize-none"
              />
            </div>

            <div className="sm:col-span-2">
              <button
                type="submit"
                disabled={creating}
                className="w-full py-3.5 rounded-xl bg-gradient-to-r from-green-500 to-sky-500 text-white font-bold text-sm hover:from-green-400 hover:to-sky-400 hover:shadow-lg hover:shadow-green-500/20 transition-all disabled:opacity-50 flex items-center justify-center gap-2"
              >
                {creating ? (
                  <><div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin" /> Creating...</>
                ) : "⚡ Post Match"}
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Filter tabs */}
      <div className="flex gap-2 mb-6 overflow-x-auto pb-1">
        {["all", ...SPORT_OPTIONS.map((s) => s.id)].map((s) => {
          const meta = SPORT_OPTIONS.find((o) => o.id === s);
          return (
            <button
              key={s}
              onClick={() => setFilterSport(s)}
              className={`flex-shrink-0 px-4 py-2 rounded-xl text-sm font-semibold transition-all ${
                filterSport === s
                  ? "bg-white/15 text-white border border-white/20"
                  : "text-slate-400 hover:text-white hover:bg-white/5"
              }`}
            >
              {meta ? `${meta.icon} ${meta.label}` : "🏟 All Sports"}
            </button>
          );
        })}
      </div>

      {/* Matches grid */}
      {loading ? (
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          {[1, 2, 3, 4].map((i) => (
            <div key={i} className="glass rounded-2xl p-6 h-48 shimmer" />
          ))}
        </div>
      ) : filtered.length === 0 ? (
        <div className="text-center py-20">
          <div className="text-5xl mb-4">🏟️</div>
          <h3 className="text-xl font-bold text-white mb-2" style={{fontFamily:"'Syne',sans-serif"}}>No matches yet</h3>
          <p className="text-slate-400 mb-6">Be the first to create a match!</p>
          <button onClick={() => setShowCreate(true)} className="px-6 py-3 rounded-xl bg-gradient-to-r from-green-500 to-sky-500 text-white font-bold text-sm hover:opacity-90 transition-all">
            + Create Match
          </button>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          {filtered.map((match, i) => {
            const colors = SPORT_COLORS[match.sport] || SPORT_COLORS.cricket;
            const sportMeta = SPORT_OPTIONS.find((s) => s.id === match.sport);
            const joined = match.joinedPlayers?.includes(user.uid);
            const spotsLeft = match.playersNeeded - (match.joinedPlayers?.length || 0);
            const isFull = spotsLeft <= 0;
            const isHost = match.hostId === user.uid;

            return (
              <div
                key={match.id}
                className="glass rounded-2xl p-5 border border-white/5 hover:border-white/15 hover:shadow-xl hover:shadow-black/20 transition-all card-enter"
                style={{ animationDelay: `${i * 60}ms` }}
              >
                {/* Top row */}
                <div className="flex items-start justify-between mb-3">
                  <div className="flex items-center gap-3">
                    <span className="text-3xl">{sportMeta?.icon}</span>
                    <div>
                      <span className={`text-xs font-bold px-2.5 py-1 rounded-full border ${colors.badge}`}>
                        {match.sport?.charAt(0).toUpperCase() + match.sport?.slice(1)}
                      </span>
                      <div className="text-xs text-slate-500 mt-1">by {match.hostName} · {timeAgo(match.createdAt)}</div>
                    </div>
                  </div>
                  {isHost && (
                    <span className="text-xs bg-yellow-500/20 text-yellow-400 border border-yellow-500/20 px-2 py-0.5 rounded-full font-bold">Your Match</span>
                  )}
                </div>

                {/* Details */}
                <div className="space-y-2 mb-4">
                  <div className="flex items-center gap-2 text-sm text-slate-300">
                    <span className="text-slate-500">📍</span> {match.venue}
                  </div>
                  <div className="flex items-center gap-4 text-sm text-slate-300">
                    <span><span className="text-slate-500">📅</span> {match.date}</span>
                    <span><span className="text-slate-500">⏰</span> {match.time}</span>
                  </div>
                  <div className="flex items-center gap-3 text-sm">
                    <span className="text-slate-500">🎯</span>
                    <span className="text-slate-300">{match.skillLevel}</span>
                  </div>
                  {match.description && (
                    <p className="text-xs text-slate-400 leading-relaxed">{match.description}</p>
                  )}
                </div>

                {/* Players bar */}
                <div className="mb-4">
                  <div className="flex justify-between text-xs text-slate-400 mb-1.5">
                    <span>Players Joined</span>
                    <span className={isFull ? "text-red-400 font-bold" : "text-green-400 font-bold"}>
                      {match.joinedPlayers?.length || 0} / {match.playersNeeded}
                    </span>
                  </div>
                  <div className="h-1.5 bg-white/10 rounded-full overflow-hidden">
                    <div
                      className={`h-full rounded-full bg-gradient-to-r ${colors.btn} transition-all`}
                      style={{ width: `${Math.min(100, ((match.joinedPlayers?.length || 0) / match.playersNeeded) * 100)}%` }}
                    />
                  </div>
                  {match.joinedNames && match.joinedNames.length > 0 && (
                    <div className="flex flex-wrap gap-1 mt-2">
                      {match.joinedNames.slice(0, 4).map((n, idx) => (
                        <span key={idx} className="text-xs bg-white/5 text-slate-400 px-2 py-0.5 rounded-full">{n}</span>
                      ))}
                      {match.joinedNames.length > 4 && (
                        <span className="text-xs text-slate-500">+{match.joinedNames.length - 4} more</span>
                      )}
                    </div>
                  )}
                </div>

                {/* Join button */}
                <button
                  onClick={() => handleJoin(match)}
                  disabled={joined || isFull || isHost || joiningId === match.id}
                  className={`w-full py-3 rounded-xl text-sm font-bold transition-all duration-200 flex items-center justify-center gap-2 ${
                    joined || isHost
                      ? "bg-white/5 text-slate-400 cursor-default border border-white/10"
                      : isFull
                      ? "bg-red-500/10 text-red-400 cursor-not-allowed border border-red-500/20"
                      : `bg-gradient-to-r ${colors.btn} text-white hover:opacity-90 hover:shadow-lg`
                  }`}
                >
                  {joiningId === match.id ? (
                    <><div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin" /> Joining...</>
                  ) : isHost ? "✓ You're the Host" : joined ? "✓ Already Joined" : isFull ? "Match Full" : `⚡ Join Match (${spotsLeft} spot${spotsLeft > 1 ? "s" : ""} left)`}
                </button>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}

PAGEEOF
echo "✅ pages/Matches.jsx written"

cat > src/pages/MyBookings.jsx << 'PAGEEOF'
// src/pages/MyBookings.jsx
import { useState, useEffect } from "react";
import { collection, query, where, getDocs, orderBy, doc, updateDoc } from "firebase/firestore";
import { db } from "../firebase";

const SPORT_COLORS = {
  cricket:  { badge: "bg-green-500/20 text-green-400 border-green-500/20",  ring: "ring-green-500/30", icon: "🏏" },
  football: { badge: "bg-sky-500/20 text-sky-400 border-sky-500/20",        ring: "ring-sky-500/30",   icon: "⚽" },
  badminton:{ badge: "bg-orange-500/20 text-orange-400 border-orange-500/20",ring: "ring-orange-500/30",icon: "🏸" },
};

const STATUS_META = {
  confirmed: { label: "Confirmed", classes: "bg-green-500/15 text-green-400 border-green-500/25" },
  cancelled: { label: "Cancelled", classes: "bg-red-500/15 text-red-400 border-red-500/25" },
  completed: { label: "Completed", classes: "bg-slate-500/20 text-slate-400 border-slate-500/25" },
};

function isUpcoming(dateStr) {
  return new Date(dateStr) >= new Date(new Date().toDateString());
}

export default function MyBookings({ user }) {
  const [bookings, setBookings] = useState([]);
  const [loading, setLoading] = useState(true);
  const [filter, setFilter] = useState("all");
  const [cancellingId, setCancellingId] = useState(null);

  const fetchBookings = async () => {
    setLoading(true);
    try {
      const q = query(
        collection(db, "bookings"),
        where("userId", "==", user.uid),
        orderBy("createdAt", "desc")
      );
      const snap = await getDocs(q);
      setBookings(snap.docs.map((d) => ({ id: d.id, ...d.data() })));
    } catch (e) {
      console.error(e);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => { fetchBookings(); }, []);

  const handleCancel = async (id) => {
    setCancellingId(id);
    try {
      await updateDoc(doc(db, "bookings", id), { status: "cancelled" });
      setBookings((prev) => prev.map((b) => b.id === id ? { ...b, status: "cancelled" } : b));
    } catch (e) {
      console.error(e);
    } finally {
      setCancellingId(null);
    }
  };

  const filtered = filter === "all"
    ? bookings
    : bookings.filter((b) => b.status === filter);

  // Stats
  const total = bookings.length;
  const confirmed = bookings.filter((b) => b.status === "confirmed").length;
  const upcoming = bookings.filter((b) => b.status === "confirmed" && isUpcoming(b.date)).length;
  const cancelled = bookings.filter((b) => b.status === "cancelled").length;

  return (
    <div className="max-w-4xl mx-auto px-4 md:px-8 py-8 page-enter">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-extrabold text-white" style={{fontFamily:"'Syne',sans-serif"}}>📋 My Bookings</h1>
        <p className="text-slate-400 text-sm mt-1">Track all your court reservations</p>
      </div>

      {/* Stats row */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-8">
        {[
          { label: "Total", value: total, icon: "📊", color: "text-white" },
          { label: "Confirmed", value: confirmed, icon: "✅", color: "text-green-400" },
          { label: "Upcoming", value: upcoming, icon: "⏳", color: "text-sky-400" },
          { label: "Cancelled", value: cancelled, icon: "❌", color: "text-red-400" },
        ].map(({ label, value, icon, color }) => (
          <div key={label} className="glass rounded-2xl p-4 text-center card-enter">
            <div className="text-2xl mb-1">{icon}</div>
            <div className={`text-2xl font-bold ${color}`} style={{fontFamily:"'Syne',sans-serif"}}>{value}</div>
            <div className="text-xs text-slate-400 mt-0.5">{label}</div>
          </div>
        ))}
      </div>

      {/* Filter tabs */}
      <div className="flex gap-2 mb-6">
        {[
          { id: "all", label: "All Bookings" },
          { id: "confirmed", label: "Confirmed" },
          { id: "cancelled", label: "Cancelled" },
        ].map(({ id, label }) => (
          <button
            key={id}
            onClick={() => setFilter(id)}
            className={`px-4 py-2 rounded-xl text-sm font-semibold transition-all ${
              filter === id
                ? "bg-white/15 text-white border border-white/20"
                : "text-slate-400 hover:text-white hover:bg-white/5"
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      {/* Bookings list */}
      {loading ? (
        <div className="space-y-4">
          {[1, 2, 3].map((i) => (
            <div key={i} className="glass rounded-2xl p-6 h-36 shimmer" />
          ))}
        </div>
      ) : filtered.length === 0 ? (
        <div className="text-center py-20">
          <div className="text-5xl mb-4">📋</div>
          <h3 className="text-xl font-bold text-white mb-2" style={{fontFamily:"'Syne',sans-serif"}}>
            {filter === "all" ? "No bookings yet" : `No ${filter} bookings`}
          </h3>
          <p className="text-slate-400 mb-6">
            {filter === "all"
              ? "Book your first court from the dashboard!"
              : "Nothing to show here right now."}
          </p>
        </div>
      ) : (
        <div className="space-y-4">
          {filtered.map((booking, i) => {
            const colors = SPORT_COLORS[booking.sport] || SPORT_COLORS.cricket;
            const statusMeta = STATUS_META[booking.status] || STATUS_META.confirmed;
            const canCancel = booking.status === "confirmed" && isUpcoming(booking.date);
            const sportIcon = booking.sportIcon || colors.icon;

            return (
              <div
                key={booking.id}
                className={`glass rounded-2xl p-5 border border-white/5 hover:border-white/10 transition-all card-enter ${
                  booking.status === "cancelled" ? "opacity-60" : ""
                }`}
                style={{ animationDelay: `${i * 60}ms` }}
              >
                <div className="flex flex-col sm:flex-row sm:items-center gap-4">
                  {/* Sport icon */}
                  <div className={`w-14 h-14 rounded-2xl flex items-center justify-center text-3xl flex-shrink-0 ring-1 ${colors.ring} bg-white/5`}>
                    {sportIcon}
                  </div>

                  {/* Details */}
                  <div className="flex-1 min-w-0">
                    <div className="flex flex-wrap items-center gap-2 mb-2">
                      <span className={`text-xs font-bold px-2.5 py-1 rounded-full border ${colors.badge}`}>
                        {booking.sport?.charAt(0).toUpperCase() + booking.sport?.slice(1)}
                      </span>
                      <span className={`text-xs font-bold px-2.5 py-1 rounded-full border ${statusMeta.classes}`}>
                        {statusMeta.label}
                      </span>
                      {isUpcoming(booking.date) && booking.status === "confirmed" && (
                        <span className="text-xs bg-sky-500/10 text-sky-400 border border-sky-500/20 px-2 py-0.5 rounded-full font-bold">Upcoming</span>
                      )}
                    </div>

                    <div className="grid grid-cols-1 sm:grid-cols-3 gap-1 text-sm text-slate-300">
                      <div className="flex items-center gap-2">
                        <span className="text-slate-500">📍</span>
                        <span className="truncate">{booking.venue}</span>
                      </div>
                      <div className="flex items-center gap-2">
                        <span className="text-slate-500">📅</span>
                        {booking.date}
                      </div>
                      <div className="flex items-center gap-2">
                        <span className="text-slate-500">⏰</span>
                        {booking.timeSlot}
                      </div>
                    </div>

                    {booking.createdAt && (
                      <p className="text-xs text-slate-500 mt-2">
                        Booked on {booking.createdAt.toDate?.()?.toLocaleDateString("en-IN", { day: "numeric", month: "short", year: "numeric" }) || "–"}
                      </p>
                    )}
                  </div>

                  {/* Actions */}
                  {canCancel && (
                    <button
                      onClick={() => handleCancel(booking.id)}
                      disabled={cancellingId === booking.id}
                      className="flex-shrink-0 px-4 py-2.5 rounded-xl bg-red-500/10 border border-red-500/20 text-red-400 text-sm font-semibold hover:bg-red-500/20 transition-all disabled:opacity-50 disabled:cursor-not-allowed"
                    >
                      {cancellingId === booking.id ? (
                        <div className="w-4 h-4 border-2 border-red-400/30 border-t-red-400 rounded-full animate-spin" />
                      ) : "Cancel"}
                    </button>
                  )}
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}

PAGEEOF
echo "✅ pages/MyBookings.jsx written"

cat > src/pages/Profile.jsx << 'PAGEEOF'
// src/pages/Profile.jsx
import { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { updateProfile } from "firebase/auth";
import {
  doc, getDoc, updateDoc, collection, query,
  where, getDocs, orderBy, serverTimestamp
} from "firebase/firestore";
import { auth, db } from "../firebase";

const SPORTS_LIST = [
  { id: "cricket",   icon: "🏏", label: "Cricket" },
  { id: "football",  icon: "⚽", label: "Football" },
  { id: "badminton", icon: "🏸", label: "Badminton" },
];

const CITIES = [
  "Mumbai","Delhi","Bangalore","Hyderabad","Chennai","Kolkata",
  "Pune","Jaipur","Ahmedabad","Lucknow","Chandigarh","Kochi",
  "Surat","Nagpur","Indore","Bhopal","Patna","Vadodara",
];

export default function Profile({ user }) {
  const navigate = useNavigate();

  const [userData, setUserData]     = useState(null);
  const [bookings, setBookings]     = useState([]);
  const [matches,  setMatches]      = useState([]);
  const [loading,  setLoading]      = useState(true);
  const [editing,  setEditing]      = useState(false);
  const [saving,   setSaving]       = useState(false);
  const [saved,    setSaved]        = useState(false);
  const [error,    setError]        = useState("");

  const [form, setForm] = useState({
    displayName: "",
    city: "",
    bio: "",
    sportsPlayed: [],
  });

  // ── fetch user doc + stats ──────────────────────────────────────────────
  useEffect(() => {
    const load = async () => {
      setLoading(true);
      try {
        const snap = await getDoc(doc(db, "users", user.uid));
        const data = snap.exists() ? snap.data() : {};
        setUserData(data);
        setForm({
          displayName: user.displayName || "",
          city:        data.city        || "",
          bio:         data.bio         || "",
          sportsPlayed: data.sportsPlayed || [],
        });

        const bSnap = await getDocs(
          query(collection(db, "bookings"),
            where("userId", "==", user.uid),
            orderBy("createdAt", "desc"))
        );
        setBookings(bSnap.docs.map(d => ({ id: d.id, ...d.data() })));

        const mSnap = await getDocs(
          query(collection(db, "matches"),
            where("hostId", "==", user.uid),
            orderBy("createdAt", "desc"))
        );
        setMatches(mSnap.docs.map(d => ({ id: d.id, ...d.data() })));
      } catch (e) { console.error(e); }
      finally     { setLoading(false); }
    };
    load();
  }, [user.uid]);

  const toggleSport = (id) =>
    setForm(p => ({
      ...p,
      sportsPlayed: p.sportsPlayed.includes(id)
        ? p.sportsPlayed.filter(s => s !== id)
        : [...p.sportsPlayed, id],
    }));

  const handleSave = async () => {
    if (!form.displayName.trim()) { setError("Name cannot be empty."); return; }
    setSaving(true); setError("");
    try {
      await updateProfile(auth.currentUser, { displayName: form.displayName });
      await updateDoc(doc(db, "users", user.uid), {
        displayName:  form.displayName,
        city:         form.city,
        bio:          form.bio,
        sportsPlayed: form.sportsPlayed,
        updatedAt:    serverTimestamp(),
      });
      setSaved(true);
      setEditing(false);
      setTimeout(() => setSaved(false), 3000);
    } catch (e) { setError("Save failed. Try again."); }
    finally     { setSaving(false); }
  };

  // ── derived stats ──────────────────────────────────────────────────────
  const totalBookings  = bookings.length;
  const confirmedSlots = bookings.filter(b => b.status === "confirmed").length;
  const matchesHosted  = matches.length;
  const sportsSet      = [...new Set(bookings.map(b => b.sport))];

  const initials = (form.displayName || user.email || "U")
    .split(" ").map(n => n[0]).join("").toUpperCase().slice(0, 2);

  if (loading) {
    return (
      <div className="max-w-3xl mx-auto px-4 md:px-8 py-8 space-y-4">
        {[1,2,3].map(i => (
          <div key={i} className="glass rounded-2xl h-32 shimmer" />
        ))}
      </div>
    );
  }

  return (
    <div className="max-w-3xl mx-auto px-4 md:px-8 py-8 page-enter space-y-6">

      {/* ── saved toast ── */}
      {saved && (
        <div className="fixed top-20 right-4 z-50 flex items-center gap-3 px-5 py-3 rounded-2xl
                        bg-green-500/20 border border-green-500/30 text-green-300 text-sm font-semibold
                        shadow-xl shadow-green-500/10 animate-[fadeSlideUp_0.3s_ease]">
          ✓ Profile updated!
        </div>
      )}

      {/* ── Avatar + name card ── */}
      <div className="glass rounded-3xl p-6 flex flex-col sm:flex-row items-center sm:items-start gap-6">
        {/* Avatar */}
        <div className="relative flex-shrink-0">
          <div className="w-24 h-24 rounded-3xl bg-gradient-to-br from-green-500 to-sky-500
                          flex items-center justify-center text-4xl font-extrabold text-white
                          shadow-lg shadow-green-500/25 ring-2 ring-white/10"
               style={{fontFamily:"'Syne',sans-serif"}}>
            {initials}
          </div>
          <span className="absolute -bottom-1 -right-1 w-6 h-6 rounded-full bg-green-400
                           border-2 border-[#0f172a] flex items-center justify-center text-xs">
            ✓
          </span>
        </div>

        {/* Name & meta */}
        <div className="flex-1 text-center sm:text-left">
          <h1 className="text-2xl font-extrabold text-white" style={{fontFamily:"'Syne',sans-serif"}}>
            {user.displayName || user.email?.split("@")[0]}
          </h1>
          <p className="text-slate-400 text-sm mt-0.5">{user.email}</p>

          <div className="flex flex-wrap justify-center sm:justify-start gap-2 mt-3">
            {userData?.city && (
              <span className="text-xs bg-white/5 border border-white/10 text-slate-300 px-3 py-1 rounded-full">
                📍 {userData.city}
              </span>
            )}
            {sportsSet.map(s => {
              const meta = SPORTS_LIST.find(x => x.id === s);
              return meta ? (
                <span key={s} className="text-xs bg-white/5 border border-white/10 text-slate-300 px-3 py-1 rounded-full">
                  {meta.icon} {meta.label}
                </span>
              ) : null;
            })}
          </div>

          {userData?.bio && (
            <p className="text-slate-400 text-sm mt-3 max-w-md leading-relaxed">{userData.bio}</p>
          )}
        </div>

        {/* Edit toggle */}
        <button
          onClick={() => { setEditing(!editing); setError(""); }}
          className="flex-shrink-0 px-4 py-2.5 rounded-xl border border-white/10 bg-white/5
                     text-sm font-semibold text-slate-300 hover:text-white hover:bg-white/10 transition-all"
        >
          {editing ? "✕ Cancel" : "✏️ Edit Profile"}
        </button>
      </div>

      {/* ── Edit form ── */}
      {editing && (
        <div className="glass rounded-3xl p-6 border border-white/10 card-enter space-y-4">
          <h2 className="text-lg font-bold text-white" style={{fontFamily:"'Syne',sans-serif"}}>Edit Profile</h2>

          {error && (
            <div className="px-4 py-3 rounded-xl bg-red-500/10 border border-red-500/20 text-red-300 text-sm">
              ⚠ {error}
            </div>
          )}

          {/* Display name */}
          <div>
            <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">Display Name</label>
            <input
              value={form.displayName}
              onChange={e => setForm(p => ({ ...p, displayName: e.target.value }))}
              className="w-full bg-white/5 border border-white/10 rounded-xl px-4 py-3 text-white text-sm
                         focus:outline-none focus:border-green-500/50 focus:ring-2 focus:ring-green-500/10 transition-all"
              placeholder="Your name"
            />
          </div>

          {/* City */}
          <div>
            <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">City</label>
            <select
              value={form.city}
              onChange={e => setForm(p => ({ ...p, city: e.target.value }))}
              className="w-full bg-white/5 border border-white/10 rounded-xl px-4 py-3 text-white text-sm
                         focus:outline-none focus:border-green-500/50 focus:ring-2 focus:ring-green-500/10 transition-all"
            >
              <option value="" className="bg-[#1e293b]">Select city...</option>
              {CITIES.map(c => <option key={c} value={c} className="bg-[#1e293b]">{c}</option>)}
            </select>
          </div>

          {/* Bio */}
          <div>
            <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">Bio</label>
            <textarea
              value={form.bio}
              onChange={e => setForm(p => ({ ...p, bio: e.target.value }))}
              rows={3}
              placeholder="Tell others about yourself — favourite position, play style..."
              className="w-full bg-white/5 border border-white/10 rounded-xl px-4 py-3 text-white
                         placeholder-slate-500 text-sm focus:outline-none focus:border-green-500/50
                         focus:ring-2 focus:ring-green-500/10 transition-all resize-none"
            />
          </div>

          {/* Sports */}
          <div>
            <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">Sports You Play</label>
            <div className="flex gap-3">
              {SPORTS_LIST.map(({ id, icon, label }) => (
                <button
                  key={id} type="button"
                  onClick={() => toggleSport(id)}
                  className={`flex-1 py-3 rounded-xl border text-sm font-semibold transition-all ${
                    form.sportsPlayed.includes(id)
                      ? "border-green-500 bg-green-500/10 text-green-300"
                      : "border-white/10 bg-white/5 text-slate-400 hover:text-white hover:border-white/20"
                  }`}
                >
                  {icon} {label}
                </button>
              ))}
            </div>
          </div>

          <button
            onClick={handleSave}
            disabled={saving}
            className="w-full py-3.5 rounded-xl bg-gradient-to-r from-green-500 to-sky-500 text-white
                       font-bold text-sm hover:from-green-400 hover:to-sky-400 hover:shadow-lg
                       hover:shadow-green-500/20 transition-all disabled:opacity-50 flex items-center justify-center gap-2"
          >
            {saving
              ? <><div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin"/>Saving...</>
              : "✓ Save Changes"
            }
          </button>
        </div>
      )}

      {/* ── Stats ── */}
      <div className="grid grid-cols-3 gap-4">
        {[
          { label: "Total Bookings", value: totalBookings, icon: "📅", color: "text-green-400" },
          { label: "Confirmed Slots", value: confirmedSlots, icon: "✅", color: "text-sky-400" },
          { label: "Matches Hosted", value: matchesHosted, icon: "⚡", color: "text-orange-400" },
        ].map(({ label, value, icon, color }) => (
          <div key={label} className="glass rounded-2xl p-4 text-center">
            <div className="text-2xl mb-1">{icon}</div>
            <div className={`text-2xl font-extrabold ${color}`} style={{fontFamily:"'Syne',sans-serif"}}>{value}</div>
            <div className="text-xs text-slate-400 mt-0.5">{label}</div>
          </div>
        ))}
      </div>

      {/* ── Recent bookings ── */}
      <div className="glass rounded-3xl p-6">
        <div className="flex items-center justify-between mb-5">
          <h2 className="text-lg font-bold text-white" style={{fontFamily:"'Syne',sans-serif"}}>Recent Bookings</h2>
          <button
            onClick={() => navigate("/my-bookings")}
            className="text-xs text-green-400 hover:text-green-300 font-semibold transition-colors"
          >
            View all →
          </button>
        </div>

        {bookings.length === 0 ? (
          <div className="text-center py-8">
            <p className="text-slate-500 text-sm">No bookings yet.</p>
            <button
              onClick={() => navigate("/dashboard")}
              className="mt-3 text-green-400 hover:text-green-300 text-sm font-semibold transition-colors"
            >
              Book your first court →
            </button>
          </div>
        ) : (
          <div className="space-y-3">
            {bookings.slice(0, 4).map(b => (
              <div key={b.id}
                   className="flex items-center gap-4 p-3 rounded-xl bg-white/5 border border-white/5 hover:border-white/10 transition-all">
                <span className="text-2xl">{b.sportIcon || "🏟️"}</span>
                <div className="flex-1 min-w-0">
                  <div className="text-sm font-semibold text-white capitalize">{b.sport}</div>
                  <div className="text-xs text-slate-400 truncate">{b.venue} · {b.date}</div>
                </div>
                <span className={`text-xs px-2.5 py-1 rounded-full font-bold border ${
                  b.status === "confirmed"
                    ? "bg-green-500/15 text-green-400 border-green-500/25"
                    : "bg-red-500/15 text-red-400 border-red-500/25"
                }`}>
                  {b.status}
                </span>
              </div>
            ))}
          </div>
        )}
      </div>

      {/* ── Matches hosted ── */}
      <div className="glass rounded-3xl p-6">
        <div className="flex items-center justify-between mb-5">
          <h2 className="text-lg font-bold text-white" style={{fontFamily:"'Syne',sans-serif"}}>Matches You Hosted</h2>
          <button
            onClick={() => navigate("/matches")}
            className="text-xs text-green-400 hover:text-green-300 font-semibold transition-colors"
          >
            View all →
          </button>
        </div>

        {matches.length === 0 ? (
          <div className="text-center py-8">
            <p className="text-slate-500 text-sm">You haven't hosted any matches.</p>
            <button
              onClick={() => navigate("/matches")}
              className="mt-3 text-green-400 hover:text-green-300 text-sm font-semibold transition-colors"
            >
              Create your first match →
            </button>
          </div>
        ) : (
          <div className="space-y-3">
            {matches.slice(0, 3).map(m => {
              const meta = SPORTS_LIST.find(s => s.id === m.sport);
              return (
                <div key={m.id}
                     className="flex items-center gap-4 p-3 rounded-xl bg-white/5 border border-white/5 hover:border-white/10 transition-all">
                  <span className="text-2xl">{meta?.icon || "🏟️"}</span>
                  <div className="flex-1 min-w-0">
                    <div className="text-sm font-semibold text-white">{meta?.label} Match</div>
                    <div className="text-xs text-slate-400 truncate">{m.venue} · {m.date} · {m.time}</div>
                  </div>
                  <span className="text-xs text-sky-400 font-bold">
                    {m.joinedPlayers?.length || 1}/{m.playersNeeded} players
                  </span>
                </div>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}

PAGEEOF
echo "✅ pages/Profile.jsx written"

cat > src/pages/ForgotPassword.jsx << 'PAGEEOF'
// src/pages/ForgotPassword.jsx
import { useState } from "react";
import { Link } from "react-router-dom";
import { sendPasswordResetEmail } from "firebase/auth";
import { auth } from "../firebase";

export default function ForgotPassword() {
  const [email,   setEmail]   = useState("");
  const [sent,    setSent]    = useState(false);
  const [loading, setLoading] = useState(false);
  const [error,   setError]   = useState("");

  const handleSubmit = async e => {
    e.preventDefault();
    if (!email.trim()) { setError("Please enter your email."); return; }
    setLoading(true); setError("");
    try {
      await sendPasswordResetEmail(auth, email);
      setSent(true);
    } catch (err) {
      const msgs = {
        "auth/user-not-found": "No account found with this email.",
        "auth/invalid-email":  "Please enter a valid email address.",
      };
      setError(msgs[err.code] || "Something went wrong. Try again.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center px-4 py-12">
      <div className="w-full max-w-md page-enter">
        {/* Logo */}
        <div className="flex items-center justify-center gap-3 mb-10">
          <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-green-500 to-sky-400
                          flex items-center justify-center text-xl shadow-lg shadow-green-500/20">🏟️</div>
          <span className="text-lg font-bold text-white" style={{fontFamily:"'Syne',sans-serif"}}>
            Court<span className="gradient-text-green">Connect</span>
          </span>
        </div>

        <div className="glass rounded-3xl p-8 shadow-2xl shadow-black/40">
          {sent ? (
            /* ── Success state ── */
            <div className="text-center">
              <div className="text-5xl mb-5">📬</div>
              <h2 className="text-2xl font-bold text-white mb-3" style={{fontFamily:"'Syne',sans-serif"}}>
                Check your inbox
              </h2>
              <p className="text-slate-400 text-sm mb-2">
                We've sent a password reset link to
              </p>
              <p className="text-green-400 font-semibold text-sm mb-8">{email}</p>
              <p className="text-slate-500 text-xs mb-8">
                Didn't receive it? Check your spam folder or try again after a few minutes.
              </p>
              <Link
                to="/auth"
                className="block w-full py-3.5 rounded-xl bg-gradient-to-r from-green-500 to-sky-500
                           text-white font-bold text-sm text-center hover:opacity-90 transition-all"
              >
                ← Back to Sign In
              </Link>
            </div>
          ) : (
            /* ── Form state ── */
            <>
              <h2 className="text-2xl font-bold text-white mb-1" style={{fontFamily:"'Syne',sans-serif"}}>
                Forgot password?
              </h2>
              <p className="text-slate-400 text-sm mb-7">
                Enter your email and we'll send you a reset link.
              </p>

              {error && (
                <div className="mb-5 px-4 py-3 rounded-xl bg-red-500/10 border border-red-500/20
                                text-red-300 text-sm flex items-start gap-2">
                  <span>⚠</span> {error}
                </div>
              )}

              <form onSubmit={handleSubmit} className="space-y-4">
                <div>
                  <label className="block text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2">
                    Email address
                  </label>
                  <input
                    type="email"
                    value={email}
                    onChange={e => { setEmail(e.target.value); setError(""); }}
                    placeholder="you@example.com"
                    required
                    className="w-full bg-white/5 border border-white/10 rounded-xl px-4 py-3.5
                               text-white placeholder-slate-500 text-sm focus:outline-none
                               focus:border-green-500/50 focus:ring-2 focus:ring-green-500/10 transition-all"
                  />
                </div>

                <button
                  type="submit"
                  disabled={loading}
                  className="w-full py-3.5 rounded-xl bg-gradient-to-r from-green-500 to-sky-500
                             text-white font-bold text-sm hover:from-green-400 hover:to-sky-400
                             hover:shadow-lg hover:shadow-green-500/20 transition-all
                             disabled:opacity-50 flex items-center justify-center gap-2"
                >
                  {loading
                    ? <><div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin"/>Sending...</>
                    : "Send Reset Link →"
                  }
                </button>
              </form>

              <p className="text-center text-sm text-slate-500 mt-6">
                Remember your password?{" "}
                <Link to="/auth" className="text-green-400 hover:text-green-300 font-semibold transition-colors">
                  Sign in
                </Link>
              </p>
            </>
          )}
        </div>
      </div>
    </div>
  );
}

PAGEEOF
echo "✅ pages/ForgotPassword.jsx written"

cat > src/pages/NotFound.jsx << 'PAGEEOF'
// src/pages/NotFound.jsx
import { Link } from "react-router-dom";

export default function NotFound() {
  return (
    <div className="min-h-[80vh] flex items-center justify-center px-4 page-enter">
      <div className="text-center max-w-md">
        <div className="text-8xl mb-6">🏟️</div>
        <h1 className="text-6xl font-extrabold gradient-text-green mb-4" style={{fontFamily:"'Syne',sans-serif"}}>
          404
        </h1>
        <h2 className="text-2xl font-bold text-white mb-3" style={{fontFamily:"'Syne',sans-serif"}}>
          Court not found
        </h2>
        <p className="text-slate-400 mb-8 leading-relaxed">
          Looks like this court doesn't exist. Maybe it's been relocated or you took a wrong turn.
        </p>
        <div className="flex gap-3 justify-center">
          <Link
            to="/dashboard"
            className="px-6 py-3 rounded-xl bg-gradient-to-r from-green-500 to-sky-500
                       text-white font-bold text-sm hover:opacity-90 hover:shadow-lg
                       hover:shadow-green-500/20 transition-all"
          >
            ← Back to Dashboard
          </Link>
          <Link
            to="/matches"
            className="px-6 py-3 rounded-xl bg-white/5 border border-white/10
                       text-white font-semibold text-sm hover:bg-white/10 transition-all"
          >
            Browse Matches
          </Link>
        </div>
      </div>
    </div>
  );
}

PAGEEOF
echo "✅ pages/NotFound.jsx written"

# Components

cat > src/components/Navbar.jsx << 'COMPEOF'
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

COMPEOF
echo "✅ components/Navbar.jsx written"

cat > src/components/Card.jsx << 'COMPEOF'
// src/components/Card.jsx
// Reusable glass card wrapper
export default function Card({ children, className = "", onClick, hover = false }) {
  return (
    <div
      onClick={onClick}
      className={`glass rounded-2xl p-6 ${
        hover ? "sport-card cursor-pointer hover:border-white/20 hover:shadow-xl hover:shadow-black/30" : ""
      } ${onClick ? "cursor-pointer" : ""} ${className}`}
    >
      {children}
    </div>
  );
}

COMPEOF
echo "✅ components/Card.jsx written"

cat > src/components/Toast.jsx << 'COMPEOF'
// src/components/Toast.jsx
// Usage: import { useToast, ToastContainer } from "./Toast"
// In your component: const { toasts, showToast } = useToast();
// Call: showToast("Booking confirmed!", "success")
// Render: <ToastContainer toasts={toasts} />

import { useState, useCallback } from "react";

const ICONS = {
  success: "✅",
  error:   "❌",
  info:    "ℹ️",
  warning: "⚠️",
};

const BG = {
  success: "bg-green-500/15 border-green-500/25 text-green-300",
  error:   "bg-red-500/15 border-red-500/25 text-red-300",
  info:    "bg-sky-500/15 border-sky-500/25 text-sky-300",
  warning: "bg-orange-500/15 border-orange-500/25 text-orange-300",
};

export function useToast() {
  const [toasts, setToasts] = useState([]);

  const showToast = useCallback((message, type = "success", duration = 3500) => {
    const id = Date.now();
    setToasts(p => [...p, { id, message, type }]);
    setTimeout(() => setToasts(p => p.filter(t => t.id !== id)), duration);
  }, []);

  return { toasts, showToast };
}

export function ToastContainer({ toasts }) {
  if (!toasts.length) return null;
  return (
    <div className="fixed top-20 right-4 z-[100] flex flex-col gap-2 pointer-events-none">
      {toasts.map(t => (
        <div
          key={t.id}
          className={`flex items-center gap-3 px-4 py-3 rounded-2xl border text-sm font-semibold
                      shadow-xl backdrop-blur-md glass pointer-events-auto
                      animate-[fadeSlideUp_0.3s_ease] ${BG[t.type] || BG.info}`}
        >
          <span>{ICONS[t.type] || ICONS.info}</span>
          {t.message}
        </div>
      ))}
    </div>
  );
}

COMPEOF
echo "✅ components/Toast.jsx written"

cat > src/index.css << 'CSSEOF'
@tailwind base;
@tailwind components;
@tailwind utilities;

@import url('https://fonts.googleapis.com/css2?family=Syne:wght@400;500;600;700;800&family=DM+Sans:wght@300;400;500;600&display=swap');

:root {
  --bg-primary: #0f172a;
  --bg-secondary: #1e293b;
  --accent-green: #22c55e;
  --accent-blue: #38bdf8;
  --accent-orange: #f97316;
  --text-primary: #f1f5f9;
  --text-muted: #94a3b8;
}

* { box-sizing: border-box; margin: 0; padding: 0; }

body {
  background-color: #0f172a;
  color: #f1f5f9;
  font-family: 'DM Sans', sans-serif;
  min-height: 100vh;
  overflow-x: hidden;
}

h1,h2,h3,h4,h5,h6 { font-family: 'Syne', sans-serif; }

::-webkit-scrollbar { width: 6px; }
::-webkit-scrollbar-track { background: #0f172a; }
::-webkit-scrollbar-thumb { background: rgba(148,163,184,0.2); border-radius: 99px; }

.glass {
  background: rgba(30,41,59,0.6);
  backdrop-filter: blur(16px);
  -webkit-backdrop-filter: blur(16px);
  border: 1px solid rgba(148,163,184,0.1);
}

.gradient-text-green {
  background: linear-gradient(135deg,#22c55e,#38bdf8);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.gradient-text-orange {
  background: linear-gradient(135deg,#f97316,#f59e0b);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

body::before {
  content:'';
  position:fixed;
  inset:0;
  background-image:url("data:image/svg+xml,%3Csvg viewBox='0 0 256 256' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='noise'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='4' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23noise)' opacity='0.03'/%3E%3C/svg%3E");
  pointer-events:none;
  z-index:0;
  opacity:0.4;
}

.bg-orb {
  position:fixed;
  border-radius:50%;
  filter:blur(80px);
  pointer-events:none;
  z-index:0;
  animation: float-orb 12s ease-in-out infinite;
}
.bg-orb-1 { width:500px;height:500px;background:radial-gradient(circle,rgba(34,197,94,0.08) 0%,transparent 70%);top:-150px;right:-100px;animation-delay:0s; }
.bg-orb-2 { width:400px;height:400px;background:radial-gradient(circle,rgba(56,189,248,0.08) 0%,transparent 70%);bottom:-100px;left:-100px;animation-delay:-4s; }
.bg-orb-3 { width:300px;height:300px;background:radial-gradient(circle,rgba(249,115,22,0.06) 0%,transparent 70%);top:50%;left:40%;animation-delay:-8s; }

@keyframes float-orb {
  0%,100%{transform:translate(0,0) scale(1);}
  33%{transform:translate(30px,-30px) scale(1.05);}
  66%{transform:translate(-20px,20px) scale(0.95);}
}

@keyframes fadeSlideUp {
  from{opacity:0;transform:translateY(24px);}
  to{opacity:1;transform:translateY(0);}
}

.page-enter { animation: fadeSlideUp 0.5s ease forwards; }
.card-enter { animation: fadeSlideUp 0.4s ease forwards; }

@keyframes slot-pulse {
  0%,100%{box-shadow:0 0 0 0 rgba(34,197,94,0);}
  50%{box-shadow:0 0 0 6px rgba(34,197,94,0.1);}
}
.slot-available:hover { animation: slot-pulse 1.5s ease-in-out infinite; }

@keyframes shimmer {
  from{background-position:-200% 0;}
  to{background-position:200% 0;}
}
.shimmer {
  background:linear-gradient(90deg,rgba(30,41,59,0) 0%,rgba(148,163,184,0.08) 50%,rgba(30,41,59,0) 100%);
  background-size:200% 100%;
  animation:shimmer 2s infinite;
}

.btn-glow-green:hover { box-shadow:0 0 25px rgba(34,197,94,0.4); }
.btn-glow-blue:hover { box-shadow:0 0 25px rgba(56,189,248,0.4); }

.sport-card { transition:all 0.3s cubic-bezier(0.4,0,0.2,1); cursor:pointer; }
.sport-card:hover { transform:translateY(-8px) scale(1.02); }

.divider-gradient { height:1px; background:linear-gradient(90deg,transparent,rgba(148,163,184,0.2),transparent); }

CSSEOF
echo "✅ index.css written"

echo ""
echo "============================================"
echo "✅ ALL FILES FIXED! Now do:"
echo "   1. Open src/firebase.js and paste YOUR Firebase config keys"
echo "   2. Run: npm run dev"
echo "============================================"