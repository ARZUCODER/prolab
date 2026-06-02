import * as admin from "firebase-admin";
import * as logger from "firebase-functions/logger";
import { GoogleGenerativeAI, HarmCategory, HarmBlockThreshold } from "@google/generative-ai";

interface AnswerMap { [key: string]: string | number; }
interface Question {
    id: string;
    scale?: string;
    keyed?: string;
    correctAnswer?: string;
    options?: any[];
    [key: string]: unknown;
}
interface Scores { [key: string]: number; }

const calculateRiasecScores = (answers: AnswerMap, questions: Question[]): Scores => {
  const scores: Scores = { R: 0, I: 0, A: 0, S: 0, E: 0, C: 0 };

  for (const question of questions) {
    const scale = question.scale ? question.scale.trim().toUpperCase() : null;
    const answerVal = answers[question.id];
    let points = 0;

    if (typeof answerVal === 'number') {
        points = answerVal;
    } else if (typeof answerVal === 'string') {
        const lowerVal = answerVal.trim().toLowerCase();
        if (lowerVal === 'yes' || lowerVal === 'ha' || lowerVal === 'true' || lowerVal === 'awa' || lowerVal === 'da') points = 1;
        else points = Number(answerVal) || 0;
    }

    if (scale && scores[scale] !== undefined) {
      scores[scale] += points;
    }
  }
  return scores;
};

const calculateEysenckScores = (answers: AnswerMap, questions: Question[]): Scores => {
  const scores: Scores = { E: 0, N: 0, L: 0 };

  for (const question of questions) {
    const userAnswer = answers[question.id];
    if (userAnswer === undefined || userAnswer === null) continue;

    const scale = question.scale ? question.scale.trim().toUpperCase() : null;
    const keyed = question.keyed ? question.keyed.trim().toUpperCase() : null;

    const valStr = String(userAnswer).trim().toLowerCase();

    const isYes = valStr === "yes" || valStr === "ha" || valStr === "awa" || valStr === "da" || valStr === "true" || valStr === "1";
    const isNo = valStr === "no" || valStr === "yo'q" || valStr === "yoq" || valStr === "yaq" || valStr === "net" || valStr === "false" || valStr === "0";

    if (!keyed || !scale) continue;

    if ((isYes && keyed === "Y") || (isNo && keyed === "N")) {
      if (scores[scale] !== undefined) {
        scores[scale]++;
      }
    }
  }
  return scores;
};

const calculateIqScores = (answers: AnswerMap, questions: Question[]): Scores => {
  let correctAnswers = 0;

  for (const question of questions) {
    const userAnswer = answers[question.id];
    if (userAnswer === undefined || userAnswer === null) continue;

    const valStr = String(userAnswer).trim().toUpperCase();
    const correctVal = question.correctAnswer ? String(question.correctAnswer).trim().toUpperCase() : null;

    if (correctVal && valStr === correctVal) {
        correctAnswers++;
    } else if (question.options && Array.isArray(question.options)) {
        const selectedOption = question.options.find((opt: any) =>
            String(opt.value).trim().toUpperCase() === valStr ||
            (opt.text?.uz && String(opt.text.uz).trim().toUpperCase() === valStr)
        );
        if (selectedOption) {
             if (selectedOption.value == 1 || selectedOption.isCorrect === true) {
                 correctAnswers++;
             }
        }
    }
  }

  return { correctAnswers: correctAnswers, totalQuestions: questions.length };
};

const formatScoresForPrompt = (scores: Scores, testType: string): string => {
  let formattedString = "User test results:\n";

  if (testType === "riasec") {
    const sortedScores = Object.entries(scores).sort(([, a], [, b]) => b - a).map(([key]) => key);
    const hollandCode = sortedScores.slice(0, 3).join("");
    formattedString += `Holland Code: ${hollandCode}\n`;
    formattedString += Object.entries(scores).map(([key, value]) => `- ${key}: ${value}`).join("\n");
  } else if (testType === "eysenck") {
    formattedString += Object.entries(scores).map(([key, value]) => `- ${key}: ${value}`).join("\n");
  } else if (testType === "iq") {
    const { correctAnswers, totalQuestions } = scores;
    const percentage = totalQuestions > 0 ? ((correctAnswers / totalQuestions) * 100).toFixed(0) : "0";
    formattedString += `Percentage: ${percentage}%\nCorrect: ${correctAnswers}/${totalQuestions}`;
  }
  return formattedString;
};

