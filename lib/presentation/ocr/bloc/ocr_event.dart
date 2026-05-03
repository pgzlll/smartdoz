part of 'ocr_bloc.dart';

abstract class OcrEvent {}

/// Kullanıcı kameradan veya galeriden fotoğraf seçti — ML Kit işlemi başlıyor
class OcrJobSubmitted extends OcrEvent {
  OcrJobSubmitted({required this.uid, required this.imagePath});
  final String uid;
  final String imagePath;
}

/// Kullanıcı alanları düzenleyip "Onayla" butonuna bastı
/// CLAUDE.md Rule 1: Medication YALNIZCA bu event üzerinden oluşturulur.
class OcrResultConfirmed extends OcrEvent {
  OcrResultConfirmed({
    required this.uid,
    required this.resultId,
    required this.editedFields,
  });
  final String uid;
  final String resultId;
  final OcrExtractedFields editedFields;
}

/// Kullanıcı "Reddet" butonuna bastı
class OcrResultRejected extends OcrEvent {
  OcrResultRejected(this.resultId);
  final String resultId;
}
