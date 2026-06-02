import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";
import * as admin from "firebase-admin";

const US_REGION = "us-central1";

export const createClickInvoice = onCall({ region: US_REGION, memory: "256MiB", maxInstances: 10 }, async (request) => {
    const db = admin.firestore();

    if (!request.auth) {
        throw new HttpsError("unauthenticated", "Foydalanuvchi tizimga kirmagan.");
    }

    const { resultId, amount, testId } = request.data;
    const userId = request.auth.uid;

    let userName = "Foydalanuvchi";
    try {
        const userDoc = await db.collection("users").doc(userId).get();
        if (userDoc.exists) {
            const userData = userDoc.data();
            userName = userData?.fullName || userData?.name || userName;
        }
    } catch (e) {
        logger.error("Foydalanuvchi ismini olishda xatolik:", e);
    }

    let testName = "Test";
    try {
        const testDoc = await db.collection("tests").doc(testId).get();
        if (testDoc.exists) {
            testName = testDoc.data()?.title?.uz || testName;
        }
    } catch(e) {
        logger.error("Test nomini olishda xatolik:", e);
    }

    const details = encodeURIComponent(JSON.stringify({ "Foydalanuvchi": userName, "Xizmat": testName }));
    const returnUrl = `prolab://prolab.uz/results/${resultId}`;

    const SERVICE_ID = process.env.CLICK_SERVICE_ID || "";
    const MERCHANT_ID = process.env.CLICK_MERCHANT_ID || "";

    const url = `https://my.click.uz/services/pay?service_id=${SERVICE_ID}&merchant_id=${MERCHANT_ID}&amount=${amount}&transaction_param=${resultId}&return_url=${returnUrl}&card_type=uzcard&details=${details}`;

    return { paymentUrl: url };
});