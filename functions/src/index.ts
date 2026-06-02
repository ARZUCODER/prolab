import * as admin from "firebase-admin";
import { onDocumentCreated, onDocumentUpdated, onDocumentDeleted } from "firebase-functions/v2/firestore";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";

import { runStandardTestAnalysis } from "./ai/gemini";
import { runComplexAnalysisLogic } from "./ai/complex_analysis";
import { createClickInvoice } from "./payment/click";
import { verifyGooglePurchase } from "./payment/google_apple";

admin.initializeApp();
const db = admin.firestore();
const storage = admin.storage();
const US_REGION = "us-central1";

export { createClickInvoice, verifyGooglePurchase };

export const onTestResultCreated = onDocumentCreated(
    { document: "test_results/{resultId}", region: US_REGION, timeoutSeconds: 300, memory: "256MiB", maxInstances: 10 },
    async (event) => {
        const data = event.data?.data();
        if (!data) return;

        if (data.status === 'processing' || data.status === 'paid') {
            await handleTestProcessing(data, event.params.resultId);
        }
    }
);

export const onTestResultUpdated = onDocumentUpdated(
    { document: "test_results/{resultId}", region: US_REGION, timeoutSeconds: 300, memory: "256MiB", maxInstances: 10 },
    async (event) => {
        const after = event.data?.after.data();
        const before = event.data?.before.data();

        if (!after || !before) return;

        const isNowPaid = (after.status === 'paid' || after.status === 'processing');
        const wasNotPaid = (before.status !== 'paid' && before.status !== 'processing');

        if ((isNowPaid && wasNotPaid) || (after.status === 'processing' && !after.aiAnalysis && !after.scores)) {
            await handleTestProcessing(after, event.params.resultId);
        }
    }
);

async function handleTestProcessing(data: any, resultId: string) {
    const testId = data.testId;

    logger.info(`Dispatcher: Processing Result ${resultId} for Test ${testId}`);

    if (testId === 'complex_analysis_v1') {
        await runComplexAnalysisLogic(data, resultId);
    } else {
        await runStandardTestAnalysis(data, resultId);
    }
}

export const forceGenerateAnalysis = onCall({ region: US_REGION, memory: "256MiB", maxInstances: 10 }, async (request) => {
    if (!request.auth) {
        throw new HttpsError("unauthenticated", "Tizimga kiring.");
    }

    const { resultId, languageCode } = request.data;

    const docRef = db.collection("test_results").doc(resultId);
    const docSnap = await docRef.get();

    if (!docSnap.exists) {
        throw new HttpsError("not-found", "Natija topilmadi.");
    }

    const data = docSnap.data();
    if (!data) throw new HttpsError("not-found", "Data bo'sh.");

    if (data.userId !== request.auth.uid) {
        throw new HttpsError("permission-denied", "Ruxsat yo'q.");
    }

    try {
        data.languageCode = languageCode;

        let resultText = "";

        if (data.testId === 'complex_analysis_v1') {
            resultText = await runComplexAnalysisLogic(data, resultId);
        } else {
            await runStandardTestAnalysis(data, resultId);
            resultText = "Success";
        }

        return { success: true, message: resultText };

    } catch (error: any) {
        logger.error("Force Gen Error:", error);

        await docRef.update({
            status: "failed",
            debug_errorDetails: error.message
        });

        throw new HttpsError("internal", error.message || "Kutilmagan xatolik.");
    }
});

export const createSubAdmin = onCall({ region: US_REGION, memory: "256MiB", maxInstances: 5 }, async (request) => {
  const SUPER_ADMIN_EMAIL = "prolab@prolab.uz";

  if (!request.auth || request.auth.token.email !== SUPER_ADMIN_EMAIL) {
     throw new HttpsError("permission-denied", "Permission denied");
  }

  const { email, password, fullName, permissions } = request.data;

  if (!email || !password || !permissions) {
    throw new HttpsError("invalid-argument", "Invalid arguments");
  }

  try {
    const userRecord = await admin.auth().createUser({
      email,
      password,
      displayName: fullName,
    });

    await admin.auth().setCustomUserClaims(userRecord.uid, {
      admin: true,
      access: permissions
    });

    await db.collection("admins").doc(email.toLowerCase()).set({
      uid: userRecord.uid,
      email: email.toLowerCase(),
      fullName: fullName,
      permissions: permissions,
      role: 'admin',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      createdBy: request.auth.uid
    });

    return { message: "Success" };

  } catch (error: any) {
    if (error.code === 'auth/email-already-exists') {
        throw new HttpsError("already-exists", "Email exists");
    }
    throw new HttpsError("internal", error.message);
  }
});

