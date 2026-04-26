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

