import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../domain/entities/reminder.dart';
import '../../domain/entities/voice_intent.dart';
import '../../domain/services/voice_readout_policy.dart';

/// STT + TTS işlemlerini asenkron olarak yöneten singleton servis.
/// UI donmasını önlemek için tüm işlemler await ile yönetilir.
class VoiceService {
  VoiceService._();
  static final VoiceService instance = VoiceService._();

  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _sttInitialized = false;
  bool _ttsInitialized = false;

  static const double _confidenceThreshold = 0.55;
  static const String _locale = 'tr-TR';

  // ── Başlatma ────────────────────────────────────────────────────────────────

  Future<bool> initialize() async {
    await _initTts();
    return _initStt();
  }

  Future<bool> _initStt() async {
    if (_sttInitialized) return true;
    try {
      _sttInitialized = await _stt.initialize(
        onError: (e) => debugPrint('[VoiceService STT error] $e'),
        debugLogging: false,
      );
    } catch (e) {
      debugPrint('[VoiceService] STT init failed: $e');
      _sttInitialized = false;
    }
    return _sttInitialized;
  }

  Future<void> _initTts() async {
    if (_ttsInitialized) return;
    try {
      await _tts.setLanguage(_locale);
      await _tts.setSpeechRate(0.5);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _ttsInitialized = true;
    } catch (e) {
      debugPrint('[VoiceService] TTS init failed: $e');
    }
  }

  // ── İzin ────────────────────────────────────────────────────────────────────

  Future<bool> requestMicPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<bool> hasMicPermission() async {
    final status = await Permission.microphone.status;
    return status.isGranted;
  }

  // ── STT ─────────────────────────────────────────────────────────────────────

  bool get isListening => _stt.isListening;

  /// Dinlemeye başlar. [onSoundLevel] UI animasyonu için her karede tetiklenir.
  Future<void> startListening({
    required void Function(VoiceResult) onResult,
    void Function(double level)? onSoundLevel,
    void Function()? onListeningDone,
  }) async {
    await stopSpeaking();
    if (!_sttInitialized) {
      final ok = await _initStt();
      if (!ok) return;
    }
    if (_stt.isListening) await _stt.stop();

    await _stt.listen(
      localeId: _locale,
      listenFor: const Duration(seconds: 8),
      pauseFor: const Duration(seconds: 3),
      onSoundLevelChange: onSoundLevel,
      onResult: (SpeechRecognitionResult result) {
        if (result.finalResult) {
          final transcription = result.recognizedWords.trim().toLowerCase();
          final confidence = result.confidence > 0
              ? result.confidence
              : _confidenceThreshold + 0.01;
          final intent = _classify(transcription);
          onResult(VoiceResult(
            intent: intent,
            transcription: transcription,
            confidence: confidence,
          ));
          onListeningDone?.call();
        }
      },
    );
  }

  Future<void> stopListening() async {
    if (_stt.isListening) await _stt.stop();
  }

  Future<void> cancelListening() async {
    if (_stt.isListening) await _stt.cancel();
  }

  /// Tek bir final transcript döndürür (ilaç adı vb.). Timeout'ta null.
  Future<String?> listenOnceRaw({
    Duration listenFor = const Duration(seconds: 14),
  }) async {
    await stopSpeaking();
    if (!_sttInitialized) {
      final ok = await _initStt();
      if (!ok) return null;
    }
    if (_stt.isListening) await _stt.stop();

    final completer = Completer<String?>();
    var completed = false;

    Future<void> complete(String? value) async {
      if (completed) return;
      completed = true;
      if (_stt.isListening) await _stt.stop();
      if (!completer.isCompleted) completer.complete(value);
    }

    final timer = Timer(listenFor + const Duration(seconds: 3), () {
      complete(null);
    });

    try {
      await _stt.listen(
        localeId: _locale,
        listenFor: listenFor,
        pauseFor: const Duration(seconds: 3),
        onResult: (SpeechRecognitionResult result) {
          if (result.finalResult) {
            timer.cancel();
            final text = result.recognizedWords.trim().toLowerCase();
            complete(text.isEmpty ? null : text);
          }
        },
      );
      if (!completed) await complete(null);
    } catch (_) {
      timer.cancel();
      await complete(null);
    } finally {
      timer.cancel();
    }

    return completer.future;
  }

