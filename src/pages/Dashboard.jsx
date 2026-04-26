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
