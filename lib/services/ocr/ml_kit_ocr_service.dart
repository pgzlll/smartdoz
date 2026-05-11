import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../domain/entities/ocr_result.dart';

/// On-device OCR servisi — Firebase Storage gerektirmez.
/// ML Kit ile cihazda metin okur, kural tabanlı alan ayrıştırması ve
/// Levenshtein fuzzy matching uygular.
///
/// Tezdeki Algoritma 3 (Fuzzy Matching) bu sınıfta uygulanmaktadır:
/// extractedValue, candidateDictionary karşılaştırılır → top-K adaylar döner.
class MlKitOcrService {
  MlKitOcrService._();
  static final MlKitOcrService instance = MlKitOcrService._();

  // ── Ana Metod ──────────────────────────────────────────────────────────────

  /// Verilen resim dosyasından ilaç bilgilerini çıkarır.
  /// [imagePath]: Cihaz üzerindeki resmin mutlak yolu.
  /// Döndürür: (ayrıştırılmış alanlar, ham OCR metni)
  Future<(OcrExtractedFields, String)> extractFromImage(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);

    try {
      final RecognizedText result = await recognizer.processImage(inputImage);
      final rawText = result.text;
      return (_parseFields(result, rawText), rawText);
    } finally {
      recognizer.close();
    }
  }

  /// Fuzzy matching uygular — tezdeki Algoritma 3.
  /// [extractedValue]: OCR ile çıkarılan ham değer.
  /// [candidateDictionary]: Karşılaştırma için aday listesi.
  /// [topK]: Döndürülecek maksimum aday sayısı.
  List<OcrFuzzyCandidate> fuzzyMatch({
    required String extractedValue,
    required List<String> candidateDictionary,
    int topK = 3,
  }) {
    final ranked = candidateDictionary.map((candidate) {
      final score = _levenshteinSimilarity(
        extractedValue.toLowerCase(),
        candidate.toLowerCase(),
      );
      return OcrFuzzyCandidate(candidate: candidate, score: score);
    }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    return ranked.take(topK).where((c) => c.score > 0.4).toList();
  }

  // ── Kural Tabanlı Alan Ayrıştırma ─────────────────────────────────────────

  // Form + üretici kelimeleri — bu satırlar ilaç adı değil
  static const _skipWords = {
    // İlaç formu
    'film', 'kapli', 'tablet', 'kapsul', 'surup', 'ampul', 'flakon',
    'draje', 'merhem', 'krem', 'jel', 'damla', 'sprey', 'forte',
    // Üretici/şirket
    'ticaret', 'sanayi', 'ilaclar', 'ilaclari', 'pharma', 'pharmaceut',
    'ltd', 'a.s', 'inc', 'corp', 'group', 'lab', 'recordati', 'sifar',
    // Kullanım talimatı
    'agiz', 'yolu', 'ile', 'alinir', 'kullanim', 'etkin', 'madde',
  };

  OcrExtractedFields _parseFields(RecognizedText result, String rawText) {
    // ML Kit her satır için bounding box yüksekliği veriyor.
    // Yazı boyutu büyük = ilaç adı (köşedeki üretici logosundan daha büyük)
    final linesWithHeight = <_OcrLine>[];
    for (final block in result.blocks) {
      for (final line in block.lines) {
        final text = line.text.trim();
        if (text.isEmpty) continue;
        linesWithHeight.add(_OcrLine(text, line.boundingBox.height.toDouble()));
      }
    }

    return OcrExtractedFields(
      name: _extractName(linesWithHeight),
      dosage: _extractDosage(rawText),
      frequency: _extractFrequency(rawText),
      schedule: _extractSchedule(rawText),
    );
  }

  /// İlaç adı — 3 aşamalı strateji:
  ///
  /// Aşama 1: Dozajla aynı satırda → dozajdan önceki kelime = ilaç adı
  ///          "Cabral® 400 mg" → "Cabral", "METPAMİD® 10 mg" → "Metpamid"
  ///
  /// Aşama 2: Dozaj ayrı satırda → EN BÜYÜK YAZILI satırı seç
  ///          (yazı yüksekliği font boyutu proxy'si)
  ///          "DOLOREX" büyük, "ABDİBRAHİM" küçük → DOLOREX kazanır
  ///
  /// Aşama 3: Yazı boyutu eşit → skip/üretici kelimeleri hariç ilk satır
  String? _extractName(List<_OcrLine> linesWithHeight) {
    final dosagePattern = RegExp(
      r'\d+(?:[.,]\d+)?\s*(?:mg|ml|mcg|g|iu)',
      caseSensitive: false,
    );

    // ── Aşama 1: Dozajla aynı satır ─────────────────────────────────────────
    for (final entry in linesWithHeight) {
      final line = entry.text;
      final match = dosagePattern.firstMatch(line);
      if (match == null || match.start == 0) continue;

      final beforeDosage = line.substring(0, match.start).trim();
      final cleaned = beforeDosage
          .replaceAll(RegExp(r'[®™°©\d]'), '')
          .replaceAll(RegExp(r'[^\w\s]'), ' ')
          .trim();

      if (cleaned.length < 2) continue;

      final words = cleaned
          .split(RegExp(r'\s+'))
          .where((w) => w.length >= 2)
          .toList();
      if (words.isEmpty) continue;

      final candidate = words.last;
      if (_skipWords.any((w) => candidate.toLowerCase().contains(w))) continue;

      return _titleCase(candidate);
    }

    // ── Aşama 2+3: En büyük fontlu, skip olmayan satır ───────────────────────
    // Yüksekliğe göre büyükten küçüğe sırala
    final sorted = [...linesWithHeight]
      ..sort((a, b) => b.height.compareTo(a.height));

    for (final entry in sorted) {
      final line = entry.text;
      if (dosagePattern.hasMatch(line)) continue;

      final letters = line.replaceAll(RegExp(r'[^a-zA-Z]'), '');
      if (letters.length < 2) continue;

      final wordCount = line.trim().split(RegExp(r'\s+')).length;
      if (wordCount > 4) continue;

      final lower = line.toLowerCase().replaceAll(RegExp(r'[^a-z]'), ' ');
      if (_skipWords.any((w) => lower.contains(w))) continue;

      return _titleCase(
        line.replaceAll(RegExp(r'[®™°©]'), '').trim(),
      );
    }

    return null;
  }

  /// Dozaj: "50 MG/500 MG", "500mg", "250 mg/5 ml" gibi kalıplar.
  /// Sayı ile birim arasında boşluk olabilir; bileşik dozaj (/) destekleniyor.
  String? _extractDosage(String text) {
    final pattern = RegExp(
      r'\d+(?:[.,]\d+)?\s*(?:mg|ml|mcg|g|iu)'
      r'(?:\s*/\s*\d+(?:[.,]\d+)?\s*(?:mg|ml|mcg|g|iu))?',
      caseSensitive: false,
    );
    final match = pattern.firstMatch(text);
    return match?.group(0)?.trim().toUpperCase();
  }

  /// Kullanım sıklığı — basılı ve el yazısı kalıplar.
  String? _extractFrequency(String text) {
    final patterns = [
      RegExp(r'\d+\s*[xX×]\s*\d+'),
      RegExp(r'g[uü]nde\s*\d+\s*(?:kez|defa|kere|tablet|kap[sş][uü]l)?',
          caseSensitive: false),
      RegExp(r'sabah\s*(?:ve\s*)?ak[sş]am', caseSensitive: false),
      RegExp(r'her\s*\d+\s*saatte?\s*bir', caseSensitive: false),
      RegExp(r'\d+\s*(?:kez|defa|kere)', caseSensitive: false),
    ];

    for (final p in patterns) {
      final m = p.firstMatch(text);
      if (m != null) return m.group(0)?.trim();
    }
    return null;
  }

  /// Kullanım saatleri: "08:00", "sabah"→08:00, "akşam"→20:00, "öğle"→12:00.
  List<String>? _extractSchedule(String text) {
    final times = <String>{};

    // Sayısal saat formatı: 08:00, 20:00
    final timePattern = RegExp(r'\b([01]?\d|2[0-3]):([0-5]\d)\b');
    for (final m in timePattern.allMatches(text)) {
      final h = m.group(1)!.padLeft(2, '0');
      final min = m.group(2)!;
      times.add('$h:$min');
    }

    // Anahtar kelimeler
    if (RegExp(r'\bsabah\b', caseSensitive: false).hasMatch(text)) {
      times.add('08:00');
    }
    if (RegExp(r'\böğle\b', caseSensitive: false).hasMatch(text)) {
      times.add('12:00');
    }
    if (RegExp(r'\bakşam\b', caseSensitive: false).hasMatch(text)) {
      times.add('20:00');
    }
    if (RegExp(r'\bgece\b', caseSensitive: false).hasMatch(text)) {
      times.add('22:00');
    }

    return times.isEmpty ? null : (times.toList()..sort());
  }

  // ── Levenshtein Benzerlik Skoru ────────────────────────────────────────────
  // Tez Algoritma 3: score = 1 - (editDistance / maxLength)

  double _levenshteinSimilarity(String a, String b) {
    if (a == b) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;

    final distance = _levenshteinDistance(a, b);
    final maxLen = a.length > b.length ? a.length : b.length;
    return 1.0 - (distance / maxLen);
  }

  int _levenshteinDistance(String a, String b) {
    final m = a.length;
    final n = b.length;
    final dp = List.generate(m + 1, (i) => List.filled(n + 1, 0));

    for (var i = 0; i <= m; i++) {
      dp[i][0] = i;
    }
    for (var j = 0; j <= n; j++) {
      dp[0][j] = j;
    }

    for (var i = 1; i <= m; i++) {
      for (var j = 1; j <= n; j++) {
        if (a[i - 1] == b[j - 1]) {
          dp[i][j] = dp[i - 1][j - 1];
        } else {
          dp[i][j] = 1 +
              [dp[i - 1][j], dp[i][j - 1], dp[i - 1][j - 1]]
                  .reduce((v, e) => v < e ? v : e);
        }
      }
    }
    return dp[m][n];
  }

  // ── Yardımcılar ────────────────────────────────────────────────────────────

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }

  /// Her kelimenin ilk harfini büyük yap: "DEXPADU" → "Dexpadu"
  String _titleCase(String s) {
    return s.split(RegExp(r'\s+')).map((w) => _capitalize(w)).join(' ');
  }
}

/// ML Kit satır verisi: metin + bounding box yüksekliği (font boyutu proxy)
class _OcrLine {
  const _OcrLine(this.text, this.height);
  final String text;
  final double height; // pixels — büyük = daha büyük yazı
}
