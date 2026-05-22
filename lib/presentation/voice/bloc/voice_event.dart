import 'package:equatable/equatable.dart';

import '../../../domain/entities/voice_intent.dart';

sealed class VoiceEvent extends Equatable {
  const VoiceEvent();
  @override
  List<Object?> get props => [];
}

/// Dinleme başlatma isteği.
final class VoiceListenRequested extends VoiceEvent {
  const VoiceListenRequested();
}

/// Dinleme durdurma isteği (kullanıcı butona tekrar bastı).
final class VoiceListenStopped extends VoiceEvent {
  const VoiceListenStopped();
}

/// STT ses seviyesi değişti (animasyon için).
final class VoiceSoundLevelChanged extends VoiceEvent {
  const VoiceSoundLevelChanged(this.level);
  final double level;
  @override
  List<Object?> get props => [level];
}

/// STT sonucu geldi, intent belirlendi.
final class VoiceResultReceived extends VoiceEvent {
  const VoiceResultReceived(this.result);
  final VoiceResult result;
  @override
  List<Object?> get props => [result];
}

/// Kullanıcı kritik işlemi onayladı (TAKEN/SKIPPED için).
final class VoiceActionConfirmed extends VoiceEvent {
  const VoiceActionConfirmed();
}

/// Kullanıcı kritik işlemi reddetti.
final class VoiceActionRejected extends VoiceEvent {
  const VoiceActionRejected();
}

/// Ekranı başlangıç durumuna sıfırla.
final class VoiceReset extends VoiceEvent {
  const VoiceReset();
}

/// Sesli asistan açıldı — Phase 9 sesli okuma tercihlerini yükle.
final class VoiceStarted extends VoiceEvent {
  const VoiceStarted();
}
