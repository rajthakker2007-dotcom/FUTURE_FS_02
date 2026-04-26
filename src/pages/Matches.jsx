// src/pages/Matches.jsx
import { useState, useEffect } from "react";
import {
  collection, addDoc, getDocs, updateDoc, doc,
  serverTimestamp, query, arrayUnion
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
      const q = query(collection(db, "matches"));
      const snap = await getDocs(q);
      const mData = snap.docs.map((d) => ({ id: d.id, ...d.data() }));
      mData.sort((a, b) => (b.createdAt?.toMillis?.() ?? 0) - (a.createdAt?.toMillis?.() ?? 0));
      setMatches(mData);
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