const callGenerativeAI = async (apiKey: string, modelName: string, prompt: string) => {
  const genAI = new GoogleGenerativeAI(apiKey);
  const model = genAI.getGenerativeModel({
    model: modelName,
    generationConfig: { temperature: 0.7, topP: 1, topK: 1 },
    safetySettings: [
        { category: HarmCategory.HARM_CATEGORY_HARASSMENT, threshold: HarmBlockThreshold.BLOCK_NONE },
        { category: HarmCategory.HARM_CATEGORY_HATE_SPEECH, threshold: HarmBlockThreshold.BLOCK_NONE },
        { category: HarmCategory.HARM_CATEGORY_SEXUALLY_EXPLICIT, threshold: HarmBlockThreshold.BLOCK_NONE },
        { category: HarmCategory.HARM_CATEGORY_DANGEROUS_CONTENT, threshold: HarmBlockThreshold.BLOCK_NONE },
    ],
  });
  const result = await model.generateContent(prompt);
  const response = await result.response;
  return response.text();
};

export const runStandardTestAnalysis = async (data: any, resultId: string) => {
    const db = admin.firestore();
    const resultRef = db.collection("test_results").doc(resultId);
    const { testId, answers } = data;

    if (testId === 'complex_analysis_v1') return;

    logger.info(`Standard AI Processing started for: ${resultId}`);

    try {
        await resultRef.update({ status: "processing_ai" });

        const testDoc = await db.collection("tests").doc(testId).get();
        if (!testDoc.exists) throw new Error("Test not found");

        const testData = testDoc.data();
        const testType = testData?.testType || "riasec";

        const questionsSnap = await db.collection("tests").doc(testId).collection("questions").get();
        const questions: any[] = questionsSnap.docs.map(d => ({ id: d.id, ...d.data() }));

        let scores: any = {};
        if (testType === "riasec") scores = calculateRiasecScores(answers, questions);
        else if (testType === "eysenck") scores = calculateEysenckScores(answers, questions);
        else if (testType === "iq") scores = calculateIqScores(answers, questions);

        const userLang = data.languageCode || 'uz';
        let promptTemplate = "";

        if (testData?.aiConfig?.prompts) {
            promptTemplate = testData.aiConfig.prompts[userLang] || testData.aiConfig.prompts['uz'];
        }
        if (!promptTemplate) promptTemplate = "Natijalarni tahlil qiling.";

        const formattedScores = formatScoresForPrompt(scores, testType);
        const finalPrompt = `${promptTemplate}\n\n[USER RESULT]:\n${formattedScores}\n\nAnswer strictly in ${userLang} language.`;

        await resultRef.update({ scores, debug_sentPrompt: finalPrompt });

        const apiKey = testData?.aiConfig?.primaryApiKey;
        if (!apiKey) {
             logger.warn("API Key missing via Test Config.");
             await resultRef.update({
                status: "completed",
                aiAnalysis: "AI tahlili uchun API kaliti sozlanmagan, lekin ballaringiz hisoblandi.",
                completedAt: admin.firestore.FieldValue.serverTimestamp()
            });
            return;
        }

        const modelName = testData?.aiConfig?.primaryModel || "gemini-2.5-flash";

        // O'zgartirish: Yordamchi funksiyadan foydalanamiz
        const aiAnalysis = await callGenerativeAI(apiKey, modelName, finalPrompt);

        await resultRef.update({
            status: "completed",
            aiAnalysis: aiAnalysis,
            completedAt: admin.firestore.FieldValue.serverTimestamp()
        });

        logger.info(`Standard Analysis DONE: ${resultId}`);

    } catch (error: any) {
        logger.error("Standard Analysis Error", error);
        await resultRef.update({
            status: "failed",
            debug_errorDetails: error.message
        });
    }
};