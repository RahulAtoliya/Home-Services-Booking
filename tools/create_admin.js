const admin = require("firebase-admin");

const uid = process.argv[2];
const email = process.argv[3];
const name = process.argv.slice(4).join(" ") || "CleanHome Admin";

if (!uid || !email) {
  console.error("Usage: node tools/create_admin.js <firebase-auth-uid> <email> [name]");
  process.exit(1);
}

admin.initializeApp({
  credential: admin.credential.applicationDefault(),
});

admin.firestore().collection("admins").doc(uid).set({
  name,
  email,
  role: "admin",
  isActive: true,
  createdAt: admin.firestore.FieldValue.serverTimestamp(),
  updatedAt: admin.firestore.FieldValue.serverTimestamp(),
}, {merge: true}).then(() => {
  console.log(`Admin enabled for ${email}`);
  process.exit(0);
}).catch((error) => {
  console.error(error);
  process.exit(1);
});
