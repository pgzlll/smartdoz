import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/theme.dart';
import '../../domain/entities/medication.dart';
import '../../services/voice/voice_service.dart';
import '../widgets/body_below_glass_app_bar.dart';
import '../widgets/gradient_filled_button.dart';
import '../widgets/smart_doz_app_bar.dart';
import 'bloc/ai_summary_bloc.dart';
import 'bloc/ai_summary_event.dart';
import 'bloc/ai_summary_state.dart';

/// İlaç prospektüsü özetini Groq ile gösteren ekran.
/// [autoScan] = true → kamera hemen açılır (sesli asistan navigasyonu).
/// [voiceMode] = true → özet sesli okunur.
class AiSummaryScreen extends StatefulWidget {
  const AiSummaryScreen({
    super.key,
    required this.medication,
    required this.uid,
    this.autoScan = false,
    this.voiceMode = false,
  });

  final Medication medication;
  final String uid;
  final bool autoScan;
  final bool voiceMode;

  @override
  State<AiSummaryScreen> createState() => _AiSummaryScreenState();
}

class _AiSummaryScreenState extends State<AiSummaryScreen> {
  bool _isOcrRunning = false;

  @override
  void initState() {
    super.initState();
    context.read<AiSummaryBloc>().add(
          SummaryRequested(
            medication: widget.medication,
            uid: widget.uid,
          ),
        );
    // Sesli asistandan geliniyorsa kamerayı otomatik aç
    if (widget.autoScan) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showProspectusScanInfo();
      });
    }
  }

  /// Kullanıcıya ne yapması gerektiğini açıklar, onay alır.
  Future<void> _showProspectusScanInfo() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Prospektüs Kağıdını Tara'),
        content: const Text(
          'İlaç kutusunun içindeki katlanmış kağıdı (prospektüs) açın.\n\n'
          'Özet kalitesi için sırayla iki fotoğraf çekeceksiniz: önce ön yüz, '
          'sonra arka yüz.\n\n'
          '⚠️ Bu özellik ilaç KUTU ETİKETİ için değil, '
          'kutunun içindeki bilgi kağıdı içindir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal'),
          ),
          GradientFilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            minimumSize: const Size(120, 48),
            child: const Text('Kamerayı Aç'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _scanProspectus();
  }

  /// Latin script ile tek görselden ham OCR metni.
  Future<String> _recognizeRawText(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final recognized = await recognizer.processImage(inputImage);
      return recognized.text;
    } finally {
      recognizer.close();
    }
  }

  /// Kameradan ön ve arka iki prospektüs fotoğrafı → ML Kit ile metin → BLoC.
  Future<void> _scanProspectus() async {
    final picker = ImagePicker();

    final front = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
      preferredCameraDevice: CameraDevice.rear,
    );
    if (front == null || !mounted) return;

    final proceedWithBack = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Arka yüzü çekin'),
        content: const Text(
          'Kağıdı çevirin. Bir sonraki adımda prospektüsün arka yüzünü '
          'fotoğraflayacaksınız; özet ön ve arka metni birlikte kullanır.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Devam'),
          ),
        ],
      ),
    );
    if (proceedWithBack != true || !mounted) return;

    final back = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
      preferredCameraDevice: CameraDevice.rear,
    );
    if (back == null || !mounted) return;

    setState(() => _isOcrRunning = true);

    try {
      final frontText = await _recognizeRawText(front.path);
      final backText = await _recognizeRawText(back.path);
      if (!mounted) return;

      final combined = [
        '--- ÖN YÜZ ---',
        frontText.trim(),
        '--- ARKA YÜZ ---',
        backText.trim(),
      ].join('\n\n');

      context.read<AiSummaryBloc>().add(
            ProspectusOcrCompleted(
              medication: widget.medication,
              uid: widget.uid,
              rawOcrText: combined,
            ),
          );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fotoğraf okunamadı. Lütfen tekrar deneyin.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isOcrRunning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: SmartDozAppBar(
        title: Text(widget.medication.name),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'İsimden Özet',
            onPressed: () => context.read<AiSummaryBloc>().add(
                  SummaryRequested(
                    medication: widget.medication,
                    uid: widget.uid,
                  ),
                ),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: AppTheme.fabGradient,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: _isOcrRunning ? null : _showProspectusScanInfo,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          icon: _isOcrRunning
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.description_outlined),
          label:
              Text(_isOcrRunning ? 'Taranıyor...' : 'Prospektüs Kağıdını Tara'),
        ),
      ),
      body: BodyBelowGlassAppBar(
        child: BlocConsumer<AiSummaryBloc, AiSummaryState>(
          listener: (context, state) {
            if (widget.voiceMode && state is AiSummaryLoaded) {
              // Başlık satırlarını filtrele; sade metin oku
              final plain = state.summary.summaryText
                  .replaceAll(RegExp(r'###[^#]+###'), '')
                  .replaceAll(RegExp(r'[-*•]'), '')
                  .replaceAll(RegExp(r'\n+'), '. ')
                  .trim();
              VoiceService.instance.speak(
                  '${widget.medication.name} prospektüs özeti: $plain');
            }
          },
          builder: (context, state) {
            return switch (state) {
              AiSummaryLoading() => const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 20),
                      Text('Özet hazırlanıyor...'),
                      SizedBox(height: 8),
                      Text(
                        'Groq AI ile analiz ediliyor',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ProspectusScanning() => const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 20),
                      Text('Prospektüs taranıyor...'),
                    ],
                  ),
                ),
              AiSummaryLoaded(:final summary) => _SummaryContent(
                  medicationName: widget.medication.name,
                  dosage: widget.medication.dosage,
                  summary: summary.summaryText,
                  disclaimer: summary.disclaimer,
                  provider: summary.provider,
                  createdAt: summary.createdAt,
                ),
              AiSummaryError(:final message) => _ErrorView(
                  message: message,
                  isApiKeyError: message.contains('dart-define'),
                  onRetry: () => context.read<AiSummaryBloc>().add(
                        SummaryRequested(
                          medication: widget.medication,
                          uid: widget.uid,
                        ),
                      ),
                ),
              _ => const SizedBox.shrink(),
            };
          },
        ),
      ),
    );
  }
}

