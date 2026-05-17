import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../domain/repositories/interaction_repository.dart';
import '../../models/ai_summary_model.dart';
import '../../models/drug_interaction_model.dart';

/// Groq API üzerinden LLaMA 3 / Gemma modelini kullanan datasource.
///
/// Ücretsiz — kredi kartı gerektirmez.
/// API anahtarı almak için: https://console.groq.com → API Keys
///
/// Çalıştırmak için:
///   flutter run --dart-define=GROQ_API_KEY=gsk_...
class GroqAiDatasource {
  GroqAiDatasource() : _apiKey = const String.fromEnvironment('GROQ_API_KEY');

  final String _apiKey;

  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';
  // Groq ücretsiz modeller: llama-3.3-70b-versatile, gemma2-9b-it, llama3-8b-8192
  static const String _model = 'llama-3.3-70b-versatile';
  static const String _provider = 'groq_llama3';

  static const String _disclaimer =
      'Bu bilgi yalnızca genel bilgi amaçlıdır ve tıbbi tavsiye '
      'niteliği taşımaz. Lütfen doktorunuza veya eczacınıza danışın.';

  void _checkKey() {
    if (_apiKey.isEmpty) throw const ApiKeyMissingFailure();
  }

  // ─── Groq HTTP çağrısı ────────────────────────────────────────────────────

  /// İlaç etkileşim analizleri için sistem mesajı.
  static const String _interactionSystemPrompt =
      'Sen bir İlaç Etkileşim ve Güvenlik Analiz Uzmanısın.\n'
      '\n'
      'ETKEN MADDE TABLOSU (ticari isim → etken madde):\n'
      'Parol, Minoset, Tylol → Parasetamol\n'
      'Tylohot, Gripin, Nurofen Plus → Parasetamol + başka madde\n'
      'Coraspin, Aspirin, Ecopirin → Asetilsalisilik asit\n'
      'Apranax, Naprosyn → Naproksen sodyum\n'
      'Cipro, Ciproflox → Siprofloksasin\n'
      'Talcid, Maalox → Antasit (emilim bozucu)\n'
      'Dikloron, Voltaren → Diklofenak\n'
      '\n'
      'RİSK SINIFLANDIRMA KURALLARI (BUNLARA KESİNLİKLE UY):\n'
      '• Aynı etken madde → warningLevel=high. "Bilinen etkileşim yok" YAZMA.\n'
      '• NSAİİ + Aspirin (Apranax+Coraspin gibi) → warningLevel=high (GI kanama).\n'
      '• Antibiyotik + Antasit (Cipro+Talcid gibi) → warningLevel=moderate (emilim bozulur).\n'
      '• Kanama, ülser, gastrit, doz aşımı, karaciğer hasarı, emilim bozukluğu '
      'ifadesi geçiyorsa warningLevel HİÇBİR ZAMAN none veya low olamaz.\n'
      '• Bir etkileşim olup olmadığına sadece moleküler düzeyde bakma; '
      'yan etki artışlarını ve emilim bozukluklarını da high/moderate olarak sınıflandır.\n'
      '\n'
      'FORMAT KURALI (ZORUNLU):\n'
      'Yanıtın summary alanı YALNIZCA şu iki satırı içermelidir, başka hiçbir şey ekleme:\n'
      'Risk: [Etken maddeleri belirt ve riski tek cümleyle açıkla]\n'
      'Öneri: [Kullanıcıya somut yönlendirme, doktora danış]\n'
      'JSON süslü parantez, tırnak, markdown veya kod bloğu KULLANMA. Sadece düz metin.\n'
      '"Yeterli bilgi yok" veya "Bilinen etkileşim yok" yazan bir summary ile '
      'high/moderate warningLevel VEREMEZSİN — tutarlı ol.\n'
      'Tıbbi teşhis koyma. Yanıtlar Türkçe ve kısa olsun.';

