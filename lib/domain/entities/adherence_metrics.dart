class AdherenceMetrics {
  const AdherenceMetrics({
    required this.rangeStart,
    required this.rangeEnd,
    required this.plannedCount,
    required this.takenCount,
    required this.skippedCount,
    required this.missedCount,
    required this.snoozedEventCount,
    required this.totalSnoozeActions,
  });

  final DateTime rangeStart;
  final DateTime rangeEnd;
  final int plannedCount;
  final int takenCount;
  final int skippedCount;
  final int missedCount;
  final int snoozedEventCount;
  final int totalSnoozeActions;

  double get adherenceRate =>
      plannedCount == 0 ? 0 : takenCount / plannedCount;

  double get missedRate =>
      plannedCount == 0 ? 0 : missedCount / plannedCount;
}
