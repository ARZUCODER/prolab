import * as admin from "firebase-admin";
import { GoogleGenerativeAI } from "@google/generative-ai";
import * as logger from "firebase-functions/logger";

export const runComplexAnalysisLogic = async (data: any, resultId: string): Promise<string> => {
    const db = admin.firestore();
    const resultRef = db.collection("test_results").doc(resultId);

    logger.info(`Complex Analysis Direct Logic Started for: ${resultId}`);

    await resultRef.update({
        status: "processing_ai",
        updatedAt: admin.firestore.FieldValue.serverTimestamp()
    });

    const userId = data.userId;
    const languageCode = data.languageCode || 'uz';

    const configDoc = await db.collection("app_config").doc("complex_analysis").get();
    const appConfig = configDoc.data();

    const testDoc = await db.collection("tests").doc("complex_analysis_v1").get();
    const testConfig = testDoc.data();

    let apiKey = appConfig?.primaryApiKey || appConfig?.apiKey;
    if (!apiKey) {
        apiKey = testConfig?.aiConfig?.primaryApiKey || testConfig?.aiConfig?.apiKey;
    }

    if (!apiKey) {
        throw new Error("API Key serverda topilmadi.");
    }

    let promptTemplate = appConfig?.prompts?.[languageCode] || appConfig?.prompts?.['uz'];
    if (!promptTemplate) {
        promptTemplate = testConfig?.aiConfig?.prompts?.[languageCode] || testConfig?.aiConfig?.prompts?.['uz'];
    }

    if (!promptTemplate) {
        throw new Error(`Prompt shabloni topilmadi.`);
    }

    let rawModelName = appConfig?.primaryModel || testConfig?.aiConfig?.primaryModel || "gemini-2.5-flash";
    let modelName = rawModelName.toLowerCase().trim();

    if (modelName.includes("2.5") || modelName.includes("flash-lite") || modelName.includes(" ")) {
        modelName = "gemini-2.5-flash";
    }

    const resultsSnap = await db.collection("test_results")
        .where("userId", "==", userId)
        .where("status", "in", ["completed", "paid"])
        .orderBy("createdAt", "desc")
        .get();

    const testResults: any = {};

    for (const doc of resultsSnap.docs) {
        const rData = doc.data();
        if (rData.testId === 'complex_analysis_v1') continue;

        let testType = rData.testType;
        if (!testType) {
            const tDoc = await db.collection("tests").doc(rData.testId).get();
            testType = tDoc.data()?.testType || "unknown";
        }

        if (testType !== "unknown" && !testResults[testType]) {
            testResults[testType] = {
                scores: rData.scores,
                date: rData.createdAt ? rData.createdAt.toDate().toISOString() : "Noma'lum"
            };
        }
    }

    if (!testResults['riasec']) {
        throw new Error("RIASEC testi topilmadi.");
    }

    let userDataString = "FOYDALANUVCHI NATIJALARI:\n";
    for (const [type, info] of Object.entries(testResults) as any) {
        userDataString += `\nTest Turi: ${type.toUpperCase()}\nBallar: ${JSON.stringify(info.scores)}\n`;
    }

    const finalPrompt = `${promptTemplate}\n\n${userDataString}\n\nIMPORTANT: Answer strictly in ${languageCode} language.`;

    const genAI = new GoogleGenerativeAI(apiKey);
    const model = genAI.getGenerativeModel({ model: modelName });

    try {
        const result = await model.generateContent(finalPrompt);
        const analysisText = result.response.text();

        if (!analysisText) {
            throw new Error("AI bo'sh javob qaytardi.");
        }

        await resultRef.update({
            aiAnalysis: analysisText,
            status: "completed",
            completedAt: admin.firestore.FieldValue.serverTimestamp(),
            debug_usedModel: modelName
        });

        return analysisText;

    } catch (aiError: any) {
        logger.error("AI Generation Error:", aiError);

        if (aiError.message?.includes("400") || aiError.message?.includes("model")) {
             throw new Error(`AI Model xatosi: '${modelName}' noto'g'ri. Admin to'g'rilashi kerak.`);
        }

        throw new Error("AI Serverda xatolik: " + aiError.message);
    }
};