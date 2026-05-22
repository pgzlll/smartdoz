import 'package:equatable/equatable.dart';

import '../../../domain/entities/reminder.dart';
import '../../../domain/entities/voice_intent.dart';

sealed class VoiceState extends Equatable {
  const VoiceState();
  @override
  List<Object?> get props => [];
}

/// Başlangıç — mikrofon butonu hazır.
final class VoiceInitial extends VoiceState {
  const VoiceInitial();
}

/// Oturum hazır — Phase 9 sesli okuma ilaçları yüklendi.
final class VoiceSessionReady extends VoiceState {
  const VoiceSessionReady({
    required this.voiceReadoutMedIds,
    this.proactiveReadCount = 0,
  });

  final Set<String> voiceReadoutMedIds;
  final int proactiveReadCount;

  @override
  List<Object?> get props => [voiceReadoutMedIds, proactiveReadCount];
}

/// Mikrofon izni yok.
final class VoicePermissionDenied extends VoiceState {
  const VoicePermissionDenied();
}

/// STT kullanılamıyor (cihazda konuşma tanıma yok).
final class VoiceUnavailable extends VoiceState {
  const VoiceUnavailable(this.reason);
  final String reason;
  @override
  List<Object?> get props => [reason];
}

/// Aktif dinleme — ses animasyonu için [soundLevel] kullanılır.
final class VoiceListening extends VoiceState {
  const VoiceListening({this.soundLevel = 0.0});
  final double soundLevel;
  @override
  List<Object?> get props => [soundLevel];
}

/// STT sonucu işleniyor.
final class VoiceProcessing extends VoiceState {
  const VoiceProcessing();
}

/// Kritik olmayan intent tanındı ve doğrudan uygulandı.
final class VoiceActionExecuted extends VoiceState {
  const VoiceActionExecuted({
    required this.intent,
    required this.transcription,
    this.reminderName,
  });
  final VoiceIntent intent;
  final String transcription;
  final String? reminderName;
  @override
  List<Object?> get props => [intent, transcription, reminderName];
}

/// Kritik intent (TAKEN/SKIPPED) — kullanıcı onayı bekleniyor.
final class VoiceConfirmationPending extends VoiceState {
  const VoiceConfirmationPending({
    required this.intent,
    required this.transcription,
    required this.reminderName,
    required this.reminderId,
    this.medId = '',
  });
  final VoiceIntent intent;
  final String transcription;
  final String reminderName;
  final String reminderId;

  /// Stok düşümü için medication ID.
  final String medId;

  @override
  List<Object?> get props =>
      [intent, transcription, reminderName, reminderId, medId];
}

/// Onay alındı, işlem gerçekleşti.
final class VoiceConfirmed extends VoiceState {
  const VoiceConfirmed({required this.intent, this.reminderName});
  final VoiceIntent intent;
  final String? reminderName;
  @override
  List<Object?> get props => [intent, reminderName];
}

/// Onay reddedildi veya bilinmeyen komut.
final class VoiceCancelled extends VoiceState {
  const VoiceCancelled({this.reason = ''});
  final String reason;
  @override
  List<Object?> get props => [reason];
}

/// Birden fazla hatırlatıcı var — hangisinin erteleneceği sesle seçiliyor.
final class VoiceSnoozePickPending extends VoiceState {
  const VoiceSnoozePickPending({required this.candidates});
  final List<Reminder> candidates;
  @override
  List<Object?> get props => [candidates];
}

/// TTS hatırlatıcı okuması devam ediyor.
final class VoiceReadingReminders extends VoiceState {
  const VoiceReadingReminders();
}

/// Navigasyon komutu — UI bu state'i dinleyip route'a gitmelidir.
final class VoiceNavigateTo extends VoiceState {
  const VoiceNavigateTo(this.route, {this.extra});
  final String route;

  /// GoRouter extra — örn. List<Medication> veya Map<String, dynamic>.
  final Object? extra;

  @override
  List<Object?> get props => [route, extra];
}

/// Bir hata oluştu.
final class VoiceError extends VoiceState {
  const VoiceError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
