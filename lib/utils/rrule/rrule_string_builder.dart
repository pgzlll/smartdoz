/// Günlük doz saatlerinden RRULE üretir (dakika dahil).
/// Örnek: ["08:30", "13:48"] → FREQ=DAILY;BYTIME=08:30,13:48
String buildDailyRruleFromUsageTimes(List<String> usageTimes) {
  final normalized = usageTimes
      .map((t) => t.trim())
      .where((t) => t.contains(':'))
      .toList();
  if (normalized.isEmpty) return 'FREQ=DAILY;BYTIME=08:00';
  return 'FREQ=DAILY;BYTIME=${normalized.join(',')}';
}
