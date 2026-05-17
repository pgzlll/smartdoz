import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/conflict_result.dart';
import '../../domain/entities/drug_interaction.dart';
import '../../domain/entities/medication.dart';
import '../../services/voice/voice_service.dart';
import '../widgets/blurred_moving_orbs.dart';
import '../widgets/body_below_glass_app_bar.dart';
import '../widgets/gradient_filled_button.dart';
import '../widgets/lottie_loading.dart';
import '../widgets/smart_doz_app_bar.dart';
import 'bloc/interaction_bloc.dart';
import 'bloc/interaction_event.dart';
import 'bloc/interaction_state.dart';

/// Kullanıcının ilaçlar arasında etkileşim sorgusu yapabileceği ekran.
/// Koşul 3: "Birlikte alınabilir mi?" açık kullanıcı sorgusunu karşılar.
/// [voiceMode] = true ise sonuç TTS ile sesli okunur.
class InteractionCheckScreen extends StatefulWidget {
  const InteractionCheckScreen({
    super.key,
    required this.medications,
    this.voiceMode = false,
  });

  final List<Medication> medications;
  final bool voiceMode;

  @override
  State<InteractionCheckScreen> createState() => _InteractionCheckScreenState();
}

class _InteractionCheckScreenState extends State<InteractionCheckScreen> {
  Medication? _selectedA;
  Medication? _selectedB;
  bool _voiceMedicationWizardStarted = false;