class _SummaryContent extends StatelessWidget {
  const _SummaryContent({
    required this.medicationName,
    required this.dosage,
    required this.summary,
    required this.disclaimer,
    required this.provider,
    required this.createdAt,
  });

  final String medicationName;
  final String dosage;
  final String summary;
  final String disclaimer;
  final String provider;
  final DateTime createdAt;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // İlaç başlık kartı
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.medication_rounded,
                    size: 40,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medicationName,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          dosage,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // AI Özet Başlığı
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: Colors.purple),
              const SizedBox(width: 8),
              Text(
                'AI ile Hazırlanmış Özet',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Özet bölümleri (##BASLIK## formatını parse ederek Icon ile göster)
          SizedBox(
            width: double.infinity,
            child: _SummarySections(summary: summary),
          ),
          const SizedBox(height: 20),

          // Zorunlu yasal uyarı
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.amber.shade100,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber.shade600),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded,
                    color: Colors.amber.shade900, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    disclaimer,
                    style: TextStyle(
                      color: Colors.amber.shade900,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Meta bilgi
          Text(
            'Kaynak: $provider  •  ${_formatDate(createdAt)}',
            style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) =>
      '${dt.day}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
    this.isApiKeyError = false,
  });

  final String message;
  final VoidCallback onRetry;
  final bool isApiKeyError;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isApiKeyError ? Icons.key_off_outlined : Icons.error_outline,
              size: 64,
              color: isApiKeyError ? Colors.orange : Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              isApiKeyError ? 'API Anahtarı Eksik' : 'Bir hata oluştu',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (isApiKeyError) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: const SelectableText(
                  'flutter run -d <cihaz>\n  --dart-define=GROQ_API_KEY=gsk_...',
                  style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ],
            const SizedBox(height: 24),
            if (!isApiKeyError)
              GradientFilledButtonIcon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Tekrar Dene'),
                minimumSize: const Size(double.infinity, 48),
              ),
          ],
        ),
      ),
    );
  }
}

/// ##BASLIK## formatındaki özet metnini parse ederek
/// her bölümü Material Icon ile ayrı kart olarak gösterir.
class _SummarySections extends StatelessWidget {
  const _SummarySections({required this.summary});
  final String summary;

  static const _sectionMeta = <String, (IconData, Color)>{
    // Yeni dashboard başlıkları
    'ONEMLI UYARILAR': (Icons.dangerous_outlined, Color(0xFFB71C1C)),
    'NE ICIN': (Icons.medical_information_outlined, Color(0xFF1565C0)),
    'NASIL': (Icons.medication_outlined, Color(0xFF00695C)),
    'DIKKAT': (Icons.warning_amber_rounded, Color(0xFFBF360C)),
    'YAN ETKI': (Icons.report_outlined, Color(0xFFE65100)),
    // Eski başlıklar (önbellek uyumluluğu)
    'Ne İçin Kullanılır': (
      Icons.medical_information_outlined,
      Color(0xFF1565C0)
    ),
    'Nasıl Kullanılır': (Icons.medication_outlined, Color(0xFF00695C)),
    'Nasıl Çalışır': (Icons.biotech_outlined, Color(0xFF283593)),
    'Yan Etkiler': (Icons.report_outlined, Color(0xFFE65100)),
    'Dikkat Edilecekler': (Icons.warning_amber_rounded, Color(0xFFBF360C)),
    'Dikkat': (Icons.warning_amber_rounded, Color(0xFFBF360C)),
  };

