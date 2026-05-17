import 'package:freezed_annotation/freezed_annotation.dart';

part 'drug_interaction.freezed.dart';

/// İlaç etkileşim sonucu — AI tarafından üretilen, önbellekte saklanan veri.
/// Yalnızca bilgilendirme amaçlıdır; tıbbi karar aracı değildir.
@freezed
class DrugInteraction with _$DrugInteraction {
  const factory DrugInteraction({
    required String id,
    required String uid,
    required List<String> medIds,
    required InteractionWarningLevel warningLevel,
    required String provider,
    required String aiMessage,   // Zorunlu yasal uyarı içinde sarılmış mesaj
    required DateTime createdAt,
    DateTime? expiresAt,
  }) = _DrugInteraction;
}

enum InteractionWarningLevel {
  none,
  low,
  moderate,
  high;

  String get label {
    return switch (this) {
      InteractionWarningLevel.none     => 'Bilinen etkileşim yok',
      InteractionWarningLevel.low      => 'Düşük düzey dikkat',
      InteractionWarningLevel.moderate => 'Orta düzey dikkat önerilir',
      InteractionWarningLevel.high     => 'Yüksek düzey — doktor kontrolü önerilir',
    };
  }
}
