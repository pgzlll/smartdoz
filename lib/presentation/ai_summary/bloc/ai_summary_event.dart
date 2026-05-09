import 'package:equatable/equatable.dart';

import '../../../domain/entities/medication.dart';

abstract class AiSummaryEvent extends Equatable {
  const AiSummaryEvent();

  @override
  List<Object?> get props => [];
}

/// Kullanıcı bir ilaç için prospektüs özeti istedi.
final class SummaryRequested extends AiSummaryEvent {
  const SummaryRequested({
    required this.medication,
    required this.uid,
  });

  final Medication medication;
  final String uid;

  @override
  List<Object?> get props => [medication.id, uid];
}

/// Kullanıcı prospektüs fotoğrafı çekti — ML Kit metni çıkardı,
/// Gemini'ye gönderilecek.
final class ProspectusOcrCompleted extends AiSummaryEvent {
  const ProspectusOcrCompleted({
    required this.medication,
    required this.uid,
    required this.rawOcrText,
  });

  final Medication medication;
  final String uid;
  final String rawOcrText;

  @override
  List<Object?> get props => [medication.id, rawOcrText];
}

/// Özet ekranı kapatıldı / sıfırla.
final class SummaryReset extends AiSummaryEvent {
  const SummaryReset();
}