  @override
  void initState() {
    super.initState();
    if (widget.voiceMode) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _runInteractionVoiceWizard());
    }
  }

  String _normVoice(String s) {
    final t = s.toLowerCase().trim();
    return t
        .replaceAll('ı', 'i')
        .replaceAll('ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('ş', 's')
        .replaceAll('ö', 'o')
        .replaceAll('ç', 'c');
  }

  Medication? _findMedicationBySpeech(String? said, List<Medication> meds) {
    if (said == null || said.isEmpty) return null;
    final n = _normVoice(said);
    for (final m in meds) {
      final mn = _normVoice(m.name);
      if (mn.isNotEmpty && (n.contains(mn) || mn.contains(n))) return m;
    }
    return null;
  }

  Future<void> _runInteractionVoiceWizard() async {
    if (_voiceMedicationWizardStarted || !mounted) return;
    _voiceMedicationWizardStarted = true;

    final meds = widget.medications;
    if (meds.length < 2) {
      await VoiceService.instance.speak(
          'İlaç etkileşimi için en az iki kayıtlı ilaç gerekir. Önce ilaç ekleyin.');
      return;
    }
    await VoiceService.instance.speak(
        'İlaç etkileşimi. Hangi iki ilacın birlikte kullanılıp kullanılamayacağını öğrenmek istiyorsunuz? Önce birinci ilacın adını söyleyin.');

    final t1 = await VoiceService.instance.listenOnceRaw();
    if (!mounted) return;
    final m1 = _findMedicationBySpeech(t1, meds);
    if (m1 == null) {
      await VoiceService.instance.speak(
          'Birinci ilacı anlayamadım. Lütfen listeden seçin veya sesli asistana dönüp tekrar deneyin.');
      return;
    }
    setState(() => _selectedA = m1);

    await VoiceService.instance.speak('Tamam. Şimdi ikinci ilacın adını söyleyin.');

    final t2 = await VoiceService.instance.listenOnceRaw();
    if (!mounted) return;
    final m2 = _findMedicationBySpeech(t2, meds);
    if (m2 == null || m2.id == m1.id) {
      await VoiceService.instance.speak(
          'İkinci ilacı anlayamadım veya aynı ilaç seçildi. İkinci ilacı ekrandan seçebilirsiniz.');
      return;
    }
    setState(() => _selectedB = m2);

    if (!mounted) return;
    context.read<InteractionBloc>().add(
          ExplicitInteractionQueried(uid: m1.uid, medA: m1, medB: m2),
        );
  }

  String _extractPlainText(DrugInteraction interaction) {
    final msg = interaction.aiMessage;
    // JSON artefaktını temizle
    try {
      final decoded = jsonDecode(msg) as Map<String, dynamic>;
      return decoded['summary'] as String? ?? msg;
    } catch (_) {
      return msg;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const SmartDozAppBar(
        title: Text('İlaç Etkileşim Kontrolü'),
        centerTitle: true,
      ),
      body: BodyBelowGlassAppBar(
        child: Stack(
          children: [
            const IgnorePointer(child: BlurredMovingOrbs()),
            BlocConsumer<InteractionBloc, InteractionState>(
              listener: (context, state) {
                if (widget.voiceMode && state is InteractionResultLoaded) {
                  final text = _extractPlainText(state.interaction);
                  final level = state.interaction.warningLevel.label;
                  VoiceService.instance.speak(
                      'Etkileşim analizi: $level. $text');
                }
              },
              builder: (context, state) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _InfoBanner(),
                      const SizedBox(height: 24),
                      _MedicationPicker(
                        label: '1. İlaç',
                        medications: widget.medications,
                        selected: _selectedA,
                        excluded: _selectedB,
                        onChanged: (med) => setState(() => _selectedA = med),
                      ),
                      const SizedBox(height: 16),
                      _MedicationPicker(
                        label: '2. İlaç',
                        medications: widget.medications,
                        selected: _selectedB,
                        excluded: _selectedA,
                        onChanged: (med) => setState(() => _selectedB = med),
                      ),
                      const SizedBox(height: 24),
                      GradientFilledButtonIcon(
                        onPressed: _selectedA != null && _selectedB != null
                            ? () => context.read<InteractionBloc>().add(
                                  ExplicitInteractionQueried(
                                    uid: _selectedA!.uid,
                                    medA: _selectedA!,
                                    medB: _selectedB!,
                                  ),
                                )
                            : null,
                        icon: const Icon(Icons.search_rounded),
                        label: const Text('Birlikte Alınabilir mi?'),
                        minimumSize: const Size(double.infinity, 52),
                      ),
                      const SizedBox(height: 32),
                      _buildResult(state),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(InteractionState state) {
    return switch (state) {
      InteractionLoading() => const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: LottieLoading(message: 'Groq AI sorgulanıyor...'),
          ),
        ),
      InteractionResultLoaded(:final interaction) =>
        _InteractionResultCard(interaction: interaction),
      ConflictsDetected(:final conflicts) =>
        _ConflictListCard(conflicts: conflicts),
      InteractionError(:final message) => _ErrorCard(message: message),
      NoConflictsFound() => _NoConflictCard(),
      _ => const SizedBox.shrink(),
    };
  }
}

class _InfoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue.shade900),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'İki ilacı seçip "Birlikte Alınabilir mi?" butonuna basın. '
              'Sonuçlar yalnızca genel bilgi amaçlıdır.',
              style: TextStyle(
                color: Colors.blue.shade900,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MedicationPicker extends StatelessWidget {
  const _MedicationPicker({
    required this.label,
    required this.medications,
    required this.selected,
    required this.excluded,
    required this.onChanged,
  });

  final String label;
  final List<Medication> medications;
  final Medication? selected;
  final Medication? excluded;
  final ValueChanged<Medication?> onChanged;

  @override
  Widget build(BuildContext context) {
    final available = medications.where((m) => m.id != excluded?.id).toList();

    return DropdownButtonFormField<Medication>(
      initialValue: selected,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.medication_rounded),
        border: const OutlineInputBorder(),
      ),
      hint: const Text('İlaç seçin'),
      items: available
          .map(
            (m) => DropdownMenuItem(
              value: m,
              child: Text(m.name),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }
}

class _InteractionResultCard extends StatelessWidget {
  const _InteractionResultCard({required this.interaction});
  final DrugInteraction interaction;

  bool get _isHigh => interaction.warningLevel == InteractionWarningLevel.high;

  /// Eski önbellekten gelebilecek ham JSON kalıntılarını temizler.
  String get _cleanMessage {
    var s = interaction.aiMessage.trim();

    // JSON gövdesi varsa summary alanını çıkar
    final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(s);
    if (jsonMatch != null) {
      try {
        final parsed = jsonDecode(jsonMatch.group(0)!) as Map<String, dynamic>;
        final extracted = (parsed['summary'] as String? ?? '').trim();
        if (extracted.isNotEmpty) s = extracted;
      } catch (_) {
        // parse başarısız → ham metni temizleyerek kullan
      }
    }

    s = s.replaceAll(RegExp(r'"warningLevel"\s*:\s*"[^"]*"\s*,?\s*'), '');
    s = s.replaceAll(RegExp(r'"summary"\s*:\s*'), '');
    s = s.replaceAll(RegExp(r'```[\s\S]*?```'), '');
    s = s.replaceAll(RegExp(r'^["\s{}\[\]]+|["\s{}\[\]]+$'), '');
    s = s.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return s.trim();
  }

  @override
  Widget build(BuildContext context) {
    final message = _cleanMessage;

    final levelColor = switch (interaction.warningLevel) {
      InteractionWarningLevel.none => Colors.green,
      InteractionWarningLevel.low => Colors.orange,
      InteractionWarningLevel.moderate => Colors.deepOrange,
      InteractionWarningLevel.high => Colors.red,
    };

    final levelIcon = switch (interaction.warningLevel) {
      InteractionWarningLevel.none => Icons.check_circle_outline,
      InteractionWarningLevel.low => Icons.info_outline,
      InteractionWarningLevel.moderate => Icons.warning_amber_outlined,
      InteractionWarningLevel.high => Icons.dangerous_outlined,
    };

    // HIGH risk: kart tamamen kırmızı arka plan
    if (_isHigh) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.dangerous, color: Colors.white, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      interaction.warningLevel.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(color: Colors.white38, height: 24),
              Text(
                message,
                softWrap: true,
                style: const TextStyle(
                  color: Colors.white,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Kaynak: ${interaction.provider}',
                style: const TextStyle(color: Colors.white60, fontSize: 11),
              ),
            ],
          ),
        ),
      );
    }

    // Diğer seviyelerde normal kart
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: levelColor.shade300, width: 1.5),
      ),
      // Açık arka plan — karanlık temada da okunabilir olsun diye beyaza yakın
      color: levelColor.shade100,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(levelIcon, color: levelColor.shade800),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      interaction.warningLevel.label,
                      style: TextStyle(
                        color: levelColor.shade900,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                message,
                softWrap: true,
                style: const TextStyle(
                  color: Colors.black87,
                  height: 1.6,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Kaynak: ${interaction.provider}',
                style: const TextStyle(color: Colors.black45, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConflictListCard extends StatelessWidget {
  const _ConflictListCard({required this.conflicts});
  final List<ConflictResult> conflicts;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.orange.shade100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.orange.shade400),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded,
                    color: Colors.orange.shade900),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${conflicts.length} Zaman Çakışması Tespit Edildi',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...conflicts.map(
              (c) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  '• ${c.medNameA} ↔ ${c.medNameB} '
                  '(${c.timeDiffMinutes} dk fark)',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});
  final String message;

  bool get _isApiKeyError => message.contains('dart-define');

  @override
  Widget build(BuildContext context) {
    final color = _isApiKeyError ? Colors.orange : Colors.red;
    return Card(
      color: color.shade100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _isApiKeyError ? Icons.key_off_outlined : Icons.error_outline,
                  color: color.shade900,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _isApiKeyError ? 'API Anahtarı Eksik' : 'Hata',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color.shade900,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(color: Colors.black87, fontSize: 13),
            ),
            if (_isApiKeyError) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.shade200,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.orange.shade400),
                ),
                child: const SelectableText(
                  'flutter run -d <cihaz>\n  --dart-define=GROQ_API_KEY=gsk_...',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NoConflictCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.green.shade100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.green.shade400),
      ),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.green),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Belirlenen zaman aralığında çakışma tespit edilmedi.',
                style: TextStyle(color: Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
