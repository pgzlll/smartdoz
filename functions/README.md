# SmartDoz Cloud Functions — Phase 5 (Beklemede)

Bu klasör Blaze planı gerektirir. Şu an aktif değil.

## Mevcut Mimari (Spark Plan)
Gemini Flash API, Flutter client üzerinden `google_generative_ai` paketi ile
doğrudan çağrılıyor. API anahtarı `--dart-define=GEMINI_API_KEY=...` ile
build-time sabit olarak verilir.

## Blaze'e Geçince Aktif Etmek İçin
1. `firebase upgrade` ile Blaze'e geç
2. `cd functions && npm install`
3. `firebase functions:config:set gemini.api_key="AIzaSy..."`
4. `npm run deploy`
5. Flutter'da `GeminiAiDatasource` → `CloudFunctionAiDatasource` olarak değiştir
6. `pubspec.yaml`'a `cloud_functions: ^5.x` ekle

## Avantajlar (Blaze)
- API anahtarı sunucu tarafında → APK'dan çıkarılamaz
- Rate limiting Firestore tabanlı
- App Check ile sahte istemci koruması