  // ── Intent Sınıflandırma ────────────────────────────────────────────────────

  VoiceIntent _classify(String text) {
    if (_matchesVoiceStop(text)) return VoiceIntent.voiceStop;
    if (_matchesNavInteraction(text)) return VoiceIntent.navigateInteraction;
    if (_matchesNavProspectus(text)) return VoiceIntent.navigateProspectus;
    if (_matchesNavOcr(text)) return VoiceIntent.navigateOcrMedication;
    if (_matchesNavCalendar(text)) return VoiceIntent.navigateCalendar;
    if (_matchesNavHome(text)) return VoiceIntent.navigateHome;
    if (_matchesNavAddMed(text)) return VoiceIntent.navigateAddMedication;
    if (_matchesReadReminders(text)) return VoiceIntent.readReminders;
    if (_matchesTaken(text)) return VoiceIntent.taken;
    if (_matchesSkipped(text)) return VoiceIntent.skipped;
    if (_matchesSnoozed(text)) return VoiceIntent.snoozed;
    return VoiceIntent.unknown;
  }

  bool _matchesVoiceStop(String t) => _anyOf(t, [
        'durdur', 'iptal', 'vazgeç', 'vazgec', 'yeter',
        'sustur', 'konuşmayı kes', 'konusmayi kes',
      ]) ||
      t == 'dur' ||
      t == 'kes' ||
      t == 'sus';

  bool _matchesTaken(String t) => _anyOf(t, [
        'içtim', 'aldım', 'içiyorum', 'alıyorum', 'içtik', 'aldık',
        'kullandım', 'tamamlandı', 'bitti', 'tamam içtim', 'tamam aldım',
      ]);

  bool _matchesSkipped(String t) => _anyOf(t, [
        'atla', 'atladım', 'almadım', 'içmedim', 'geç', 'geçiyorum',
        'atlıyorum', 'bu seferlik atla', 'almayacağım', 'istemiyorum',
      ]);

  bool _matchesSnoozed(String t) => _anyOf(t, [
        'ertele', 'erteliyorum', 'sonra', 'biraz sonra', 'bekle',
        'bekliyorum', 'daha sonra', 'yarım saat sonra', 'on dakika sonra',
      ]);

  bool _matchesReadReminders(String t) => _anyOf(t, [
        'oku', 'hatırlatıcılar', 'ilaçlarım', 'bugün ne var',
        'hatırlat', 'ne zaman', 'ilaç zamanı', 'listele', 'söyle',
      ]);

  bool _matchesNavCalendar(String t) => _anyOf(t, [
        'takvim', 'takvime git', 'hatırlatıcılara git', 'hatırlatıcılarım',
        'programa git', 'programa bak',
      ]);

  bool _matchesNavHome(String t) => _anyOf(t, [
        'ana sayfa', 'ana ekran', 'anasayfa', 'başa dön', 'geri dön',
        'ilaç listesi', 'ilaçlara git',
      ]);

  bool _matchesNavAddMed(String t) => _anyOf(t, [
        'ilaç ekle', 'yeni ilaç', 'ilaç kaydet', 'ilaç gir',
      ]);

  bool _matchesNavOcr(String t) => _anyOf(t, [
        'fotoğrafla ekle', 'kamerayla ekle', 'ilaç tara', 'etiketi tara',
        'barkod', 'kamera ile ilaç',
      ]);

