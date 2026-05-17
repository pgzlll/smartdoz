import '../../domain/entities/user.dart';
import '../../domain/usecases/reminders/reconcile_missed_reminders_use_case.dart';
import '../../domain/ports/missed_check_port.dart';
import '../notification/caregiver_escalation_listener.dart';

/// Oturum açıldığında Phase 6 bileşenlerini başlatır; çıkışta durdurur.
class Phase6Coordinator {
  Phase6Coordinator({
    required MissedCheckPort missedCheckScheduler,
    required CaregiverEscalationListener caregiverListener,
    required ReconcileMissedRemindersUseCase reconcileMissed,
  })  : _missedScheduler = missedCheckScheduler,
        _caregiverListener = caregiverListener,
        _reconcileMissed = reconcileMissed;

  final MissedCheckPort _missedScheduler;
  final CaregiverEscalationListener _caregiverListener;
  final ReconcileMissedRemindersUseCase _reconcileMissed;

  Future<void> onUserAuthenticated(AppUser user) async {
    await _missedScheduler.ensureInitialized();
    await _caregiverListener.start(user.uid);
    await _reconcileMissed();
  }

  Future<void> onUserSignedOut() async {
    await _caregiverListener.stop();
  }
}
