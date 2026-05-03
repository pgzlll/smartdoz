import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// CLAUDE.md Rule 10: Stok azaldığında local bildirim gönderir.
/// Stok hiçbir zaman 0'ın altına düşmez.
/// Bildirim yalnızca eşik kırıldığında bir kez ateşlenir (her dozda değil).
/// Firestore güncellemesi DecrementStockUseCase'de yapılır — bu servis yalnızca bildirim gönderir.
class StockNotificationService {
  StockNotificationService({
    required FlutterLocalNotificationsPlugin notifications,
  }) : _notifications = notifications;

  final FlutterLocalNotificationsPlugin _notifications;

  static const _androidDetails = AndroidNotificationDetails(
    'stock_channel',
    'Stok Bildirimleri',
    channelDescription: 'İlaç stoğu azaldığında bildirim gönderir',
    importance: Importance.high,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
  );

  static const _notificationDetails =
      NotificationDetails(android: _androidDetails);

  // ── Eşik Kontrolü + Bildirim ───────────────────────────────────────────────

  /// [medId]: Bildirim ID'si üretmek için
  /// [medName]: Bildirim metninde gösterilecek ilaç adı
  /// [newCurrent]: Doz alındıktan sonraki yeni stok miktarı
  /// [minThreshold]: Firestore'daki minThreshold değeri
  Future<void> checkAndNotify({
    required String medId,
    required String medName,
    required int newCurrent,
    required int minThreshold,
  }) async {
    if (newCurrent == 0) {
      // Stok tamamen bitti — kırmızı uyarı
      await _notifications.show(
        3000 + medId.hashCode.abs() % 1000,
        '❌ $medName — Stok Bitti',
        '$medName stoğunuz tükendi. Lütfen yeni kutu temin edin.',
        _notificationDetails,
      );
    } else if (newCurrent <= minThreshold) {
      // Eşik altına düştü — sarı uyarı
      await _notifications.show(
        2000 + medId.hashCode.abs() % 1000,
        '⚠️ $medName — Stok Azalıyor',
        '$medName için $newCurrent adet kaldı (eşik: $minThreshold). '
            'Stoğunuzu yenilemeyi düşünün.',
        _notificationDetails,
      );
    }
  }
}