  bool _matchesNavInteraction(String t) => _anyOf(t, [
        'etkileşim', 'etkilesim',
        'ilaç etkileşimi', 'ilac etkilesimi', 'ilaç etkilesimi',
        'birlikte alınabilir', 'birlikte alinabilir', 'birlikte kullanım',
        'çakışma', 'cakisma',
        'etkileşim analizi', 'etkilesim analizi',
        'ilaçları kontrol', 'ilaclari kontrol', 'ilaç kontrol',
        'etkileşim sayfası', 'etkilesim sayfasina',
        'etkileşim ekranı',
        'ilaç çifti', 'ilac cifti',
      ]);

  bool _matchesNavProspectus(String t) => _anyOf(t, [
        'prospektüs', 'ilaç özeti', 'prospektüs özeti', 'ilaç bilgisi',
        'prospektüs tara', 'prospektüsü oku', 'kağıdı tara',
      ]);

  bool _anyOf(String text, List<String> keywords) =>
      keywords.any((k) => text.contains(k));

  // ── TTS ─────────────────────────────────────────────────────────────────────

  Future<void> speak(String text, {double? speechRate}) async {
    if (!_ttsInitialized) await _initTts();
    await _tts.stop();
    if (speechRate != null) {
      await _tts.setSpeechRate(speechRate.clamp(0.1, 1.0));
    }
    await _tts.speak(text);
  }

  Future<void> _speakAtRate(String text, double rate) async {
    await speak(text, speechRate: rate);
  }

  /// Yaklaşan sesli okuma öncelikli dozları kısa özetler (ekran açılışı).
  Future<void> readProactiveVoiceReadout({
    required List<Reminder> reminders,
    required Set<String> voiceReadoutMedIds,
    required DateTime Function(Reminder) effectiveDue,
  }) async {
    final due = VoiceReadoutPolicy.dueForProactiveReadout(
      reminders: reminders,
      voiceReadoutMedIds: voiceReadoutMedIds,
      effectiveDue: effectiveDue,
    );
    if (due.isEmpty) return;

    final buffer = StringBuffer('Sesli okuma hatırlatması. ');
    for (final r in due) {
      final when = effectiveDue(r);
      final clock = DateTime.now();
      final late = when.isBefore(clock);
      buffer.write(
        late
            ? '${r.medicationName}, ${r.dosage}, planlanan saat ${_formatTime(when)}, süresi geçmiş. '
            : '${r.medicationName}, ${r.dosage}, saat ${_formatTime(when)}. ',
      );
    }
    await _speakAtRate(buffer.toString(), VoiceReadoutPolicy.readoutSpeechRate);
    await setSpeechRate(VoiceReadoutPolicy.defaultSpeechRate);
  }

