/// Kullanım saatlerini dakika cinsinden kaydırır (HH:mm formatı).
List<String> shiftUsageTimes(List<String> usageTimes, int shiftMinutes) {
  return usageTimes.map((raw) {
    final parts = raw.trim().split(':');
    if (parts.length < 2) return raw;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    var total = h * 60 + m + shiftMinutes;
    if (total < 0) total = 0;
    if (total > 23 * 60 + 59) total = 23 * 60 + 59;
    final nh = total ~/ 60;
    final nm = total % 60;
    return '${nh.toString().padLeft(2, '0')}:${nm.toString().padLeft(2, '0')}';
  }).toList();
}
