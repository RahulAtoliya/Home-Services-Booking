const admin = require("firebase-admin");
const {onDocumentCreated, onDocumentUpdated} = require("firebase-functions/v2/firestore");

admin.initializeApp();

exports.sendNotificationRecord = onDocumentCreated("notifications/{notificationId}", async (event) => {
  const data = event.data.data();
  const title = data.title || "CleanHome Services";
  const body = data.body || "";

  if (data.topic) {
    await admin.messaging().send({
      topic: data.topic,
      notification: {title, body},
      data: cleanData(data),
    });
    return;
  }

  if (!data.userId) return;
  const user = await admin.firestore().collection("users").doc(data.userId).get();
  const token = user.data()?.fcmToken;
  if (!token) return;

  await admin.messaging().send({
    token,
    notification: {title, body},
    data: cleanData(data),
  });
});

exports.bookingStatusNotification = onDocumentUpdated("bookings/{bookingId}", async (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
  if (before.status === after.status) return;

  const title = "Booking updated";
  const status = labelStatus(after.status);
  await admin.firestore().collection("notifications").add({
    userId: after.userId,
    title,
    body: `${after.serviceName} is now ${status}.`,
    bookingId: event.params.bookingId,
    isRead: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
});

function labelStatus(status) {
  return String(status || "")
    .split("_")
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join(" ");
}

function cleanData(data) {
  const output = {};
  for (const [key, value] of Object.entries(data)) {
    if (value == null) continue;
    output[key] = typeof value === "string" ? value : JSON.stringify(value);
  }
  return output;
}