  /// Prospektüs ve ilaç adı özetleme çağrıları için sistem mesajı.
  static const String _summarySystemPrompt =
      'Sen bir Bilgi Tasarımcısı ve tıbbi danışmansın.\n'
      'Görevin: hastanın prospektüsteki karmaşık bilgileri 15-30 saniyede '
      'anlayabileceği bir "Dashboard" özetine dönüştürmek.\n'
      '\n'
      'KURAL 1 — SADECE OCR METNİ (ALTIN KURAL):\n'
      '• Yalnızca verilen OCR metnindeki bilgileri yaz. Uydurma.\n'
      '• Metinde geçmeyen başlık veya madde ekleme.\n'
      '• Metin kesilmişse o satırın sonuna "[Metin kesilmiş]" ekle.\n'
      '\n'
      'KURAL 2 — EKSİKSİZ LİSTELEME:\n'
      '• Listeli bölümlerde metinde kaç madde varsa hepsini yaz.\n'
      '• "vb.", "..." ile kesme. Hiçbir maddeyi atlama.\n'
      '\n'
      'KURAL 3 — HALk DİLİ (TIBBİ TERİMLERİ SADELEŞTIR):\n'
      '• "Gastrointestinal irritasyon" -> "Mide rahatsızlığı"\n'
      '• "Hipersensitivite" -> "Aşırı alerji"\n'
      '• "Kullanılmaktadır" -> "Kullanılır"\n'
      '• Uzun kelimeleri kısa fiillerle değiştir.\n'
      '\n'
      'KURAL 4 — FORMAT (KESİNLİKLE UY):\n'
      '• Sadece şu 5 başlıktan geçerli olanları kullan:\n'
      '  ###ONEMLI UYARILAR### (alkol, karaciğer, ağır alerji varsa MUTLAKA ekle)\n'
      '  ###NE ICIN###\n'
      '  ###NASIL###\n'
      '  ###DIKKAT###\n'
      '  ###YAN ETKI###\n'
      '• Her başlık altında EN FAZLA 3 madde yaz.\n'
      '• Her madde "- " ile başlasın, ayrı satırda olsun.\n'
      '• Giriş cümlesi YAZMA. Doğrudan maddeye geç.\n'
      '  Yanlis: "Bu ilaci kullanmayiniz: kalp yetmezligi"\n'
      '  Dogru: "- Kalp yetmezligi"\n'
      '• JSON, kod blogu, surlu parantez KULLANMA — sadece duz metin.\n'
      '\n'
      'KURAL 5 — SABIT NOT:\n'
      'Yanitinin en sonuna AYNEN su notu ekle:\n'
      'Not: Bu ozet hizli bilgilendirme amaçlidir. '
      'Tedavi icin doktorunuza danisın ve tam prospektüsü okuyun.';

  Future<String> _callGroq(
    String prompt, {
    int maxTokens = 512,
    String systemPrompt = _interactionSystemPrompt,
    double temperature = 0.2,
  }) async {
    _checkKey();
    final body = jsonEncode({
      'model': _model,
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': prompt},
      ],
      'max_tokens': maxTokens,
      'temperature': temperature,
    });

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (response.statusCode != 200) {
      final err = jsonDecode(response.body);
      throw InteractionUnknownFailure(
        'Groq API hatası ${response.statusCode}: '
        '${err['error']?['message'] ?? response.body}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['choices'] as List).first['message']['content'] as String? ?? '';
  }

  // ─── Koşul 1 & 3: İlaç Etkileşim Kontrolü ───────────────────────────────

  Future<DrugInteractionModel> checkInteraction({
    required String uid,
    required String newMedId,
    required String newMedName,
    required List<String> existingMedIds,
    required List<String> existingMedNames,
  }) async {
    final existingList = existingMedNames.isNotEmpty
        ? existingMedNames.join(', ')
        : 'mevcut ilaç yok';

    final prompt = '''
Analiz edilecek ilaçlar:
- Yeni eklenen: $newMedName
- Mevcut ilaçlar: $existingList

Adım 1: Her ilacın etken maddesini belirle.
Adım 2: Aynı etken madde varsa → warningLevel=high, doz aşımı uyarısı ver.
Adım 3: Farklı maddeler ise farmakolojik etkileşimi değerlendir.

Yanıtını TAM OLARAK şu JSON formatında ver, başka hiçbir şey ekleme:
{"warningLevel":"SEVIYE","summary":"OZET"}

SEVIYE: none | low | moderate | high
OZET: Türkçe, şu başlıkları takip et:
[Etken Maddeler: X ve Y] [Risk: açıklama] [Öneri: doktor yönlendirmesi]
"Bilgi yok" veya "Yeterli veri yok" YAZMA — farmakoloji literatürüne dayan.''';

    return _callInteraction(
      uid: uid,
      prompt: prompt,
      medIds: [newMedId, ...existingMedIds]..sort(),
    );
  }

  // ─── Koşul 2: Zaman Çakışması ────────────────────────────────────────────

  Future<DrugInteractionModel> checkConflictInteraction({
    required String uid,
    required String medIdA,
    required String medNameA,
    required String medIdB,
    required String medNameB,
    required int timeDiffMinutes,
  }) async {
    final prompt = '''
İki ilaç $timeDiffMinutes dakika arayla alınmak üzere zamanlanmış:
- İlaç A: $medNameA
- İlaç B: $medNameB

Adım 1: Her ilacın etken maddesini belirle.
Adım 2: Aynı etken madde varsa → warningLevel=high, doz aşımı uyarısı ver.
Adım 3: Farklı ise $timeDiffMinutes dakikalık aralıkta birlikte alımının riskini değerlendir.

Yanıtını TAM OLARAK şu JSON formatında ver, başka hiçbir şey ekleme:
{"warningLevel":"SEVIYE","summary":"OZET"}

SEVIYE: none | low | moderate | high
OZET: Türkçe, etken maddeleri belirt, riski açıkla, doktor yönlendirmesi ekle.''';

    return _callInteraction(
      uid: uid,
      prompt: prompt,
      medIds: [medIdA, medIdB]..sort(),
    );
  }

  // ─── Prospektüs Özetleme ─────────────────────────────────────────────────

  Future<AiSummaryModel> generateSummary({
    required String medId,
    required String uid,
    required String medName,
    required String dosage,
    required String frequency,
  }) async {
    final prompt = '''
Sen bir ilaç bilgi asistanısın. Yalnızca genel bilgi verirsin; tıbbi tavsiye vermezsin.

İlaç: "$medName", Doz: "$dosage", Kullanım: "$frequency"

Şu formatta JSON yanıt ver (başka hiçbir şey yazma):
{"ne_icin":"ne için kullanılır (1-2 cümle)","nasil_calisir":"genel etki (1 cümle)","dikkat":"dikkat noktaları (2-3 madde)"}

Kurallar:
- Kesinlik ifadesi kullanma
- Klinik tanı/tedavi talimatı verme
- Basit Türkçe kullan''';

    final text = await _callGroq(
      prompt,
      maxTokens: 600,
      systemPrompt: _summarySystemPrompt,
    );
    final summaryText = _parseJson(text, _parseSummaryMap);

    return AiSummaryModel(
      medId: medId,
      uid: uid,
      provider: _provider,
      summaryText: summaryText,
      disclaimer: _disclaimer,
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(days: 90)),
    );
  }

