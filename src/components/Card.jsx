// src/components/Card.jsx
// Reusable glass card wrapper
export default function Card({ children, className = "", onClick, hover = false }) {
  return (
    <div
      onClick={onClick}
      className={`glass rounded-2xl p-6 ${
        hover ? "sport-card cursor-pointer hover:border-white/20 hover:shadow-xl hover:shadow-black/30" : ""
      } ${onClick ? "cursor-pointer" : ""} ${className}`}
    >
      {children}
    </div>
  );
}

