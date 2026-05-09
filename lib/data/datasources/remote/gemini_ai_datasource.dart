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
///   flutter run --dart-define=GEMINI_API_KEY=gsk_...
class GeminiAiDatasource {
  GeminiAiDatasource() : _apiKey = const String.fromEnvironment('GEMINI_API_KEY');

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
      'Sen bir ilaç prospektüsü analiz asistanısın.\n'
      '\n'
      'KURAL 1 — SADECE OCR METNİ (ALTIN KURAL):\n'
      '• Yalnızca sana verilen OCR metninde geçen bilgileri yaz.\n'
      '• Genel tıp bilginden veya ilaç adından çıkarım yaparak bilgi EKLEME.\n'
      '• Metinde geçmeyen başlık veya madde UYDURMA.\n'
      '• Metin kritik noktada kesilmişse cümleyi tamamlama; '
      'o satırın sonuna "[Metin kesilmiş]" ekle.\n'
      '\n'
      'KURAL 2 — EKSİKSİZ LİSTELEME (ASLA ATLAMA):\n'
      '• "Yan Etkiler", "Kullanılmaması Gereken Durumlar", "Uyarılar" gibi '
      'listeli bölümlerde metinde kaç madde varsa HEPSINI yaz.\n'
      '• Seçicilik yapma, madde sayısını azaltma, "vb." veya "..." ile kesme.\n'
      '• 4 uyari varsa 4\u2019u de, 10 yan etki varsa 10\u2019u da yaz.\n'
      '\n'
      'KURAL 3 — FORMAT (KESİNLİKLE UY):\n'
      '• Mevcut başlıkları ###BAŞLIK### ile işaretle.\n'
      '• Her maddeyi "- " ile başlat ve ayrı bir satıra yaz.\n'
      '• Giriş cümlesi YAZMA. Doğrudan maddeye geç.\n'
      '  Yanlış: "Bu ilacı şu durumlarda kullanmayınız: kalp yetmezliği"\n'
      '  Doğru: "- Kalp yetmezliği"\n'
      '• Devrik cümle yasak. Kurallı, kısa, profesyonel Türkçe.\n'
      '• JSON, kod bloğu, süslü parantez KULLANMA — sadece düz metin.\n'
      '\n'
      'KURAL 4 — KISALIK:\n'
      '• Laf kalabalığı yapma. Cümleleri kısalt ama hiçbir maddeyi çıkarma.\n'
      '• Token tasarrufu için gereksiz bağlaç ve tekrar kullanma.';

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
      prompt: prompt,
      medIds: [newMedId, ...existingMedIds]..sort(),
    );
  }

  // ─── Koşul 2: Zaman Çakışması ────────────────────────────────────────────

  Future<DrugInteractionModel> checkConflictInteraction({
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
İlaç adı: "$medName"

Aşağıda bu ilacın prospektüsünün belirli bir bölümünden OCR ile elde edilmiş ham metin verilmektedir.

GÖREV:
Yalnızca aşağıdaki metinde GEÇEN bilgileri özetle. Metinde GEÇMEYENİ YAZMA.
Görselde mevcut olan her başlığı tespit et ve ###BAŞLIK### formatıyla işaretle.
Her başlık altına madde madde (- ile) kısa ve kurallı Türkçe yaz.
Eğer bir cümle metinde yarım kalıyorsa, uydurarak tamamlama; o satırın sonuna [Metin kesilmiş] yaz.
Yanıtın en sonuna şu notu AYNEN ekle:
"Not: Bu analiz yalnızca paylaşılan görseldeki bilgileri kapsar. Diğer bölümler için prospektüsün ilgili sayfalarını inceleyiniz."

OCR metni:
"""
$trimmedText
"""

ÇIKTI FORMATI (JSON, kod bloğu, süslü parantez KULLANMA — sadece düz metin):
###Başlık###
- Madde 1
- Madde 2

###Başlık 2###
- Madde 1

Not: ...''';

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
    required String prompt,
    required List<String> medIds,
  }) async {
    try {
      final text = await _callGroq(prompt);
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(text);
      if (jsonMatch == null) {
        return _buildInteractionModel(
          medIds: medIds,
          warningLevel: 'low',
          summaryText: _cleanSummary(text),
        );
      }
      try {
        final parsed = jsonDecode(jsonMatch.group(0)!) as Map<String, dynamic>;
        final rawSummary = (parsed['summary'] as String? ?? '').trim();
        return _buildInteractionModel(
          medIds: medIds,
          warningLevel: parsed['warningLevel'] as String? ?? 'none',
          summaryText: rawSummary.isNotEmpty ? _cleanSummary(rawSummary) : _cleanSummary(text),
        );
      } on FormatException {
        // JSON parse edilemedi — ham metni temizleyerek kullan
        return _buildInteractionModel(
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
    required List<String> medIds,
    required String warningLevel,
    required String summaryText,
  }) {
    final safeLevel = _sanitizeWarningLevel(warningLevel, summaryText);
    return DrugInteractionModel(
      id: medIds.join('_'),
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
