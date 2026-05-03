/// OCR domain entities — saf Dart, hiçbir Firebase/Flutter importu yok.
/// firebase_schema.md'deki ocrJobs ve ocrResults koleksiyonlarını yansıtır.

// ── OcrJob ────────────────────────────────────────────────────────────────────

enum OcrJobStatus { queued, processing, done, failed }

class OcrJob {
  const OcrJob({
    required this.id,
    required this.uid,
    required this.imageStoragePath,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.errorMessage,
  });

  final String id;
  final String uid;
  final String imageStoragePath; // Cloud Storage path: users/{uid}/ocr/{jobId}.jpg
  final OcrJobStatus status;
  final String? errorMessage;
  final DateTime createdAt;
  final DateTime updatedAt;
}

// ── OcrExtractedFields ────────────────────────────────────────────────────────

class OcrExtractedFields {
  const OcrExtractedFields({
    this.name,
    this.dosage,
    this.frequency,
    this.schedule,
  });

  final String? name;
  final String? dosage;
  final String? frequency;
  final List<String>? schedule; // Parsed time slots e.g. ["08:00", "20:00"]

  OcrExtractedFields copyWith({
    String? name,
    String? dosage,
    String? frequency,
    List<String>? schedule,
  }) {
    return OcrExtractedFields(
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      schedule: schedule ?? this.schedule,
    );
  }
}

// ── OcrFuzzyCandidate ─────────────────────────────────────────────────────────

class OcrFuzzyCandidate {
  const OcrFuzzyCandidate({required this.candidate, required this.score});
  final String candidate;
  final double score; // 0.0–1.0 Levenshtein ratio
}

// ── OcrResultStatus ───────────────────────────────────────────────────────────

enum OcrResultStatus { pendingUserConfirmation, confirmed, rejected }

// ── OcrResult ─────────────────────────────────────────────────────────────────

class OcrResult {
  const OcrResult({
    required this.id,
    required this.jobId,
    required this.uid,
    required this.extractedFields,
    required this.fuzzyMatches,
    required this.status,
    required this.createdAt,
    this.confirmedAt,
  });

  final String id;
  final String jobId; // ref to ocrJobs/{jobId}
  final String uid;
  final OcrExtractedFields extractedFields;
  final Map<String, List<OcrFuzzyCandidate>> fuzzyMatches;
  final OcrResultStatus status;
  final DateTime createdAt;
  final DateTime? confirmedAt;

  OcrResult copyWith({
    OcrExtractedFields? extractedFields,
    OcrResultStatus? status,
    DateTime? confirmedAt,
  }) {
    return OcrResult(
      id: id,
      jobId: jobId,
      uid: uid,
      extractedFields: extractedFields ?? this.extractedFields,
      fuzzyMatches: fuzzyMatches,
      status: status ?? this.status,
      createdAt: createdAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
    );
  }
}
