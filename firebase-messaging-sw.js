// Подключаем compat-версии SDK (в Service Worker нельзя использовать обычный import)
importScripts('https://www.gstatic.com/firebasejs/11.0.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/11.0.2/firebase-messaging-compat.js');

const firebaseConfig = {
  apiKey: "AIzaSyC5uMPZRnUW3uqXg7wLJGQXzkLAzfhLyCE",
  authDomain: "fir-mobile-develop.firebaseapp.com",
  projectId: "fir-mobile-develop",
  storageBucket: "fir-mobile-develop.firebasestorage.app",
  messagingSenderId: "871150128401",
  appId: "1:871150128401:web:921e3237f7d6daeeced0b0"
};

firebase.initializeApp(firebaseConfig);

// Инициализируем messaging для приёма уведомлений в фоне
const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log('[firebase-messaging-sw.js] Получено фоновое сообщение:', payload);

  const notificationTitle = payload.notification?.title || 'Новое уведомление';
  const notificationOptions = {
    body: payload.notification?.body || 'Текст сообщения'
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});