export const deleteSubAdmin = onCall({ region: US_REGION, memory: "256MiB", maxInstances: 5 }, async (request) => {
    const SUPER_ADMIN_EMAIL = "prolab@prolab.uz";

    if (!request.auth || request.auth.token.email !== SUPER_ADMIN_EMAIL) {
        throw new HttpsError("permission-denied", "Permission denied");
    }

    const { targetUid } = request.data;

    if (targetUid === request.auth.uid) {
        throw new HttpsError("invalid-argument", "Cannot delete self");
    }

    try {
        const userRecord = await admin.auth().getUser(targetUid);
        const email = userRecord.email;

        await admin.auth().deleteUser(targetUid);

        if (email) {
            await db.collection("admins").doc(email.toLowerCase()).delete();
        }

        return { message: "Deleted" };
    } catch (e: any) {
        throw new HttpsError("internal", e.message);
    }
});

export const requestDeletionCode = onCall({
    region: US_REGION,
    cors: true,
    memory: "256MiB",
    maxInstances: 5
}, async (request) => {
    const { email } = request.data;

    let userRecord;
    try {
        userRecord = await admin.auth().getUserByEmail(email);
    } catch (e) {
        throw new HttpsError("not-found", "User not found");
    }

    const userDoc = await db.collection("users").doc(userRecord.uid).get();
    if (!userDoc.exists || !userDoc.data()?.fcmToken) {
        throw new HttpsError("failed-precondition", "Token missing");
    }

    const fcmToken = userDoc.data()?.fcmToken;
    const code = Math.floor(100000 + Math.random() * 900000).toString();

    await db.collection("deletion_requests").doc(email).set({
        code: code,
        uid: userRecord.uid,
        expiresAt: Date.now() + 5 * 60 * 1000
    });

    const message = {
        token: fcmToken,
        notification: {
            title: "Akkountni o'chirish kodi",
            body: `Sizning tasdiqlash kodingiz: ${code}`,
        },
        data: {
            type: "deletion_code",
            code: code
        }
    };

    try {
        await admin.messaging().send(message);
        return { success: true, message: "Code sent" };
    } catch (e) {
        console.error("FCM Error:", e);
        throw new HttpsError("internal", "Send failed");
    }
});

export const confirmDeletion = onCall({
    region: US_REGION,
    cors: true,
    memory: "256MiB",
    maxInstances: 5
}, async (request) => {
    const { email, code } = request.data;

    const docRef = db.collection("deletion_requests").doc(email);
    const docSnap = await docRef.get();

    if (!docSnap.exists) {
        throw new HttpsError("invalid-argument", "Invalid request");
    }

    const data = docSnap.data();
    if (data?.code !== code) {
        throw new HttpsError("invalid-argument", "Invalid code");
    }

    if (Date.now() > data?.expiresAt) {
        throw new HttpsError("invalid-argument", "Expired");
    }

    const uid = data?.uid;
    try {
        await admin.auth().deleteUser(uid);
        await db.collection("users").doc(uid).delete();
        await docRef.delete();

        return { success: true, message: "Deleted" };
    } catch (e: any) {
        throw new HttpsError("internal", e.message);
    }
});

export const onTestDeleted = onDocumentDeleted({ document: "tests/{testId}", region: US_REGION, memory: "256MiB", maxInstances: 5 }, async (event) => {
  const testId = event.params.testId;
  const path = `tests/${testId}/questions`;
  const snapshot = await db.collection(path).get();
  if (snapshot.empty) return;
  const batch = db.batch();
  snapshot.docs.forEach((doc) => batch.delete(doc.ref));
  await batch.commit();
});

export const onContentDeleted = onDocumentDeleted({ document: "{collectionId}/{docId}", region: US_REGION, memory: "256MiB", maxInstances: 5 }, async (event) => {
    const collectionId = event.params.collectionId;
    const data = event.data?.data();

    if (!data || !data.imageUrl) return;

    if (collectionId !== "news" && collectionId !== "professions" && collectionId !== "universities") {
        return;
    }

    const imageUrl = data.imageUrl as string;

    try {
        const fileRef = storage.bucket().file(imageUrl.split(storage.bucket().name + "/")[1].split("?")[0]);
        await fileRef.delete();
    } catch (error) {
        console.error("Image deletion error:", error);
    }
});

export const sendNotificationOnNewNews = onDocumentCreated({ document: "news/{newsId}", region: US_REGION, memory: "256MiB", maxInstances: 5 }, async (event) => {
  const newsData = event.data?.data();
  if (!newsData || !newsData.isPublished) return;

  const title = newsData.title?.uz || "Yangi Yangilik!";
  const content = newsData.content?.uz || "Batafsil ma'lumot uchun bosing.";

  const payload = {
    notification: {
      title: title,
      body: content.substring(0, 100),
    },
    data: {
        click_action: "FLUTTER_NOTIFICATION_CLICK",
        type: "news",
        newsId: event.params.newsId
    },
  };

  try {
      await admin.messaging().send({ topic: "news", ...payload });
  } catch (e) {
      console.error("Notification Error:", e);
  }
});