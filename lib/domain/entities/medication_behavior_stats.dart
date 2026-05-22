/// İlaç bazlı davranış istatistikleri — kişiselleştirme motoru girdisi.
class MedicationBehaviorStats {
  const MedicationBehaviorStats({
    required this.medId,
    required this.plannedCount,
    required this.missedCount,
    required this.takenCount,
    required this.totalSnoozeActions,
    required this.lateAckCount,
  });

  final String medId;
  final int plannedCount;
  final int missedCount;
  final int takenCount;
  final int totalSnoozeActions;
  final int lateAckCount;

  double get missRate => plannedCount == 0 ? 0 : missedCount / plannedCount;

  double get avgSnoozePerReminder =>
      plannedCount == 0 ? 0 : totalSnoozeActions / plannedCount;

  double get lateAckRate => plannedCount == 0 ? 0 : lateAckCount / plannedCount;
}
