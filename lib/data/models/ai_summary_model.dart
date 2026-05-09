import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/ai_summary.dart';

/// Firestore `ai_summaries/{medId}` dokümanını temsil eden DTO.
class AiSummaryModel {
  const AiSummaryModel({
    required this.medId,
    required this.uid,
    required this.provider,
    required this.summaryText,
    required this.disclaimer,
    required this.createdAt,
    this.expiresAt,
  });

  final String medId;
  final String uid;
  final String provider;
  final String summaryText;
  final String disclaimer;
  final DateTime createdAt;
  final DateTime? expiresAt;

  factory AiSummaryModel.fromJson(Map<String, dynamic> json, String docId) {
    return AiSummaryModel(
      medId: docId,
      uid: json['uid'] as String? ?? '',
      provider: json['provider'] as String? ?? 'gemini_flash',
      summaryText: json['summaryText'] as String? ?? '',
      disclaimer: json['disclaimer'] as String? ??
          '⚠️ Bu bilgi yalnızca genel bilgi amaçlıdır ve tıbbi tavsiye '
              'niteliği taşımaz. Lütfen doktorunuza veya eczacınıza danışın.',
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      expiresAt: json['expiresAt'] != null
          ? (json['expiresAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'provider': provider,
        'summaryText': summaryText,
        'disclaimer': disclaimer,
        'createdAt': Timestamp.fromDate(createdAt),
        if (expiresAt != null) 'expiresAt': Timestamp.fromDate(expiresAt!),
      };

  AiSummary toEntity() => AiSummary(
        medId: medId,
        uid: uid,
        provider: provider,
        summaryText: summaryText,
        disclaimer: disclaimer,
        createdAt: createdAt,
        expiresAt: expiresAt,
      );

  factory AiSummaryModel.fromEntity(AiSummary e) => AiSummaryModel(
        medId: e.medId,
        uid: e.uid,
        provider: e.provider,
        summaryText: e.summaryText,
        disclaimer: e.disclaimer,
        createdAt: e.createdAt,
        expiresAt: e.expiresAt,
      );
}
