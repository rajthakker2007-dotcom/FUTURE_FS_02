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

