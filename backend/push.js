// Push notifications: the server talks to a "sender" function, so tests can replace Firebase with a fake.
// A sender is: async ({ tokens, notification: { title, body }, data }) => ({ invalidTokens })

const fs = require('fs');

const INVALID_TOKEN_CODES = [
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
];

let sender = null;
const setSender = (fn) => {
  sender = fn;
};
const getSender = () => sender;

// Wraps Firebase Cloud Messaging and reports which tokens Firebase says are no longer valid.
function createFirebaseSender(messaging) {
  return async ({ tokens, notification, data }) => {
    const result = await messaging.sendEachForMulticast({ tokens, notification, data });
    const invalidTokens = tokens.filter((_, i) => {
      const r = result.responses[i];
      return !r.success && INVALID_TOKEN_CODES.includes(r.error && r.error.code);
    });
    return { invalidTokens };
  };
}

// Push is enabled only when GOOGLE_APPLICATION_CREDENTIALS points to a service-account key file.
// Any problem with the key turns push off instead of stopping the server.
function senderFromEnv(env) {
  const keyPath = env.GOOGLE_APPLICATION_CREDENTIALS;
  if (!keyPath) return null;
  try {
    if (!fs.existsSync(keyPath)) throw new Error('key file not found');
    const { initializeApp, applicationDefault } = require('firebase-admin/app');
    const { getMessaging } = require('firebase-admin/messaging');
    initializeApp({ credential: applicationDefault() });
    return createFirebaseSender(getMessaging());
  } catch (err) {
    console.error(`Push notifications disabled: ${err.message}`);
    return null;
  }
}

// Notifications are sent in the background (the API response never waits for them).
// The running jobs are kept here only so that tests can wait for them.
const pending = new Set();
function track(promise) {
  pending.add(promise);
  const remove = () => pending.delete(promise);
  promise.then(remove, remove); // handles both outcomes, so a rejection is never left unhandled
  return promise;
}
const waitForPending = () => Promise.allSettled([...pending]);

module.exports = { setSender, getSender, createFirebaseSender, senderFromEnv, track, waitForPending };
