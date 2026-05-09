import 'package:equatable/equatable.dart';

import '../../../domain/entities/medication.dart';
import '../../../domain/entities/reminder.dart';

abstract class InteractionEvent extends Equatable {
  const InteractionEvent();

  @override
  List<Object?> get props => [];
}

/// Koşul 1: Yeni ilaç eklendikten sonra mevcut ilaçlarla etkileşim kontrolü.
final class NewMedicationInteractionRequested extends InteractionEvent {
  const NewMedicationInteractionRequested({
    required this.newMedication,
    required this.existingMedications,
  });

  final Medication newMedication;
  final List<Medication> existingMedications;

  @override
  List<Object?> get props => [newMedication, existingMedications];
}

/// Koşul 2: Çakışma tespit edildiğinde AI etkileşim bilgisi iste.
final class ConflictInteractionRequested extends InteractionEvent {
  const ConflictInteractionRequested({
    required this.medIdA,
    required this.medNameA,
    required this.medIdB,
    required this.medNameB,
    required this.timeDiffMinutes,
  });

  final String medIdA;
  final String medNameA;
  final String medIdB;
  final String medNameB;
  final int timeDiffMinutes;

  @override
  List<Object?> get props =>
      [medIdA, medIdB, timeDiffMinutes];
}

/// Koşul 3: Kullanıcı "Birlikte alınabilir mi?" butonuna bastı.
final class ExplicitInteractionQueried extends InteractionEvent {
  const ExplicitInteractionQueried({
    required this.medA,
    required this.medB,
  });

  final Medication medA;
  final Medication medB;

  @override
  List<Object?> get props => [medA.id, medB.id];
}

/// Çakışma tespiti için günlük hatırlatıcı listesi verildi.
final class ConflictDetectionRequested extends InteractionEvent {
  const ConflictDetectionRequested({required this.reminders});

  final List<Reminder> reminders;

  @override
  List<Object?> get props => [reminders];
}

/// Kullanıcı etkileşim ekranını kapattı / sıfırla.
final class InteractionReset extends InteractionEvent {
  const InteractionReset();
}
