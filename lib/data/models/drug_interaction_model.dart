import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/drug_interaction.dart';

/// Firestore `interactions/{interactionId}` dokümanını temsil eden DTO.
class DrugInteractionModel {
  const DrugInteractionModel({
    required this.id,
    required this.uid,
    required this.medIds,
    required this.warningLevel,
    required this.provider,
    required this.aiMessage,
    required this.createdAt,
    this.expiresAt,
  });

  final String id;
  final String uid;
  final List<String> medIds;
  final String warningLevel;
  final String provider;
  final String aiMessage;
  final DateTime createdAt;
  final DateTime? expiresAt;

  factory DrugInteractionModel.fromJson(
      Map<String, dynamic> json, String docId) {
    return DrugInteractionModel(
      id: docId,
      uid: json['uid'] as String? ?? '',
      medIds: List<String>.from(json['medIds'] as List),
      warningLevel: json['warningLevel'] as String? ?? 'none',
      provider: json['provider'] as String? ?? 'gemini_flash',
      aiMessage: json['aiMessage'] as String? ?? '',
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      expiresAt: json['expiresAt'] != null
          ? (json['expiresAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'medIds': medIds,
        'warningLevel': warningLevel,
        'provider': provider,
        'aiMessage': aiMessage,
        'createdAt': Timestamp.fromDate(createdAt),
        if (expiresAt != null) 'expiresAt': Timestamp.fromDate(expiresAt!),
      };

  DrugInteraction toEntity() => DrugInteraction(
        id: id,
        uid: uid,
        medIds: medIds,
        warningLevel: _parseWarningLevel(warningLevel),
        provider: provider,
        aiMessage: aiMessage,
        createdAt: createdAt,
        expiresAt: expiresAt,
      );

  factory DrugInteractionModel.fromEntity(DrugInteraction e) =>
      DrugInteractionModel(
        id: e.id,
        uid: e.uid,
        medIds: e.medIds,
        warningLevel: e.warningLevel.name,
        provider: e.provider,
        aiMessage: e.aiMessage,
        createdAt: e.createdAt,
        expiresAt: e.expiresAt,
      );

  static InteractionWarningLevel _parseWarningLevel(String value) =>
      InteractionWarningLevel.values.firstWhere(
        (e) => e.name == value,
        orElse: () => InteractionWarningLevel.none,
      );
}
