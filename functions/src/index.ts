import * as admin from "firebase-admin";
import * as functions from "firebase-functions";
import {
  GoogleGenerativeAI,
  HarmBlockThreshold,
  HarmCategory,
} from "@google/generative-ai";

admin.initializeApp();
const db = admin.firestore();

// ─── Rate Limiting ────────────────────────────────────────────────────────
const DAILY_LIMIT_PER_USER = 20; // Kullanıcı başına günlük maksimum AI çağrısı

async function checkRateLimit(uid: string): Promise<void> {
  const today = new Date().toISOString().split("T")[0]; // "YYYY-MM-DD"
  const rateLimitRef = db
    .collection("_rateLimits")
    .doc(`${uid}_${today}`);

  const result = await db.runTransaction(async (tx) => {
    const doc = await tx.get(rateLimitRef);
    const count: number = doc.exists ? (doc.data()!.count as number) : 0;
    if (count >= DAILY_LIMIT_PER_USER) return false;
    tx.set(
      rateLimitRef,
      {count: count + 1, uid, date: today},
      {merge: true}
    );
    return true;
  });

  if (!result) {
    throw new functions.https.HttpsError(
      "resource-exhausted",
      "Günlük AI sorgu limitine ulaştınız. Yarın tekrar deneyin."
    );
  }
}

// API anahtarı Firebase Functions ortam değişkeninden okunur.
// Deploy: firebase functions:config:set gemini.api_key="YOUR_KEY"
// Ya da Google Cloud Secret Manager kullanılabilir.
function getGeminiClient(): GoogleGenerativeAI {
  const apiKey = process.env.GEMINI_API_KEY ?? functions.config().gemini?.api_key;
  if (!apiKey) throw new functions.https.HttpsError(
    "failed-precondition",
    "Gemini API anahtarı yapılandırılmamış."
  );
  return new GoogleGenerativeAI(apiKey);
}

const SAFETY_DISCLAIMER =
  "⚠️ Bu bilgi yalnızca genel bilgi amaçlıdır ve tıbbi tavsiye niteliği taşımaz. " +
  "Lütfen doktorunuza veya eczacınıza danışın.";

const SAFETY_SETTINGS = [
  {category: HarmCategory.HARM_CATEGORY_DANGEROUS_CONTENT, threshold: HarmBlockThreshold.BLOCK_ONLY_HIGH},
  {category: HarmCategory.HARM_CATEGORY_HARASSMENT, threshold: HarmBlockThreshold.BLOCK_MEDIUM_AND_ABOVE},
  {category: HarmCategory.HARM_CATEGORY_HATE_SPEECH, threshold: HarmBlockThreshold.BLOCK_MEDIUM_AND_ABOVE},
  {category: HarmCategory.HARM_CATEGORY_SEXUALLY_EXPLICIT, threshold: HarmBlockThreshold.BLOCK_MEDIUM_AND_ABOVE},
];

// ─── Koşul 1 & 3: İlaç Etkileşim Kontrolü ─────────────────────────────────