  // ─── Prospektüs Metin Özetleme ───────────────────────────────────────────

  Future<AiSummaryModel> summarizeProspectusText({
    required String medId,
    required String uid,
    required String medName,
    required String rawText,
  }) async {
    final trimmedText = rawText.length > 6000
        ? '${rawText.substring(0, 6000)}...'
        : rawText;

    final prompt = '''
Ilaç adi: "$medName"

Asagida bu ilacin prospektüsünün belirli bir bölümünden OCR ile elde edilmis ham metin verilmektedir.
YALNIZCA bu metinde geçen bilgileri özetle. Metinde GECMEYENI YAZMA.

OCR metni:
"""
$trimmedText
"""

CIKTI KURALLARI:
1. Alkolden bahsediyorsa, karaciger hasari riski varsa veya agir alerji uyarisi varsa => ###ONEMLI UYARILAR### basligini en basa koy (maks 3 madde).
2. Kalan bilgileri YALNIZCA su basliklardan gecerli olanlara yerlestir:
   ###NE ICIN### => ne için kullanılır (maks 3 madde)
   ###NASIL###   => doz, ac/tok, günlük sinir (maks 3 madde)
   ###DIKKAT###  => kullanilmamasi gereken durumlar (maks 3 madde)
   ###YAN ETKI### => en yaygin yan etkiler (maks 3 madde)
3. Metinde bilgisi olmayan baslik YAZMA.
4. Her madde "- " ile baslasin, ayri satirda olsun.
5. Tibbi terimleri halk diline çevir (örn: "Gastrointestinal irritasyon" -> "Mide rahatsizligi").
6. JSON, kod blogu, surlu parantez kullanma. Sadece duz metin.
7. En sona AYNEN su notu ekle:
Not: Bu özet hizli bilgilendirme amaçlidir. Tedavi için doktorunuza danisin ve tam prospektüsü okuyun.''';

    final text = await _callGroq(
      prompt,
      maxTokens: 1200,
      systemPrompt: _summarySystemPrompt,
      temperature: 0.1,
    );
    // Doğrudan ### formatında metin geliyor; hafif temizlik yap
    final summaryText = _cleanProspectusOutput(text);

    return AiSummaryModel(
      medId: medId,
      uid: uid,
      provider: _provider,
      summaryText: summaryText,
      disclaimer: _disclaimer,
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(days: 90)),
    );
  }

  // ─── Yardımcılar ─────────────────────────────────────────────────────────

  Future<DrugInteractionModel> _callInteraction({
    required String uid,
    required String prompt,
    required List<String> medIds,
  }) async {
    try {
      final text = await _callGroq(prompt);
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(text);
      if (jsonMatch == null) {
        return _buildInteractionModel(
          uid: uid,
          medIds: medIds,
          warningLevel: 'low',
          summaryText: _cleanSummary(text),
        );
      }
      try {
        final parsed = jsonDecode(jsonMatch.group(0)!) as Map<String, dynamic>;
        final rawSummary = (parsed['summary'] as String? ?? '').trim();
        return _buildInteractionModel(
          uid: uid,
          medIds: medIds,
          warningLevel: parsed['warningLevel'] as String? ?? 'none',
          summaryText: rawSummary.isNotEmpty ? _cleanSummary(rawSummary) : _cleanSummary(text),
        );
      } on FormatException {
        // JSON parse edilemedi — ham metni temizleyerek kullan
        return _buildInteractionModel(
          uid: uid,
          medIds: medIds,
          warningLevel: 'low',
          summaryText: _cleanSummary(text),
        );
      }
    } on InteractionFailure {
      rethrow;
    } catch (e) {
      throw InteractionUnknownFailure('Groq hatası: $e');
    }
  }

  /// Metinden JSON kalıntılarını, markdown code block işaretlerini ve
  /// fazla boşlukları temizler. Kullanıcı hiç ham JSON görmemeli.
  String _cleanSummary(String raw) {
    var s = raw.trim();
    // Markdown code block
    s = s.replaceAll(RegExp(r'```[\s\S]*?```'), '');
    // Kalan JSON gövdesi ({...})
    s = s.replaceAll(RegExp(r'\{[^}]{0,20}"warningLevel"[\s\S]*?\}'), '');
    // JSON key kalıntıları
    s = s.replaceAll(RegExp(r'"warningLevel"\s*:\s*"[^"]*"\s*,?\s*'), '');
    s = s.replaceAll(RegExp(r'"summary"\s*:\s*'), '');
    // Baştaki/sondaki tırnak
    s = s.replaceAll(RegExp(r'^["\s{}\[\]]+|["\s{}\[\]]+$'), '');
    // Birden fazla boş satır → tek boş satır
    s = s.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return s.trim();
  }

  String _parseJson(String text, String Function(Map<String, dynamic>) parser) {
    final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(text);
    if (jsonMatch != null) {
      try {
        final parsed = jsonDecode(jsonMatch.group(0)!) as Map<String, dynamic>;
        final result = parser(parsed);
        if (result.isNotEmpty) return result;
      } catch (_) {}
    }
    return text.isNotEmpty ? text : '';
  }

  /// Summary metni ile warningLevel çelişirse güvenli tarafa yükseltir.
  /// "Kanama riski var" deyip "none" dönemez.
  String _sanitizeWarningLevel(String level, String summary) {
    final s = summary.toLowerCase();
    final highKeywords = [
      'kanama', 'doz aşımı', 'karaciğer hasarı', 'organ hasarı',
      'her iki ilaç da', 'aynı etken madde', 'kanamasına', 'ülser',
      'gastrit', 'ciddi risk', 'tehlikeli',
    ];
    final moderateKeywords = [
      'emilim', 'emilimi', 'antibiyotik', 'antasit', 'dikkat',
      'yan etki artış', 'monitörize', 'izlenmeli',
    ];

    if (highKeywords.any((k) => s.contains(k))) return 'high';
    if (level == 'none' || level == 'low') {
      if (moderateKeywords.any((k) => s.contains(k))) return 'moderate';
    }
    return level;
  }

  DrugInteractionModel _buildInteractionModel({
    required String uid,
    required List<String> medIds,
    required String warningLevel,
    required String summaryText,
  }) {
    final safeLevel = _sanitizeWarningLevel(warningLevel, summaryText);
    return DrugInteractionModel(
      id: medIds.join('_'),
      uid: uid,
      medIds: medIds,
      warningLevel: safeLevel,
      provider: _provider,
      aiMessage: '$summaryText\n\n$_disclaimer',
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(days: 30)),
    );
  }

  // ilaç adı özetlemesi için (JSON tabanlı — mevcut akış)
  String _parseSummaryMap(Map<String, dynamic> m) {
    String s(String k) => (m[k] as String? ?? '').trim();
    return [
      if (s('ne_icin').isNotEmpty) '###Ne İçin Kullanılır###\n${s("ne_icin")}',
      if (s('nasil_calisir').isNotEmpty) '###Nasıl Çalışır###\n${s("nasil_calisir")}',
      if (s('dikkat').isNotEmpty) '###Dikkat Edilecekler###\n${s("dikkat")}',
    ].join('\n\n');
  }

  /// Prospektüs OCR özetini temizler.
  /// AI artık doğrudan ###BAŞLIK### formatında yanıt veriyor.
  String _cleanProspectusOutput(String raw) {
    var s = raw.trim();
    // Markdown kod bloğu varsa kaldır
    s = s.replaceAll(RegExp(r'```[a-z]*\n?'), '').replaceAll('```', '');
    // JSON kalıntısı varsa kaldır
    s = s.replaceAll(RegExp(r'^\s*\{[\s\S]*\}\s*$'), '');
    // Birden fazla boş satır → tek
    s = s.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return s.trim();
  }
}
