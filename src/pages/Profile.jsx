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

