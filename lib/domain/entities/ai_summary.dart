import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_summary.freezed.dart';

/// AI tarafından üretilen prospektüs özeti — önbellekte saklanır.
/// summaryText her zaman zorunlu yasal uyarıyı içerir.
@freezed
class AiSummary with _$AiSummary {
  const factory AiSummary({
    required String medId,
    required String uid,
    required String provider,
    required String summaryText,
    required String disclaimer,
    required DateTime createdAt,
    DateTime? expiresAt,
  }) = _AiSummary;
}
