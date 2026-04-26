// src/pages/MyBookings.jsx
import { useState, useEffect } from "react";
import { collection, query, where, getDocs, doc, updateDoc } from "firebase/firestore";
import { db } from "../firebase";

const SPORT_COLORS = {
  cricket:  { badge: "bg-green-500/20 text-green-400 border-green-500/20",   ring: "ring-green-500/30",  icon: "🏏" },
  football: { badge: "bg-sky-500/20 text-sky-400 border-sky-500/20",         ring: "ring-sky-500/30",    icon: "⚽" },
  badminton:{ badge: "bg-orange-500/20 text-orange-400 border-orange-500/20", ring: "ring-orange-500/30", icon: "🏸" },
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
  const [bookings,     setBookings]     = useState([]);
  const [loading,      setLoading]      = useState(true);
  const [filter,       setFilter]       = useState("all");
  const [cancellingId, setCancellingId] = useState(null);
  const [fetchError,   setFetchError]   = useState("");

  const fetchBookings = async () => {
    setLoading(true);
    setFetchError("");
    try {
      // ✅ No orderBy — avoids composite index requirement
      const q = query(
        collection(db, "bookings"),
        where("userId", "==", user.uid)
      );
      const snap = await getDocs(q);
      const data = snap.docs.map((d) => ({ id: d.id, ...d.data() }));

      // Sort by createdAt descending in JavaScript
      data.sort((a, b) => {
        const aTime = a.createdAt?.toMillis?.() ?? 0;
        const bTime = b.createdAt?.toMillis?.() ?? 0;
        return bTime - aTime;
      });

      setBookings(data);
    } catch (e) {
      console.error("Fetch error:", e);
      setFetchError("Could not load bookings. Check console for details.");
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => { fetchBookings(); }, [user.uid]);

  const handleCancel = async (id) => {
    setCancellingId(id);
    try {
      await updateDoc(doc(db, "bookings", id), { status: "cancelled" });
      setBookings((prev) =>
        prev.map((b) => (b.id === id ? { ...b, status: "cancelled" } : b))
      );
    } catch (e) {
      console.error("Cancel error:", e);
    } finally {
      setCancellingId(null);
    }
  };

  const filtered =
    filter === "all" ? bookings : bookings.filter((b) => b.status === filter);

  // Stats
  const total      = bookings.length;
  const confirmed  = bookings.filter((b) => b.status === "confirmed").length;
  const upcoming   = bookings.filter((b) => b.status === "confirmed" && isUpcoming(b.date)).length;
  const cancelled  = bookings.filter((b) => b.status === "cancelled").length;

  return (
    <div className="max-w-4xl mx-auto px-4 md:px-8 py-8 page-enter">

      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-extrabold text-white" style={{fontFamily:"'Syne',sans-serif"}}>
          📋 My Bookings
        </h1>
        <p className="text-slate-400 text-sm mt-1">Track all your court reservations</p>
      </div>

      {/* Error */}
      {fetchError && (
        <div className="mb-6 px-4 py-3 rounded-xl bg-red-500/10 border border-red-500/20 text-red-300 text-sm">
          ⚠ {fetchError}
        </div>
      )}

      {/* Stats */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-8">
        {[
          { label: "Total",     value: total,     icon: "📊", color: "text-white"     },
          { label: "Confirmed", value: confirmed,  icon: "✅", color: "text-green-400" },
          { label: "Upcoming",  value: upcoming,   icon: "⏳", color: "text-sky-400"   },
          { label: "Cancelled", value: cancelled,  icon: "❌", color: "text-red-400"   },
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
          { id: "all",       label: "All Bookings" },
          { id: "confirmed", label: "Confirmed"    },
          { id: "cancelled", label: "Cancelled"    },
        ].map(({ id, label }) => (
          <button key={id} onClick={() => setFilter(id)}
            className={`px-4 py-2 rounded-xl text-sm font-semibold transition-all ${
              filter === id
                ? "bg-white/15 text-white border border-white/20"
                : "text-slate-400 hover:text-white hover:bg-white/5"
            }`}>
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
            {filter === "all" ? "Book your first court from the dashboard!" : "Nothing to show here."}
          </p>
        </div>
      ) : (
        <div className="space-y-4">
          {filtered.map((booking, i) => {
            const colors     = SPORT_COLORS[booking.sport] || SPORT_COLORS.cricket;
            const statusMeta = STATUS_META[booking.status] || STATUS_META.confirmed;
            const canCancel  = booking.status === "confirmed" && isUpcoming(booking.date);
            const sportIcon  = booking.sportIcon || colors.icon;

            return (
              <div key={booking.id}
                className={`glass rounded-2xl p-5 border border-white/5 hover:border-white/10 transition-all card-enter ${
                  booking.status === "cancelled" ? "opacity-60" : ""
                }`}
                style={{ animationDelay: `${i * 60}ms` }}>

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
                        <span className="text-xs bg-sky-500/10 text-sky-400 border border-sky-500/20 px-2 py-0.5 rounded-full font-bold">
                          Upcoming
                        </span>
                      )}
                    </div>

                    <div className="grid grid-cols-1 sm:grid-cols-3 gap-1 text-sm text-slate-300">
                      <div className="flex items-center gap-2">
                        <span className="text-slate-500">📍</span>
                        <span className="truncate">{booking.venue}</span>
                      </div>
                      <div className="flex items-center gap-2">
                        <span className="text-slate-500">📅</span>{booking.date}
                      </div>
                      <div className="flex items-center gap-2">
                        <span className="text-slate-500">⏰</span>{booking.timeSlot}
                      </div>
                    </div>

                    {booking.createdAt && (
                      <p className="text-xs text-slate-500 mt-2">
                        Booked on{" "}
                        {booking.createdAt.toDate?.().toLocaleDateString("en-IN", {
                          day: "numeric", month: "short", year: "numeric",
                        }) || "–"}
                      </p>
                    )}
                  </div>

                  {/* Cancel button */}
                  {canCancel && (
                    <button onClick={() => handleCancel(booking.id)}
                      disabled={cancellingId === booking.id}
                      className="flex-shrink-0 px-4 py-2.5 rounded-xl bg-red-500/10 border border-red-500/20
                                 text-red-400 text-sm font-semibold hover:bg-red-500/20 transition-all
                                 disabled:opacity-50 disabled:cursor-not-allowed flex items-center gap-2">
                      {cancellingId === booking.id
                        ? <div className="w-4 h-4 border-2 border-red-400/30 border-t-red-400 rounded-full animate-spin" />
                        : "Cancel"
                      }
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