  /// "Not:" ile başlayan footer notunu metnin geri kalanından ayırır.
  String? _extractFooterNote() {
    final idx = summary.lastIndexOf(RegExp(r'\nNot:', caseSensitive: false));
    if (idx == -1) return null;
    return summary.substring(idx + 1).trim();
  }

  String get _summaryWithoutNote {
    final idx = summary.lastIndexOf(RegExp(r'\nNot:', caseSensitive: false));
    return idx == -1 ? summary : summary.substring(0, idx).trim();
  }

  List<({String title, String body})> _parseSections() {
    final sections = <({String title, String body})>[];
    final src = _summaryWithoutNote;
    // ### veya ## her ikisini de destekle (geriye dönük uyumluluk)
    final pattern =
        RegExp(r'#{2,3}([^#]+?)#{2,3}\n?([\s\S]*?)(?=#{2,3}[^#]|$)');
    for (final m in pattern.allMatches(src)) {
      final title = (m.group(1) ?? '').trim();
      final body = (m.group(2) ?? '').trim();
      if (title.isNotEmpty && body.isNotEmpty) {
        sections.add((title: title, body: body));
      }
    }
    // ### formatı yoksa ham metni tek blok olarak göster
    if (sections.isEmpty && src.trim().isNotEmpty) {
      sections.add((title: '', body: src.trim()));
    }
    return sections;
  }

  @override
  Widget build(BuildContext context) {
    final sections = _parseSections();
    final footerNote = _extractFooterNote();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final sec in sections)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: sec.title.isEmpty
                ? _SectionCard(
                    icon: Icons.info_outline,
                    color: const Color(0xFF546E7A),
                    title: 'Özet',
                    body: sec.body,
                  )
                : _SectionCard(
                    icon: (_sectionMeta[sec.title]?.$1) ?? Icons.info_outline,
                    color: (_sectionMeta[sec.title]?.$2) ??
                        const Color(0xFF546E7A),
                    title: sec.title,
                    body: sec.body,
                  ),
          ),
        // "Not:" footer notu
        if (footerNote != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline,
                      size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      footerNote,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                        fontStyle: FontStyle.italic,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  /// Gelen metni satırlara böler; madde işareti olan satırları bullet,
  /// diğerlerini paragraf olarak döndürür.
  List<String> _lines() =>
      body.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

  bool _isBullet(String line) =>
      line.startsWith('-') ||
      line.startsWith('•') ||
      line.startsWith('*') ||
      RegExp(r'^\d+[\.\)]').hasMatch(line);

  String _bulletText(String line) =>
      line.replaceFirst(RegExp(r'^[-•*]\s*|^\d+[\.\)]\s*'), '').trim();

  bool get _isCritical => title == 'ONEMLI UYARILAR';

  /// Başlığı kullanıcıya gösterilecek okunabilir hale çevirir.
  String get _displayTitle => switch (title) {
        'ONEMLI UYARILAR' => 'ONEMLI UYARILAR',
        'NE ICIN' => 'NE ICIN KULLANILIR?',
        'NASIL' => 'NASIL KULLANILIR?',
        'DIKKAT' => 'DIKKAT',
        'YAN ETKI' => 'YAN ETKILER',
        _ => title,
      };

  @override
  Widget build(BuildContext context) {
    final lines = _lines();

    // ONEMLI UYARILAR — tamamen kırmızı kart
    if (_isCritical) {
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFFB71C1C),
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.dangerous, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'ONEMLI UYARILAR',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(color: Colors.white38, height: 16),
            for (int i = 0; i < lines.length; i++) ...[
              if (i > 0) const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6, right: 8),
                    child: Icon(Icons.circle, color: Colors.white70, size: 6),
                  ),
                  Expanded(
                    child: Text(
                      _isBullet(lines[i]) ? _bulletText(lines[i]) : lines[i],
                      softWrap: true,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.35), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık şeridi
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(13)),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _displayTitle,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // İçerik satırları
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < lines.length; i++) ...[
                  if (i > 0) const SizedBox(height: 6),
                  if (_isBullet(lines[i]))
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6, right: 8),
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            _bulletText(lines[i]),
                            softWrap: true,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 13.5,
                              height: 1.55,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      lines[i],
                      softWrap: true,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 13.5,
                        height: 1.55,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
