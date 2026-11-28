import { initializeApp } from 'https://www.gstatic.com/firebasejs/10.7.1/firebase-app.js';
import { getMessaging, getToken, onMessage } from 'https://www.gstatic.com/firebasejs/10.7.1/firebase-messaging.js';

const app = initializeApp({
  apiKey: 'AIzaSyDiAQHwCK9dJZcr6qsFiQk92XvNy69Clv8',
  authDomain: 'daily-zikr-app.firebaseapp.com',
  projectId: 'daily-zikr-app',
  storageBucket: 'daily-zikr-app.firebasestorage.app',
  messagingSenderId: '749174344298',
  appId: '1:749174344298:web:84c958fa71af98c2955813',
});

const messaging = getMessaging(app);
window.firebaseMessaging = messaging;

async function registerPushWorker() {
  const registration = await navigator.serviceWorker.register('./firebase-messaging-sw.js', {
    scope: './firebase-cloud-messaging-push-scope/',
  });
  const worker = registration.installing || registration.waiting;
  if (!registration.active && worker) {
    await new Promise((resolve, reject) => {
      function check() {
        if (worker.state === 'activated' || worker.state === 'redundant') {
          worker.removeEventListener('statechange', check);
          if (worker.state === 'activated') resolve();
          else reject(new Error('Push worker installation failed'));
        }
      }
      worker.addEventListener('statechange', check);
      check();
    });
  }
  return registration;
}

export async function getPushToken() {
  return getToken(messaging, { serviceWorkerRegistration: await registerPushWorker() });
}

onMessage(messaging, async ({ notification }) => {
  if (Notification.permission !== 'granted') return;
  const registration = await registerPushWorker();
  await registration.showNotification(notification?.title || 'Daily Zikr', {
    body: notification?.body || 'Time for your adhkar!',
    icon: './icons/Icon-192.png',
    badge: './icons/Icon-192.png',
    tag: 'daily-zikr-foreground',
  });
});
