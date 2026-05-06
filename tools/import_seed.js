const fs = require("fs");
const path = require("path");
const admin = require("firebase-admin");

admin.initializeApp({
  credential: admin.credential.applicationDefault(),
});

const seedPath = path.join(__dirname, "firestore_seed.json");
const data = JSON.parse(fs.readFileSync(seedPath, "utf8"));
const db = admin.firestore();
const batch = db.batch();

for (const [documentPath, value] of Object.entries(data)) {
  batch.set(db.doc(documentPath), {
    ...value,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  }, {merge: true});
}

batch.commit().then(() => {
  console.log(`Imported ${Object.keys(data).length} seed documents.`);
  process.exit(0);
}).catch((error) => {
  console.error(error);
  process.exit(1);
});
