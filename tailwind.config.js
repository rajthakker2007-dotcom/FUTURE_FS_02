// tailwind.config.js
/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      fontFamily: {
        syne: ["'Syne'", "sans-serif"],
        dm: ["'DM Sans'", "sans-serif"],
      },
      colors: {
        court: {
          midnight: "#0f172a",
          card: "#1e293b",
          green: "#22c55e",
          blue: "#38bdf8",
          orange: "#f97316",
        },
      },
      backgroundImage: {
        "grad-green": "linear-gradient(135deg, #22c55e, #38bdf8)",
        "grad-orange": "linear-gradient(135deg, #f97316, #f59e0b)",
      },
    },
  },
  plugins: [],
};