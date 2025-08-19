// Упрощенный Firebase SW без аутентификации
importScripts(
  "https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js"
);
importScripts(
  "https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js"
);

// Инициализация Firebase (ваши настройки)
firebase.initializeApp({
  apiKey: "AIzaSyBD8rD2ZyCwBIr_E5rHGaX78NHPgi5uHSo",
  authDomain: "gigabyte-flutter.firebaseapp.com",
  projectId: "gigabyte-flutter",
  storageBucket: "gigabyte-flutter.firebasestorage.app",
  messagingSenderId: "514910910347",
  appId: "1:514910910347:web:f9571553253168b249218e",
});

const messaging = firebase.messaging();

// Обработка фоновых сообщений
messaging.onBackgroundMessage(function (payload) {
  console.log("🔥 SERVICE WORKER: Background message received");
  console.log("🔥 SW Title:", payload.notification?.title);

  // 🔥 ВАЖНО: НЕ показывать уведомление здесь
  // Просто логируем
  return Promise.resolve();
});
