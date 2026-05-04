// Firebase Cloud Messaging Service Worker
// This file is required by firebase_messaging on web.
// Since we use kIsWeb guards in Dart code, this SW does minimal work.

importScripts("https://www.gstatic.com/firebasejs/10.7.1/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.1/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyDarVNZWbr77JxmbFqcaWACJblWpYokFdU",
  authDomain: "flick-73e28.firebaseapp.com",
  projectId: "flick-73e28",
  storageBucket: "flick-73e28.firebasestorage.app",
  messagingSenderId: "177139816046",
  appId: "1:177139816046:web:0a7050e10a7e9e5168787f",
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage(function(payload) {
  console.log("[firebase-messaging-sw.js] Background message: ", payload);
  const title = payload.notification?.title || "Flick";
  const body = payload.notification?.body || "";
  self.registration.showNotification(title, { body });
});
