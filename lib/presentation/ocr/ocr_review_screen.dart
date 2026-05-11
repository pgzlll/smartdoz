import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/ocr_result.dart';
import '../widgets/body_below_glass_app_bar.dart';
import '../widgets/gradient_filled_button.dart';
import '../widgets/lottie_loading.dart';
import '../widgets/smart_doz_app_bar.dart';
import 'bloc/ocr_bloc.dart';

/// OCR sonuç inceleme ve düzenleme ekranı.
///
/// CLAUDE.md Rule 1 (OCR Mandatory Confirmation):
/// Bu ekran olmadan hiçbir medication kaydı oluşturulamaz.
/// Kullanıcı tüm alanları düzenleyip "Onayla" butonuna basmadan kayıt yapılmaz.
class OcrReviewScreen extends StatefulWidget {
  const OcrReviewScreen({super.key});

  @override
  State<OcrReviewScreen> createState() => _OcrReviewScreenState();
}

class _OcrReviewScreenState extends State<OcrReviewScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameCtrl;
  late TextEditingController _dosageCtrl;
  late TextEditingController _frequencyCtrl;

  // Kullanım saatleri listesi — kullanıcı düzenleyebilir
  List<String> _times = [];

  String? _resultId;
  String? _currentUid;
  bool _initialized = false;

  void _initFromResult(OcrResult result) {
    if (_initialized) return;
    _initialized = true;
    _resultId = result.id;
    _currentUid = result.uid;
    _nameCtrl = TextEditingController(text: result.extractedFields.name ?? '');
    _dosageCtrl =
        TextEditingController(text: result.extractedFields.dosage ?? '');
    _frequencyCtrl =
        TextEditingController(text: result.extractedFields.frequency ?? '');
    _times = List.from(result.extractedFields.schedule ?? []);
  }

  @override
  void dispose() {
    if (_initialized) {
      _nameCtrl.dispose();
      _dosageCtrl.dispose();
      _frequencyCtrl.dispose();
    }
    super.dispose();
  }

  void _onConfirm() {
    if (!_formKey.currentState!.validate()) return;
    if (_resultId == null) return;

    context.read<OcrBloc>().add(
          OcrResultConfirmed(
            uid: _currentUid ?? '',
            resultId: _resultId!,
            editedFields: OcrExtractedFields(
              name: _nameCtrl.text.trim(),
              dosage: _dosageCtrl.text.trim(),
              frequency: _frequencyCtrl.text.trim(),
              schedule: _times,
            ),
          ),
        );
  }

  void _onReject() {
    if (_resultId == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sonucu Reddet?'),
        content: const Text(
            'Taranan bilgiler kaydedilmeyecek. Bu işlem geri alınamaz.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<OcrBloc>().add(OcrResultRejected(_resultId!));
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Reddet'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime(int index) async {
    final parts = _times[index].split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 8,
      minute: int.tryParse(parts[1]) ?? 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      setState(() {
        _times[index] =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OcrBloc, OcrState>(
      listener: (context, state) {
        if (state is OcrConfirmSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('İlaç başarıyla kaydedildi! ✓'),
              backgroundColor: Colors.green,
            ),
          );
          // Ana sayfaya dön
          Navigator.of(context).popUntil((r) => r.isFirst);
        }
        if (state is OcrRejected) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tarama reddedildi.')),
          );
          Navigator.of(context).pop();
        }
        if (state is OcrError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      builder: (context, state) {
        // ── Yükleniyor ────────────────────────────────────────────────────────
        if (state is OcrLoading) {
          return Scaffold(
            extendBodyBehindAppBar: true,
            appBar: const SmartDozAppBar(title: Text('Tarama Sonucu')),
            body: BodyBelowGlassAppBar(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const LottieLoading(size: 120),
                    const SizedBox(height: 20),
                    Text(state.message),
                  ],
                ),
              ),
            ),
          );
        }

        // ── Sonuç Hazır ───────────────────────────────────────────────────────
        if (state is OcrResultReady) {
          _initFromResult(state.result);
          return _buildReviewForm(context, state.result, state.rawText);
        }

        // ── Diğer durumlar (initial, error, vs.) ──────────────────────────────
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: const SmartDozAppBar(title: Text('Tarama Sonucu')),
          body: BodyBelowGlassAppBar(
            child: Center(
              child: state is OcrError
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline,
                            size: 64,
                            color: Theme.of(context).colorScheme.error),
                        const SizedBox(height: 12),
                        Text(state.message, textAlign: TextAlign.center),
                      ],
                    )
                  : const LottieLoading(message: 'Tarama hazırlanıyor...'),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReviewForm(
      BuildContext context, OcrResult result, String? rawText) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: SmartDozAppBar(
        title: const Text('Taranan Bilgileri İncele'),
        centerTitle: true,
        actions: [
          TextButton.icon(
            onPressed: _onReject,
            icon: Icon(Icons.close, color: Theme.of(context).colorScheme.error),
            label: Text(
              'Reddet',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
      body: BodyBelowGlassAppBar(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Bilgi Notu ─────────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer
                            .withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: Theme.of(context).colorScheme.primary, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Aşağıdaki bilgiler ilaç etiketinden okundu. '
                          'Lütfen kontrol edip gerekirse düzelt.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ── Temel Alanlar ──────────────────────────────────────────────
                const _SectionHeader('İlaç Bilgileri'),
                const SizedBox(height: 12),
                _EditableField(
                  controller: _nameCtrl,
                  label: 'İlaç Adı *',
                  icon: Icons.medication_rounded,
                  fuzzyMatches: result.fuzzyMatches['name'],
                  onFuzzySelect: (v) => setState(() => _nameCtrl.text = v),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'İlaç adı gerekli'
                      : null,
                ),
                const SizedBox(height: 12),
                _EditableField(
                  controller: _dosageCtrl,
                  label: 'Doz (örn: 500mg)',
                  icon: Icons.scale_outlined,
                  fuzzyMatches: result.fuzzyMatches['dosage'],
                  onFuzzySelect: (v) => setState(() => _dosageCtrl.text = v),
                ),
                const SizedBox(height: 12),
                _EditableField(
                  controller: _frequencyCtrl,
                  label: 'Kullanım Sıklığı (örn: 2x1)',
                  icon: Icons.repeat_rounded,
                  fuzzyMatches: result.fuzzyMatches['frequency'],
                  onFuzzySelect: (v) => setState(() => _frequencyCtrl.text = v),
                ),
                const SizedBox(height: 24),

                // ── Kullanım Saatleri ──────────────────────────────────────────
                const _SectionHeader('Kullanım Saatleri'),
                const SizedBox(height: 12),
                ..._times.asMap().entries.map((e) {
                  final i = e.key;
                  final t = e.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickTime(i),
                            icon: const Icon(Icons.access_time),
                            label: Text(t),
                          ),
                        ),
                        if (_times.length > 1)
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline,
                                color: Colors.red),
                            onPressed: () => setState(() => _times.removeAt(i)),
                          ),
                      ],
                    ),
                  );
                }),
                TextButton.icon(
                  onPressed: () => setState(() => _times.add('08:00')),
                  icon: const Icon(Icons.add),
                  label: const Text('Saat Ekle'),
                ),
                const SizedBox(height: 32),

                // ── Ham OCR Metni (Debug) ──────────────────────────────────────
                if (rawText != null && rawText.isNotEmpty)
                  ExpansionTile(
                    title: Text(
                      'ML Kit Ham Çıktısı',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SelectableText(
                          rawText,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontFamily: 'monospace',
                                  ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 16),

                // ── Onayla Butonu ──────────────────────────────────────────────
                GradientFilledButtonIcon(
                  onPressed: _onConfirm,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Onayla ve Kaydet'),
                  minimumSize: const Size(double.infinity, 52),
                ),
                const SizedBox(height: 8),
                Text(
                  'Onaylamadan önce tüm bilgileri kontrol edin. '
                  'Kaydedilen bilgiler ilaç takibinizde kullanılacaktır.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Yardımcı Widget'lar ───────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context)
          .textTheme
          .titleSmall
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    );
  }
}

/// Düzenlenebilir alan — altında fuzzy match önerileri gösterir.
/// Plan kural: All extracted fields are editable before confirmation.
/// Plan kural: Fuzzy match candidates shown per field.
class _EditableField extends StatelessWidget {
  const _EditableField({
    required this.controller,
    required this.label,
    required this.icon,
    this.fuzzyMatches,
    this.onFuzzySelect,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final List<OcrFuzzyCandidate>? fuzzyMatches;
  final ValueChanged<String>? onFuzzySelect;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          validator: validator,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon),
            border: const OutlineInputBorder(),
          ),
        ),
        // Fuzzy match önerileri
        if (fuzzyMatches != null && fuzzyMatches!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: fuzzyMatches!.take(3).map((c) {
              return ActionChip(
                label: Text('${c.candidate} (${(c.score * 100).round()}%)'),
                onPressed: () => onFuzzySelect?.call(c.candidate),
                avatar: const Icon(Icons.auto_fix_high, size: 16),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}
