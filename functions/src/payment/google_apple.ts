import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";
import { GoogleAuth } from "google-auth-library";
import axios from 'axios';

const US_REGION = "us-central1";
const APPLE_SHARED_SECRET = process.env.APPLE_SHARED_SECRET;

export const verifyGooglePurchase = onCall({ region: US_REGION, memory: "256MiB", maxInstances: 10 }, async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "Foydalanuvchi tizimga kirmagan.");

    const { packageName, productId, purchaseToken, resultId, platform } = request.data;

    if (platform === 'ios') {
        return await verifyApple(purchaseToken, resultId, productId);
    } else {
        return await verifyAndroid(packageName, productId, purchaseToken, resultId);
    }
});

async function verifyAndroid(packageName: string, productId: string, purchaseToken: string, resultId: string) {
    const db = admin.firestore();

    try {
        const auth = new GoogleAuth({ scopes: ["https://www.googleapis.com/auth/androidpublisher"] });
        const authClient = await auth.getClient();
        const url = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${packageName}/purchases/products/${productId}/tokens/${purchaseToken}`;

        const res: any = await authClient.request({ url });

        if (res.data && res.data.purchaseState === 0) {
            await db.collection("test_results").doc(resultId).update({
                status: "processing",
                paymentSource: "google_play",
                paymentDetails: res.data,
                paidAt: admin.firestore.FieldValue.serverTimestamp()
            });
            return { status: "success" };
        } else {
            throw new HttpsError("invalid-argument", "Google: To'lov tasdiqlanmadi yoki bekor qilingan.");
        }
    } catch (error: any) {
        console.error("Google Verify Error:", error);
        throw new HttpsError("internal", "Google API xatosi: " + error.message);
    }
}

async function verifyApple(receiptData: string, resultId: string, productId: string) {
    const db = admin.firestore();

    if (!APPLE_SHARED_SECRET) {
        throw new HttpsError("failed-precondition", "Serverda Apple Shared Secret sozlanmagan.");
    }

    try {
        let appleUrl = "https://buy.itunes.apple.com/verifyReceipt";
        let response = await axios.post(appleUrl, {
            "receipt-data": receiptData,
            "password": APPLE_SHARED_SECRET,
            "exclude-old-transactions": true
        });

        if (response.data.status === 21007) {
            appleUrl = "https://sandbox.itunes.apple.com/verifyReceipt";
            response = await axios.post(appleUrl, {
                "receipt-data": receiptData,
                "password": APPLE_SHARED_SECRET,
                "exclude-old-transactions": true
            });
        }

        if (response.data.status === 0) {
            const receipt = response.data.receipt;
            const inApp = receipt.in_app;
            const hasPurchased = inApp.some((item: any) => item.product_id === productId);

            if (hasPurchased) {
                await db.collection("test_results").doc(resultId).update({
                    status: "processing",
                    paymentSource: "apple_store",
                    paymentDetails: response.data,
                    paidAt: admin.firestore.FieldValue.serverTimestamp()
                });
                return { status: "success" };
            } else {
                 throw new HttpsError("invalid-argument", "Apple: Ushbu mahsulot uchun to'lov topilmadi.");
            }
        } else {
            throw new HttpsError("invalid-argument", `Apple Verify Error Code: ${response.data.status}`);
        }

    } catch (error: any) {
        console.error("Apple Verify Error:", error);
        throw new HttpsError("internal", "Apple API xatosi: " + error.message);
    }
}