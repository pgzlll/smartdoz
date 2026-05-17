import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_init;
import 'package:workmanager/workmanager.dart';

import '../../app/di.dart';
import '../../app/firebase_bootstrap.dart';
import '../../domain/entities/escalation_event.dart';
import '../../domain/repositories/escalation_repository.dart';
import '../../domain/usecases/reminders/mark_missed_use_case.dart';
import '../notification/local_notification_service.dart';

const missedCheckTaskName = 'smartdoz_missed_check';
const missedCheckUniquePrefix = 'missed_check_';
const caregiverCheckTaskName = 'smartdoz_caregiver_check';
const caregiverCheckUniqueTask = 'caregiver_check_periodic';

const _seenPrefsKey = 'caregiver_seen_escalation_ids';

/// Tek WorkManager giriş noktası — görev adına göre yönlendirir.
@pragma('vm:entry-point')
void missedReminderCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    await ensureFirebaseInitialized();

    // Firebase Auth oturumunun yüklenmesini bekle (cold start)
    if (FirebaseAuth.instance.currentUser == null) {
      try {
        await FirebaseAuth.instance
            .authStateChanges()
            .firstWhere((u) => u != null)
            .timeout(const Duration(seconds: 5));
      } catch (_) {
        return Future.value(false);
      }
    }

    if (!sl.isRegistered<MarkMissedUseCase>()) {
      await setupDependencies();
      tz_init.initializeTimeZones();
    }

    // ── Görev yönlendirme ────────────────────────────────────────────────────

    if (task == missedCheckTaskName) {
      return _runMissedCheck(inputData);
    }

    if (task == caregiverCheckTaskName) {
      return _runCaregiverCheck();
    }

    return Future.value(true);
  });
}

/// Reminder'ı MISSED olarak işaretler ve hasta cihazında yerel bildirim gösterir.
Future<bool> _runMissedCheck(Map<String, dynamic>? inputData) async {
  final reminderId = inputData?['reminderId'] as String?;
  if (reminderId == null || reminderId.isEmpty) return true;

  try {
    final applied = await sl<MarkMissedUseCase>()(reminderId: reminderId);
    if (applied) {
      await LocalNotificationService.instance.init();
      await LocalNotificationService.instance
          .showPatientMissedDose(reminderId: reminderId);
    }
    return true;
  } catch (_) {
    return false;
  }
}

/// Bakıcı cihazında yeni escalation event kontrolü yapar ve bildirim gösterir.
/// Uygulama kapalı olsa bile çalışır.
Future<bool> _runCaregiverCheck() async {
  try {
    final caregiverUid = FirebaseAuth.instance.currentUser?.uid;
    if (caregiverUid == null) return true;

    final prefs = await SharedPreferences.getInstance();
    final seenIds = (prefs.getStringList(_seenPrefsKey) ?? []).toSet();

    // Firestore'dan stream'in ilk değerini al (tek seferlik sorgu)
    final events = await sl<EscalationRepository>()
        .watchForCaregiver(caregiverUid)
        .first;

    final newIds = <String>[];
    for (final event in events) {
      if (seenIds.contains(event.id)) continue;
      if (event.reason != EscalationReason.missedDose) continue;
      newIds.add(event.id);

      await LocalNotificationService.instance.init();
      await LocalNotificationService.instance.showCaregiverEscalation(
        eventId: event.id,
        triggeredAt: event.triggeredAt,
      );
    }

    if (newIds.isNotEmpty) {
      seenIds.addAll(newIds);
      final list = seenIds.toList();
      if (list.length > 200) list.removeRange(0, list.length - 200);
      await prefs.setStringList(_seenPrefsKey, list);
    }

    return true;
  } catch (_) {
    return false;
  }
}
