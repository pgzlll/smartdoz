part of 'ocr_bloc.dart';

abstract class OcrState {}

class OcrInitial extends OcrState {}

/// Resim yükleniyor / Cloud Function bekleniyor
class OcrLoading extends OcrState {
  OcrLoading({this.message = 'İşleniyor...'});
  final String message;
}

/// Cloud Function sonucu geldi — kullanıcı inceleyecek
class OcrResultReady extends OcrState {
  OcrResultReady(this.result, {this.rawText});
  final OcrResult result;
  final String? rawText; // ML Kit'in ham çıktısı — debug için
}

/// Kullanıcı onayladı — medication oluşturulacak
class OcrConfirmSuccess extends OcrState {}

/// Kullanıcı reddetti
class OcrRejected extends OcrState {}

/// Hata
class OcrError extends OcrState {
  OcrError(this.message);
  final String message;
}
