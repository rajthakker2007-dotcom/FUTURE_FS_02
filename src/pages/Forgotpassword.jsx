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

