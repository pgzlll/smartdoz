import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/voice_intent.dart';
import 'bloc/voice_bloc.dart';
import 'bloc/voice_event.dart';
import 'bloc/voice_state.dart';

class VoiceAssistantScreen extends StatefulWidget {
  const VoiceAssistantScreen({super.key});

  @override
  State<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends State<VoiceAssistantScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.95, end: 1.12).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<VoiceBloc>().add(const VoiceStarted());
      }
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VoiceBloc, VoiceState>(
      listener: (context, state) async {
        // ── Navigasyon komutu
        if (state is VoiceNavigateTo && state.route.isNotEmpty) {
          await Future.delayed(const Duration(milliseconds: 400));
          if (context.mounted) {
            context.push(state.route, extra: state.extra);
          }
          return;
        }
        // ── Başarılı aksiyondan 2 sn sonra sıfırla
        if (state is VoiceConfirmed || state is VoiceActionExecuted) {
          await Future.delayed(const Duration(seconds: 2));
          if (context.mounted) {
            context.read<VoiceBloc>().add(const VoiceReset());
          }
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white70),
            onPressed: () {
              context.read<VoiceBloc>().add(const VoiceReset());
              context.pop();
            },
          ),
          title: const Text(
            'Sesli Asistan',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.help_outline_rounded, color: Colors.white60),
              onPressed: () => _showHelp(context),
            ),
          ],
        ),
        body: BlocBuilder<VoiceBloc, VoiceState>(
          builder: (context, state) {
            return SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  _StatusCard(state: state),
                  const SizedBox(height: 36),
                  _MicButton(state: state, pulseAnim: _pulseAnim),
                  const SizedBox(height: 32),
                  if (state is VoiceConfirmationPending)
                    _ConfirmationButtons(state: state)
                  else
                    _CommandHints(state: state),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _HelpSheet(),
    );
  }
}

// ── Status Card ─────────────────────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.state});
  final VoiceState state;

  @override
  Widget build(BuildContext context) {
    final (icon, title, subtitle, color) = _resolveContent(state);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 15)),
                  if (subtitle.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(subtitle,
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 12),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  (IconData, String, String, Color) _resolveContent(VoiceState s) {
    if (s is VoiceInitial) {
      return (
        Icons.mic_none_rounded,
        'Hazır',
        'Mikrofona dokunun ve konuşun',
        Colors.blueAccent,
      );
    }
    if (s is VoiceSessionReady) {
      final n = s.voiceReadoutMedIds.length;
      final proactive = s.proactiveReadCount;
      return (
        Icons.record_voice_over_rounded,
        n > 0 ? 'Sesli okuma aktif ($n ilaç)' : 'Hazır',
        n > 0
            ? proactive > 0
                ? 'Yaklaşan $proactive doz sesli okundu. Aldım / Ertele / Oku komutlarını kullanabilirsiniz.'
                : 'Öncelikli ilaçlarınız sesli okuma listesinde. Mikrofona dokunun.'
            : 'Mikrofona dokunun ve konuşun',
        Colors.tealAccent,
      );
    }
    if (s is VoiceListening) {
      return (
        Icons.graphic_eq_rounded,
        'Dinliyorum...',
        'Komutunuzu söyleyin',
        Colors.greenAccent,
      );
    }
    if (s is VoiceProcessing) {
      return (
        Icons.hourglass_empty_rounded,
        'İşleniyor...',
        '',
        Colors.orangeAccent,
      );
    }
    if (s is VoiceSnoozePickPending) {
      return (
        Icons.snooze_rounded,
        'Birden fazla hatırlatıcı',
        'Hangi ilacı erteleyeceğinizi mikrofona söyleyin (dinleme otomatik başlar)',
        Colors.amberAccent,
      );
    }
    if (s is VoiceReadingReminders) {
      return (
        Icons.volume_up_rounded,
        'Hatırlatıcılar Okunuyor',
        'Lütfen bekleyin...',
        Colors.cyanAccent,
      );
    }
    if (s is VoiceNavigateTo) {
      return (
        Icons.navigation_rounded,
        'Yönlendiriliyor...',
        s.route,
        Colors.purpleAccent,
      );
    }
    if (s is VoiceConfirmationPending) {
      return (
        Icons.help_outline_rounded,
        '${s.reminderName} için onay gerekli',
        s.intent == VoiceIntent.taken
            ? 'Bu ilacı aldığınızı onaylıyor musunuz?'
            : 'Bu dozu atlamak istediğinizi onaylıyor musunuz?',
        Colors.amberAccent,
      );
    }
    if (s is VoiceActionExecuted) {
      return (
        Icons.check_circle_outline_rounded,
        s.intent.label,
        s.reminderName != null ? '${s.reminderName} için işlem yapıldı' : '',
        Colors.greenAccent,
      );
    }
    if (s is VoiceConfirmed) {
      return (
        Icons.check_circle_rounded,
        'Tamamlandı',
        s.reminderName != null
            ? '${s.reminderName} başarıyla güncellendi'
            : 'İşlem gerçekleşti',
        Colors.greenAccent,
      );
    }
    if (s is VoiceCancelled) {
      return (
        Icons.cancel_outlined,
        'İptal',
        s.reason.isNotEmpty ? s.reason : 'Komut iptal edildi',
        Colors.redAccent,
      );
    }
    if (s is VoicePermissionDenied) {
      return (
        Icons.mic_off_rounded,
        'Mikrofon İzni Yok',
        'Ayarlardan mikrofon iznini açın',
        Colors.redAccent,
      );
    }
    if (s is VoiceUnavailable) {
      return (
        Icons.error_outline_rounded,
        'Kullanılamıyor',
        s.reason,
        Colors.redAccent,
      );
    }
    if (s is VoiceError) {
      return (
        Icons.error_outline_rounded,
        'Hata',
        s.message,
        Colors.redAccent,
      );
    }
    return (Icons.mic_none_rounded, 'Hazır', '', Colors.blueAccent);
  }
}

