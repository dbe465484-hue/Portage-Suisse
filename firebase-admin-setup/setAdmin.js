// setAdmin.js
const admin = require("firebase-admin");

// Télécharge ta clé privée depuis Firebase Console
// (Paramètres du projet → Comptes de service → Générer une clé privée)
const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

// Remplace par l'UID de l'utilisateur (trouvé dans Authentication)
const uid = "eqh1f6Neg0NSFkEvgSrQ6CkRoNj1";

admin.auth().setCustomUserClaims(uid, { admin: true })
  .then(() => {
    console.log(`  L'utilisateur ${uid} a été promu ADMIN.`);
  })
  .catch((error) => {
    console.error("  Erreur:", error);
  });
