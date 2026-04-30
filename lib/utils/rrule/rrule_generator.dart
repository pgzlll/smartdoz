import '../../domain/entities/reminder.dart';

/// RRULE string'inden rolling-window reminder listesi üretir.
///
/// Şu an basit FREQ=DAILY;BYHOUR=...;BYMINUTE=... formatını destekler.
/// Phase 3'te genişletilecek.
class RruleGenerator {
  /// [rruleString] formatı: "FREQ=DAILY;BYHOUR=8,20;BYMINUTE=0"
  /// [from] — pencere başlangıcı
  /// [to]   — pencere sonu
  static List<DateTime> generateOccurrences({
    required String rruleString,
    required DateTime from,
    required DateTime to,
  }) {
    final params = _parseRrule(rruleString);
    final occurrences = <DateTime>[];

    if (params.containsKey('BYTIME')) {
      final times = params['BYTIME']!.split(',');
      var current = DateTime(from.year, from.month, from.day);
      while (current.isBefore(to)) {
        for (final timeStr in times) {
          final parts = timeStr.split(':');
          if (parts.length == 2) {
            final hour = int.tryParse(parts[0]) ?? 0;
            final minute = int.tryParse(parts[1]) ?? 0;
            final dt = DateTime(current.year, current.month, current.day, hour, minute);
            if (!dt.isBefore(from) && dt.isBefore(to)) {
              occurrences.add(dt);
            }
          }
        }
        current = current.add(const Duration(days: 1));
      }
      occurrences.sort();
      return occurrences;
    }

    final freq = params['FREQ'] ?? 'DAILY';
    final hours = (params['BYHOUR'] ?? '8')
        .split(',')
        .map(int.parse)
        .toList();
    final minute = int.tryParse(params['BYMINUTE'] ?? '0') ?? 0;

    if (freq == 'DAILY') {
      var current = DateTime(from.year, from.month, from.day);
      while (current.isBefore(to)) {
        for (final hour in hours) {
          final dt = DateTime(
              current.year, current.month, current.day, hour, minute);
          if (!dt.isBefore(from) && dt.isBefore(to)) {
            occurrences.add(dt);
          }
        }
        current = current.add(const Duration(days: 1));
      }
    }

    occurrences.sort();
    return occurrences;
  }

  static Map<String, String> _parseRrule(String rruleString) {
    final map = <String, String>{};
    for (final part in rruleString.split(';')) {
      final kv = part.split('=');
      if (kv.length == 2) map[kv[0]] = kv[1];
    }
    return map;
  }
}