// ── Mic Button ───────────────────────────────────────────────────────────────

class _MicButton extends StatelessWidget {
  const _MicButton({required this.state, required this.pulseAnim});
  final VoiceState state;
  final Animation<double> pulseAnim;

  @override
  Widget build(BuildContext context) {
    final isListening = state is VoiceListening;
    final soundLevel =
        isListening ? (state as VoiceListening).soundLevel : 0.0;
    final normalizedLevel = (soundLevel / 10).clamp(0.0, 1.0);
    final scale = 1.0 + normalizedLevel * 0.3;

    final isLoading = state is VoiceProcessing || state is VoiceReadingReminders;
    final isConfirm = state is VoiceConfirmationPending;

    return AnimatedBuilder(
      animation: pulseAnim,
      builder: (context, child) {
        final animScale = isListening ? pulseAnim.value + normalizedLevel * 0.2 : 1.0;
        return Transform.scale(
          scale: isListening ? animScale : scale,
          child: child,
        );
      },
      child: GestureDetector(
        onTap: isLoading || isConfirm
            ? null
            : () {
                if (state is VoiceCancelled ||
                    state is VoiceActionExecuted ||
                    state is VoiceConfirmed ||
                    state is VoiceNavigateTo ||
                    state is VoiceError) {
                  context.read<VoiceBloc>().add(const VoiceReset());
                } else {
                  context.read<VoiceBloc>().add(const VoiceListenRequested());
                }
              },
        child: Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isListening
                  ? [Colors.red.shade600, Colors.red.shade900]
                  : isLoading
                      ? [Colors.orange.shade600, Colors.orange.shade900]
                      : [const Color(0xFF3B82F6), const Color(0xFF1D4ED8)],
            ),
            boxShadow: [
              BoxShadow(
                color: (isListening ? Colors.red : Colors.blue)
                    .withValues(alpha: 0.4),
                blurRadius: isListening ? 32 : 16,
                spreadRadius: isListening ? 6 : 2,
              ),
            ],
          ),
          child: isLoading
              ? const Padding(
                  padding: EdgeInsets.all(36),
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Icon(
                  isListening ? Icons.stop_rounded : Icons.mic_rounded,
                  size: 52,
                  color: Colors.white,
                ),
        ),
      ),
    );
  }
}

// ── Confirmation Buttons ─────────────────────────────────────────────────────

