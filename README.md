# 🏟️ CourtConnect — Setup Guide

## ⚡ Quick Fix for Import Error
If you see `Failed to resolve import "./Dashboard"`, your `App.jsx` has wrong paths.
Replace your `src/App.jsx` with the one provided. All imports must use `./pages/` prefix.

---

## 📁 Exact Folder Structure Required

```
courtconnect/
├── index.html
├── package.json
├── vite.config.js
├── postcss.config.js
├── tailwind.config.js
└── src/
    ├── main.jsx
    ├── App.jsx              ← imports from ./pages/ and ./components/
    ├── firebase.js          ← your Firebase config goes here
    ├── index.css
    ├── pages/
    │   ├── Auth.jsx
    │   ├── Dashboard.jsx
    │   ├── BookCourt.jsx
    │   ├── Matches.jsx
    │   ├── MyBookings.jsx
    │   ├── Profile.jsx
    │   ├── ForgotPassword.jsx
    │   └── NotFound.jsx
    └── components/
        ├── Navbar.jsx
        ├── Card.jsx
        └── Toast.jsx
```

---

## 🔧 Step-by-Step Setup

### 1. Install dependencies
```bash
npm install firebase react-router-dom
npm install -D tailwindcss postcss autoprefixer
```

### 2. Fill in Firebase config
Open `src/firebase.js` and replace the placeholder values:
```js
const firebaseConfig = {
  apiKey: "YOUR_ACTUAL_API_KEY",
  authDomain: "your-project.firebaseapp.com",
  projectId: "your-project-id",
  storageBucket: "your-project.appspot.com",
  messagingSenderId: "123456789",
  appId: "1:123:web:abc123"
};
```
Get these from: Firebase Console → Project Settings → Your Apps → Web App

### 3. Enable Firebase services
In Firebase Console:
- **Authentication** → Sign-in method → Enable Email/Password + Google
- **Firestore Database** → Create database → Start in test mode

### 4. Run
```bash
npm run dev
```

---

## 🔥 Firestore Collections (auto-created on first use)

| Collection | Fields |
|-----------|--------|
| `users` | uid, displayName, email, city, bio, sportsPlayed, createdAt |
| `bookings` | userId, sport, venue, date, timeSlot, status, createdAt |
| `matches` | sport, venue, date, time, hostId, joinedPlayers[], playersNeeded, createdAt |

---

## ⚠️ Common Errors & Fixes

| Error | Fix |
|-------|-----|
| `Failed to resolve import "./Dashboard"` | Replace App.jsx — imports must be `"./pages/Dashboard.jsx"` |
| `FirebaseError: Missing or insufficient permissions` | Set Firestore to test mode in Console |
| `auth/configuration-not-found` | Enable Email/Password auth in Firebase Console |
| `Google sign-in popup closed` | Add `localhost` to authorized domains in Firebase Console → Auth → Settings |
| White screen, no error | Check browser console (F12) for the actual error |

---

## 🚀 Pages & Routes

| Route | Page | Access |
|-------|------|--------|
| `/auth` | Login / Signup | Public |
| `/forgot-password` | Password reset | Public |
| `/dashboard` | Sport selection home | Private |
| `/book/:sport` | Court booking | Private |
| `/matches` | Join / create matches | Private |
| `/my-bookings` | Booking history | Private |
| `/profile` | User profile & stats | Private |