export const checkDrugInteraction = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError("unauthenticated", "Kimlik doğrulama gerekli.");
    }
    // App Check — sadece gerçek SmartDoz uygulamasından gelen istekleri kabul et
    if (context.app == undefined) {
      throw new functions.https.HttpsError("failed-precondition", "App Check doğrulaması başarısız.");
    }
    await checkRateLimit(context.auth.uid);

    const {newMedId, newMedName, existingMedIds, existingMedNames} = data as {
      newMedId: string;
      newMedName: string;
      existingMedIds: string[];
      existingMedNames: string[];
    };

    if (!newMedId || !newMedName) {
      throw new functions.https.HttpsError("invalid-argument", "İlaç bilgileri eksik.");
    }

    // Önbellek kontrolü
    const allIds = [newMedId, ...existingMedIds].sort();
    const cacheId = allIds.join("_");
    const cacheRef = db.collection("interactions").doc(cacheId);
    const cached = await cacheRef.get();

    if (cached.exists) {
      const d = cached.data()!;
      // TTL kontrolü
      if (!d.expiresAt || d.expiresAt.toDate() > new Date()) {
        return {id: cacheId, ...d};
      }
    }

    // Gemini Flash çağrısı
    const genAI = getGeminiClient();
    const model = genAI.getGenerativeModel({
      model: "gemini-1.5-flash",
      safetySettings: SAFETY_SETTINGS,
      generationConfig: {
        maxOutputTokens: 512,
        temperature: 0.3,
      },
    });

    const existingList = existingMedNames.length > 0
      ? existingMedNames.join(", ")
      : "mevcut ilaç yok";

    const prompt = `
Sen bir ilaç bilgi asistanısın. Yalnızca genel bilgi verirsin; tıbbi tavsiye vermezsin.

Yeni eklenen ilaç: "${newMedName}"
Mevcut ilaçlar: ${existingList}

Şu formatta JSON yanıt ver (başka hiçbir şey yazma):
{
  "warningLevel": "none" | "low" | "high",
  "summary": "Türkçe, 2-3 cümle, bilgilendirici ve ihtiyatlı dil. Kesinlik ifadesi kullanma."
}

Kurallar:
- "none": Bilinen anlamlı bir etkileşim yok veya yeterli veri yok
- "low": Dikkat edilmesi önerilen olası bir etkileşim var
- "high": Birlikte kullanımda dikkat gerektiren belgelenmiş etkileşim var
- ASLA "güvenli" veya "tehlikeli" gibi kesin yargılar kullanma
- ASLA ilaç alma/almama yönünde talimat verme
`.trim();

    let warningLevel = "none";
    let summaryText = "";

    try {
      const result = await model.generateContent(prompt);
      const text = result.response.text().trim();
      // JSON bloğunu ayıkla
      const jsonMatch = text.match(/\{[\s\S]*\}/);
      if (jsonMatch) {
        const parsed = JSON.parse(jsonMatch[0]);
        warningLevel = parsed.warningLevel ?? "none";
        summaryText = parsed.summary ?? "";
      } else {
        summaryText = text;
      }
    } catch (err) {
      functions.logger.error("Gemini çağrısı başarısız:", err);
      summaryText = "Etkileşim bilgisi şu an alınamadı.";
    }

    const aiMessage = `${summaryText}\n\n${SAFETY_DISCLAIMER}`;

    const interactionData = {
      medIds: allIds,
      warningLevel,
      provider: "gemini_flash",
      aiMessage,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      expiresAt: admin.firestore.Timestamp.fromDate(
        new Date(Date.now() + 30 * 24 * 60 * 60 * 1000) // 30 gün
      ),
    };

    await cacheRef.set(interactionData);

    return {id: cacheId, ...interactionData};
  }
);

// ─── Koşul 2: Zaman Çakışması Etkileşim Kontrolü ──────────────────────────

export const checkConflictInteraction = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError("unauthenticated", "Kimlik doğrulama gerekli.");
    }
    if (context.app == undefined) {
      throw new functions.https.HttpsError("failed-precondition", "App Check doğrulaması başarısız.");
    }
    await checkRateLimit(context.auth.uid);

    const {medIdA, medNameA, medIdB, medNameB, timeDiffMinutes} = data as {
      medIdA: string;
      medNameA: string;
      medIdB: string;
      medNameB: string;
      timeDiffMinutes: number;
    };

    // Önbellek kontrolü
    const sortedIds = [medIdA, medIdB].sort();
    const cacheId = sortedIds.join("_");
    const cacheRef = db.collection("interactions").doc(cacheId);
    const cached = await cacheRef.get();

    if (cached.exists) {
      const d = cached.data()!;
      if (!d.expiresAt || d.expiresAt.toDate() > new Date()) {
        return {id: cacheId, ...d};
      }
    }

    // Gemini Flash çağrısı
    const genAI = getGeminiClient();
    const model = genAI.getGenerativeModel({
      model: "gemini-1.5-flash",
      safetySettings: SAFETY_SETTINGS,
      generationConfig: {
        maxOutputTokens: 400,
        temperature: 0.3,
      },
    });

    const prompt = `
Sen bir ilaç bilgi asistanısın. Yalnızca genel bilgi verirsin; tıbbi tavsiye vermezsin.

İki ilaç birbirine yakın zamanda (${timeDiffMinutes} dakika fark) alınmak üzere zamanlanmış:
- İlaç A: "${medNameA}"
- İlaç B: "${medNameB}"

Şu formatta JSON yanıt ver (başka hiçbir şey yazma):
{
  "warningLevel": "none" | "low" | "high",
  "summary": "Türkçe, 2-3 cümle, bu iki ilacın kısa aralıkla birlikte alınmasına dair genel bilgi."
}

Kurallar:
- ASLA "güvenli" veya "tehlikeli" gibi kesin yargılar kullanma
- ASLA ilaç alma/almama yönünde talimat verme
- İhtiyatlı, bilgilendirici dil kullan
`.trim();

    let warningLevel = "none";
    let summaryText = "";

    try {
      const result = await model.generateContent(prompt);
      const text = result.response.text().trim();
      const jsonMatch = text.match(/\{[\s\S]*\}/);
      if (jsonMatch) {
        const parsed = JSON.parse(jsonMatch[0]);
        warningLevel = parsed.warningLevel ?? "none";
        summaryText = parsed.summary ?? "";
      } else {
        summaryText = text;
      }
    } catch (err) {
      functions.logger.error("Gemini conflict çağrısı başarısız:", err);
      summaryText = "Etkileşim bilgisi şu an alınamadı.";
    }

    const aiMessage = `${summaryText}\n\n${SAFETY_DISCLAIMER}`;

    const interactionData = {
      medIds: sortedIds,
      warningLevel,
      provider: "gemini_flash",
      aiMessage,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      expiresAt: admin.firestore.Timestamp.fromDate(
        new Date(Date.now() + 30 * 24 * 60 * 60 * 1000)
      ),
    };

    await cacheRef.set(interactionData);

    return {id: cacheId, ...interactionData};
  }
);

