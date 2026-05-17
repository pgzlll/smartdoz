import '../../domain/entities/adherence_metrics.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../datasources/remote/firestore_analytics_datasource.dart';
import 'dart:async';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  AnalyticsRepositoryImpl({required FirestoreAnalyticsDatasource datasource})
      : _datasource = datasource;

  final FirestoreAnalyticsDatasource _datasource;

  AdherenceMetrics _buildMetrics({
    required DateTime from,
    required DateTime to,
    required List<AnalyticsReminderRow> reminderRows,
    required List<AnalyticsDoseEventRow> doseEventRows,
  }) {
    var missed = 0;
    var totalSnoozeActions = 0;

    for (final row in reminderRows) {
      totalSnoozeActions += row.snoozeCount;
      if (row.status == 'missed') missed++;
    }

    var taken = 0;
    var skipped = 0;
    var snoozedEvents = 0;
    for (final event in doseEventRows) {
      switch (event.action) {
        case 'taken':
          taken++;
          break;
        case 'skipped':
          skipped++;
          break;
        case 'snoozed':
          snoozedEvents++;
          break;
        default:
          break;
      }
    }

    return AdherenceMetrics(
      rangeStart: from,
      rangeEnd: to,
      plannedCount: reminderRows.length,
      takenCount: taken,
      skippedCount: skipped,
      missedCount: missed,
      snoozedEventCount: snoozedEvents,
      totalSnoozeActions: totalSnoozeActions,
    );
  }

  @override
  Stream<AdherenceMetrics> watchAdherenceMetrics({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) {
    final controller = StreamController<AdherenceMetrics>();

    List<AnalyticsReminderRow> latestReminders = const [];
    List<AnalyticsDoseEventRow> latestDoseEvents = const [];

    void emitCombined() {
      controller.add(
        _buildMetrics(
          from: from,
          to: to,
          reminderRows: latestReminders,
          doseEventRows: latestDoseEvents,
        ),
      );
    }

    final reminderSub = _datasource
        .watchReminderRows(uid: uid, from: from, to: to)
        .listen((rows) {
      latestReminders = rows;
      emitCombined();
    }, onError: controller.addError);

    final eventSub = _datasource
        .watchDoseEventRows(uid: uid, from: from, to: to)
        .listen((rows) {
      latestDoseEvents = rows;
      emitCombined();
    }, onError: controller.addError);

    controller.onCancel = () async {
      await reminderSub.cancel();
      await eventSub.cancel();
    };

    return controller.stream;
  }

  @override
  Future<AdherenceMetrics> getAdherenceMetrics({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) async {
    final reminders =
        await _datasource.getReminderRows(uid: uid, from: from, to: to);
    final events =
        await _datasource.getDoseEventRows(uid: uid, from: from, to: to);
    return _buildMetrics(
      from: from,
      to: to,
      reminderRows: reminders,
      doseEventRows: events,
    );
  }

  @override
  Future<void> mirrorDailyRollups({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) async {
    DateTime cursor = DateTime(from.year, from.month, from.day);
    final endDay = DateTime(to.year, to.month, to.day);

    while (!cursor.isAfter(endDay)) {
      final dayStart = cursor;
      final dayEnd = dayStart.add(const Duration(days: 1));

      final reminders = await _datasource.getReminderRows(
        uid: uid,
        from: dayStart,
        to: dayEnd,
      );
      final events = await _datasource.getDoseEventRows(
        uid: uid,
        from: dayStart,
        to: dayEnd,
      );

      var taken = 0;
      var skipped = 0;
      var snoozed = 0;
      for (final event in events) {
        switch (event.action) {
          case 'taken':
            taken++;
            break;
          case 'skipped':
            skipped++;
            break;
          case 'snoozed':
            snoozed++;
            break;
          default:
            break;
        }
      }

      var missed = 0;
      for (final row in reminders) {
        if (row.status == 'missed') missed++;
      }

      await _datasource.upsertAnalyticsDaily(
        uid: uid,
        date: dayStart,
        plannedCount: reminders.length,
        takenCount: taken,
        missedCount: missed,
        skippedCount: skipped,
        snoozeCount: snoozed,
      );

      cursor = dayEnd;
    }
  }
}
