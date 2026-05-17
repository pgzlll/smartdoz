import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:timezone/data/latest_all.dart' as tz_init;
import 'package:workmanager/workmanager.dart';

import '../../app/di.dart';
import '../../app/firebase_bootstrap.dart';
import '../../domain/usecases/reminders/mark_missed_use_case.dart';
import '../notification/local_notification_service.dart';

const missedCheckTaskName = 'smartdoz_missed_check';
const missedCheckUniquePrefix = 'missed_check_';

/// WorkManager giriş noktası — iş mantığı [MarkMissedUseCase] içinde.
@pragma('vm:entry-point')
void missedReminderCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != missedCheckTaskName) return Future.value(true);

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
        // Auth yüklenemedi — görev sonraki çalışmada tekrar denenir
        return Future.value(false);
      }
    }

    if (!sl.isRegistered<MarkMissedUseCase>()) {
      await setupDependencies();
      tz_init.initializeTimeZones();
    }

    final reminderId = inputData?['reminderId'] as String?;
    if (reminderId == null || reminderId.isEmpty) return Future.value(true);

    try {
      final applied =
          await sl<MarkMissedUseCase>()(reminderId: reminderId);
      if (applied) {
        // Bildirim kanalını arka planda da başlat
        await LocalNotificationService.instance.init();
        await LocalNotificationService.instance
            .showPatientMissedDose(reminderId: reminderId);
      }
      return Future.value(true);
    } catch (_) {
      return Future.value(false);
    }
  });
}