// ─── Prospektüs Özetleme ───────────────────────────────────────────────────

export const getMedicationSummary = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError("unauthenticated", "Kimlik doğrulama gerekli.");
    }
    if (context.app == undefined) {
      throw new functions.https.HttpsError("failed-precondition", "App Check doğrulaması başarısız.");
    }
    await checkRateLimit(context.auth.uid);

    const {medId, medName, dosage, frequency} = data as {
      medId: string;
      medName: string;
      dosage: string;
      frequency: string;
    };

    if (!medId || !medName) {
      throw new functions.https.HttpsError("invalid-argument", "İlaç bilgileri eksik.");
    }

    // Önbellek kontrolü
    const cacheRef = db.collection("ai_summaries").doc(medId);
    const cached = await cacheRef.get();

    if (cached.exists) {
      const d = cached.data()!;
      if (!d.expiresAt || d.expiresAt.toDate() > new Date()) {
        return {
          provider: d.provider,
          summaryText: d.summaryText,
          disclaimer: d.disclaimer,
        };
      }
    }

    // Gemini Flash çağrısı — token bütçeli, yapılandırılmış çıktı
    const genAI = getGeminiClient();
    const model = genAI.getGenerativeModel({
      model: "gemini-1.5-flash",
      safetySettings: SAFETY_SETTINGS,
      generationConfig: {
        maxOutputTokens: 600,
        temperature: 0.2,
      },
    });

    const prompt = `
Sen bir ilaç bilgi asistanısın. Karmaşık tıbbi metinleri anlaşılır Türkçeye çevirirsin.
Yalnızca genel bilgi verirsin; tıbbi tavsiye vermezsin.

İlaç: "${medName}"
Doz: "${dosage}"
Kullanım sıklığı: "${frequency}"

Bu ilaç hakkında kullanıcı dostu, anlaşılır bir özet yaz.
Şu formatta JSON yanıt ver (başka hiçbir şey yazma):
{
  "sections": {
    "ne_icin": "Bu ilacın ne için kullanıldığı (1-2 cümle, basit dil)",
    "nasil_calisir": "Genel etki mekanizması (1 cümle, teknik terim kullanma)",
    "dikkat_edilecekler": "Genel dikkat noktaları (2-3 madde, ihtiyatlı dil)"
  }
}

Kurallar:
- Kesinlik ifadesi kullanma ("kesinlikle", "mutlaka", "tehlikeli" vb.)
- Klinik tanı veya tedavi talimatı verme
- Basit, anlaşılır Türkçe kullan
`.trim();

    let summaryText = "";

    try {
      const result = await model.generateContent(prompt);
      const text = result.response.text().trim();
      const jsonMatch = text.match(/\{[\s\S]*\}/);
      if (jsonMatch) {
        const parsed = JSON.parse(jsonMatch[0]);
        const s = parsed.sections ?? {};
        summaryText = [
          s.ne_icin ? `📋 Ne İçin Kullanılır:\n${s.ne_icin}` : "",
          s.nasil_calisir ? `⚙️ Nasıl Çalışır:\n${s.nasil_calisir}` : "",
          s.dikkat_edilecekler ? `⚠️ Dikkat Edilecekler:\n${s.dikkat_edilecekler}` : "",
        ]
          .filter(Boolean)
          .join("\n\n");
      } else {
        summaryText = text;
      }
    } catch (err) {
      functions.logger.error("Gemini summary çağrısı başarısız:", err);
      summaryText = `"${medName}" için özet bilgi şu an alınamadı.`;
    }

    const responseData = {
      provider: "gemini_flash",
      summaryText,
      disclaimer: SAFETY_DISCLAIMER,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      expiresAt: admin.firestore.Timestamp.fromDate(
        new Date(Date.now() + 90 * 24 * 60 * 60 * 1000) // 90 gün
      ),
    };

    // Önbelleğe yaz (uid olmadan — medId bazlı paylaşımlı önbellek)
    await cacheRef.set(responseData);

    return {
      provider: responseData.provider,
      summaryText: responseData.summaryText,
      disclaimer: responseData.disclaimer,
    };
  }
);
