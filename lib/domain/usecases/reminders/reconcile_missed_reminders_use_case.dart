import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../utils/constants/firestore_paths.dart';
import '../../entities/reminder.dart';
import '../../repositories/auth_repository.dart';
import 'mark_missed_use_case.dart';

/// Uygulama ön plana geldiğinde veya iOS'ta arka plan kısıtı olduğunda
/// süresi geçmiş PENDING/NOTIFIED reminder'ları MISSED'e çeker.
class ReconcileMissedRemindersUseCase {
  ReconcileMissedRemindersUseCase({
    required FirebaseFirestore firestore,
    required AuthRepository authRepository,
    required MarkMissedUseCase markMissed,
  })  : _firestore = firestore,
        _auth = authRepository,
        _markMissed = markMissed;

  final FirebaseFirestore _firestore;
  final AuthRepository _auth;
  final MarkMissedUseCase _markMissed;

  Future<int> call() async {
    final user = await _auth.getCurrentUser();
    if (user == null || !user.notificationPrefs.missedCheckEnabled) {
      return 0;
    }

    final graceMinutes = user.notificationPrefs.missedGraceMinutes;
    final cutoff = DateTime.now().subtract(Duration(minutes: graceMinutes));

    final snap = await _firestore
        .collection(FirestorePaths.reminders)
        .where('uid', isEqualTo: user.uid)
        .where('status', whereIn: [
          ReminderStatus.pending.name,
          ReminderStatus.notified.name,
          ReminderStatus.snoozed.name,
        ])
        .where('plannedAt', isLessThan: Timestamp.fromDate(cutoff))
        .limit(50)
        .get();

    var count = 0;
    for (final doc in snap.docs) {
      final applied = await _markMissed(reminderId: doc.id);
      if (applied) count++;
    }
    return count;
  }
}
