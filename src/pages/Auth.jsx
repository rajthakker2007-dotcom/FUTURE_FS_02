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
