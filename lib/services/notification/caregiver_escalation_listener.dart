import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/escalation_event.dart';
import '../../domain/repositories/escalation_repository.dart';
import 'local_notification_service.dart';

/// Bakıcı oturumunda escalationEvents dinleyicisi → yerel bildirim (Rule 7).
class CaregiverEscalationListener {
  CaregiverEscalationListener({
    required EscalationRepository escalationRepository,
    required LocalNotificationService notificationService,
  })  : _escalation = escalationRepository,
        _notifications = notificationService;

  final EscalationRepository _escalation;
  final LocalNotificationService _notifications;

  StreamSubscription<List<EscalationEvent>>? _subscription;
  String? _caregiverUid;
  final Set<String> _seenIds = {};

  static const _prefsKey = 'caregiver_seen_escalation_ids';

  Future<void> start(String caregiverUid) async {
    if (_caregiverUid == caregiverUid && _subscription != null) return;
    await stop();
    _caregiverUid = caregiverUid;
    await _loadSeenIds();

    _subscription = _escalation.watchForCaregiver(caregiverUid).listen(
      _onEvents,
      onError: (_) {},
    );
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    _caregiverUid = null;
  }

  void _onEvents(List<EscalationEvent> events) {
    for (final event in events) {
      if (_seenIds.contains(event.id)) continue;
      if (event.reason != EscalationReason.missedDose) continue;
      _seenIds.add(event.id);
      _persistSeenIds();
      _notifications.showCaregiverEscalation(
        eventId: event.id,
        triggeredAt: event.triggeredAt,
      );
    }
  }

  Future<void> _loadSeenIds() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_prefsKey) ?? [];
    _seenIds
      ..clear()
      ..addAll(stored);
  }

  Future<void> _persistSeenIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _seenIds.toList();
    if (list.length > 200) {
      list.removeRange(0, list.length - 200);
    }
    await prefs.setStringList(_prefsKey, list);
  }
}
