import { initializeApp } from "firebase/app";
import { getAuth, GoogleAuthProvider } from "firebase/auth";
import { getFirestore } from "firebase/firestore";

const firebaseConfig = {
  apiKey: "AIzaSyCPCxuxB0J7xkOaTIcW0Rq9la0e8y0lIwQ",
  authDomain: "courtconnect-india-001.firebaseapp.com",
  projectId: "courtconnect-india-001",
  storageBucket: "courtconnect-india-001.firebasestorage.app",
  messagingSenderId: "749813258545",
  appId: "1:749813258545:web:5b2c19d85f313e32f5b810"
};

const app = initializeApp(firebaseConfig);
export const auth           = getAuth(app);
export const db             = getFirestore(app);
export const googleProvider = new GoogleAuthProvider();
export default app;
