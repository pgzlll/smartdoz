import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../services/stock/stock_notification_service.dart';
import '../../../utils/constants/firestore_paths.dart';

/// Doz alındığında stok düşürür ve eşik bildirimi kontrol eder.
/// CLAUDE.md Rule 10: Stok dekremanı FSM durumunu etkilemez.
/// Medication.fromJson kullanılmaz — Firestore map'i doğrudan okunur.
class DecrementStockUseCase {
  DecrementStockUseCase({
    required StockNotificationService stockService,
    required FirebaseFirestore firestore,
  })  : _stockService = stockService,
        _firestore = firestore;

  final StockNotificationService _stockService;
  final FirebaseFirestore _firestore;

  /// [medId]: İlgili ilaç belge ID'si
  /// Firestore'dan stok alanlarını okur, günceller ve bildirim kontrolü yapar.
  Future<void> call(String medId) async {
    final doc = await _firestore
        .collection(FirestorePaths.medications)
        .doc(medId)
        .get();

    if (!doc.exists || doc.data() == null) return;

    final data = doc.data()!;
    final stockMap = data['stock'] as Map<String, dynamic>?;
    if (stockMap == null) return;

    final current = (stockMap['current'] as num?)?.toInt() ?? 0;
    final perDose = (stockMap['perDose'] as num?)?.toInt() ?? 1;
    final minThreshold = (stockMap['minThreshold'] as num?)?.toInt() ?? 5;
    final medName = (data['name'] as String?) ?? 'İlaç';

    // Stok floor = 0, kesin int tipinde yaz
    final newCurrent = (current - perDose).clamp(0, current).toInt();

    // Firestore güncelle
    await _firestore
        .collection(FirestorePaths.medications)
        .doc(medId)
        .update({
      'stock.current': newCurrent,
      'stock.lastUpdated': FieldValue.serverTimestamp(),
    });

    // Eşik bildirimi kontrolü
    await _stockService.checkAndNotify(
      medId: medId,
      medName: medName,
      newCurrent: newCurrent,
      minThreshold: minThreshold,
    );
  }
}
