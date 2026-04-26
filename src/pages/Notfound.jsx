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