class _ConfirmationButtons extends StatelessWidget {
  const _ConfirmationButtons({required this.state});
  final VoiceConfirmationPending state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          Text(
            state.intent == VoiceIntent.taken
                ? '"${state.reminderName}" alındı mı?'
                : '"${state.reminderName}" dozu atlanacak mı?',
            style: const TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => context
                      .read<VoiceBloc>()
                      .add(const VoiceActionRejected()),
                  icon: const Icon(Icons.close_rounded, color: Colors.red),
                  label: const Text('Hayır',
                      style: TextStyle(color: Colors.red, fontSize: 15)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => context
                      .read<VoiceBloc>()
                      .add(const VoiceActionConfirmed()),
                  icon: const Icon(Icons.check_rounded, color: Colors.white),
                  label: const Text('Evet',
                      style: TextStyle(color: Colors.white, fontSize: 15)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Command Hints ────────────────────────────────────────────────────────────

class _CommandHints extends StatelessWidget {
  const _CommandHints({required this.state});
  final VoiceState state;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kullanabileceğiniz komutlar:',
              style: TextStyle(
                  color: Colors.white54,
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _HintGroup(
              icon: Icons.medication_rounded,
              color: Colors.greenAccent,
              title: 'Doz İşlemleri',
              hints: const [
                '"İçtim" veya "Aldım" — sıradaki doz',
                '"Atla" — bu dozu atla',
                '"Ertele" — 30 dakika ertele (birden fazla hatırlatıcıda hangi ilaç sorulur)',
              ],
            ),
            const SizedBox(height: 14),
            _HintGroup(
              icon: Icons.volume_up_rounded,
              color: Colors.cyanAccent,
              title: 'Hatırlatıcılar',
              hints: const [
                '"Oku" veya "Bugün ne var" — bugünkü dozları sesli oku',
                '"Hatırlatıcılar" — hatırlatıcı listesine git',
              ],
            ),
            const SizedBox(height: 14),
            _HintGroup(
              icon: Icons.navigation_rounded,
              color: Colors.purpleAccent,
              title: 'Uygulama Kontrolü',
              hints: const [
                '"Takvime git" — takvim ekranına git',
                '"Ana sayfa" — ilaç listesine dön',
                '"İlaç ekle" — ilaç ekleme formunu aç',
                '"İlaç etkileşimi" veya "etkileşim analizi" — etkileşim sayfası',
                '"Dur" veya "iptal" — konuşmayı veya sesli okumayı kes',
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _HintGroup extends StatelessWidget {
  const _HintGroup({
    required this.icon,
    required this.color,
    required this.title,
    required this.hints,
  });

  final IconData icon;
  final Color color;
  final String title;
  final List<String> hints;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 8),
              Text(title,
                  style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          ...hints.map(
            (h) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ',
                      style: TextStyle(color: Colors.white38, fontSize: 12)),
                  Expanded(
                    child: Text(h,
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Help Sheet ───────────────────────────────────────────────────────────────

class _HelpSheet extends StatelessWidget {
  const _HelpSheet();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Sesli Asistan Yardım',
            style: TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const _HelpItem(
            icon: Icons.mic_rounded,
            text:
                'Mikrofon butonuna dokunun, komutunuzu söyleyin, butona tekrar dokunarak durdurun.',
          ),
          const SizedBox(height: 12),
          const _HelpItem(
            icon: Icons.medication_rounded,
            text:
                '"İçtim", "Ertele", "Atla" — sıralı hatırlatıcı seçimi. Birden fazla ilaçta "Ertele" için ad söylersiniz. "Dur" ile kesilir.',
          ),
          const SizedBox(height: 12),
          const _HelpItem(
            icon: Icons.medical_information_rounded,
            text:
                'İlaç etkileşimi: "İlaç etkileşimi" veya "etkileşim analizi" deyin. Açılan sayfada iki ilacın adını sırayla söyleyin; sonuç otomatik okunur.',
          ),
          const SizedBox(height: 12),
          const _HelpItem(
            icon: Icons.volume_up_rounded,
            text:
                '"Oku" veya "Bugün ne var" diyince bugünkü tüm dozlarınız sesli okunur. Görme engelliler için idealdir.',
          ),
          const SizedBox(height: 12),
          const _HelpItem(
            icon: Icons.navigation_rounded,
            text:
                '"Takvime git", "Ana sayfa", "İlaç ekle" gibi komutlarla uygulamayı sesle kontrol edebilirsiniz.',
          ),
        ],
      ),
    );
  }
}

class _HelpItem extends StatelessWidget {
  const _HelpItem({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.blueAccent, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
              softWrap: true),
        ),
      ],
    );
  }
}