  /// Bugünkü tüm hatırlatıcıları TTS ile sesli okur.
  /// [voiceReadoutMedIds]: Phase 9 onaylı ilaçlar önce ve daha yavaş okunur.
  Future<void> readRemindersAloud(
    List<Reminder> reminders, {
    Set<String> voiceReadoutMedIds = const {},
    DateTime Function(Reminder)? effectiveDue,
  }) async {
    if (!_ttsInitialized) await _initTts();
    await _tts.stop();

    final dueFn = effectiveDue ?? (r) => r.plannedAt;
    final now = DateTime.now();
    final today = reminders
        .where((r) {
          final d = dueFn(r);
          return d.day == now.day &&
              d.month == now.month &&
              d.year == now.year;
        })
        .toList()
      ..sort((a, b) => dueFn(a).compareTo(dueFn(b)));

    if (today.isEmpty) {
      await _tts.speak('Bugün için kayıtlı ilaç hatırlatıcısı bulunmuyor.');
      return;
    }

    final pending = today
        .where(
          (r) =>
              r.status == ReminderStatus.pending ||
              r.status == ReminderStatus.notified,
        )
        .toList();
    final snoozed =
        today.where((r) => r.status == ReminderStatus.snoozed).toList();
    final acked = today.where((r) => r.status == ReminderStatus.acked).toList();
    final missed =
        today.where((r) => r.status == ReminderStatus.missed).toList();

    final priorityPending = pending
        .where((r) => voiceReadoutMedIds.contains(r.medId))
        .toList();
    final regularPending = pending
        .where((r) => !voiceReadoutMedIds.contains(r.medId))
        .toList();

    if (priorityPending.isNotEmpty) {
      final priorityBuf = StringBuffer(
        'Öncelikli sesli okuma ilaçlarınız, bekleyen dozlar: ',
      );
      for (final r in priorityPending) {
        priorityBuf.write(
          '${r.medicationName}, ${r.dosage}, saat ${_formatTime(dueFn(r))}. ',
        );
      }
      await _speakAtRate(
        priorityBuf.toString(),
        VoiceReadoutPolicy.readoutSpeechRate,
      );
    }

    final buffer = StringBuffer();
    if (regularPending.isNotEmpty) {
      buffer.write('Diğer bekleyen dozlarınız: ');
      for (final r in regularPending) {
        buffer.write(
          '${r.medicationName}, ${r.dosage}, saat ${_formatTime(dueFn(r))}. ',
        );
      }
    }
    if (snoozed.isNotEmpty) {
      buffer.write('Ertelenen dozlarınız: ');
      for (final r in snoozed) {
        final erteleme = r.snoozedUntil != null
            ? 'saat ${_formatTime(r.snoozedUntil!)} için ertelendi'
            : 'ertelendi';
        buffer.write('${r.medicationName}, ${r.dosage}, $erteleme. ');
      }
    }
    if (acked.isNotEmpty) {
      buffer.write('Aldığınız dozlar: ');
      for (final r in acked) {
        buffer.write(
          '${r.medicationName}, saat ${_formatTime(dueFn(r))}. ',
        );
      }
    }
    if (missed.isNotEmpty) {
      buffer.write('Kaçırılan dozlar: ');
      for (final r in missed) {
        buffer.write(
          '${r.medicationName}, saat ${_formatTime(dueFn(r))}. ',
        );
      }
    }

    if (buffer.isNotEmpty) {
      await _speakAtRate(
        buffer.toString(),
        VoiceReadoutPolicy.defaultSpeechRate,
      );
    } else if (priorityPending.isEmpty) {
      await _tts.speak('Bugün için bekleyen doz bulunmuyor.');
    }
  }

  /// "18:20" → TTS için "18:20" yazılır; TTS motoru bunu "on sekiz yirmi" okur.
  String _formatTime(DateTime dt) {
    final h = dt.hour.toString();
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> stopSpeaking() async => _tts.stop();

  bool get isSpeaking => false;

  Future<void> setSpeechRate(double rate) async {
    await _tts.setSpeechRate(rate.clamp(0.1, 1.0));
  }

  // ── Onay Cümlesi ────────────────────────────────────────────────────────────

  String confirmationPromptFor(VoiceIntent intent) => switch (intent) {
        VoiceIntent.taken =>
          'İlacı aldığınızı onaylamak istiyor musunuz? Evet veya Hayır deyin.',
        VoiceIntent.skipped =>
          'Bu dozu atlamak istediğinizi onaylamak istiyor musunuz? Evet veya Hayır deyin.',
        VoiceIntent.voiceStop => '',
        _ => '',
      };

  VoiceIntent? parseConfirmation(String text) {
    final t = text.toLowerCase();
    if (_anyOf(t, ['evet', 'tamam', 'onaylıyorum', 'doğru', 'onayla'])) {
      return VoiceIntent.taken;
    }
    if (_anyOf(t, ['hayır', 'iptal', 'vazgeç', 'dur'])) {
      return null;
    }
    return null;
  }

  // ── Temizlik ─────────────────────────────────────────────────────────────────

  Future<void> dispose() async {
    await cancelListening();
    await _tts.stop();
  }
}
