import 'package:shared_preferences/shared_preferences.dart';

abstract interface class AnalyticsFilterStore {
  Future<int?> readSelectedDays();
  Future<void> saveSelectedDays(int days);
}

class SharedPrefsAnalyticsFilterStore implements AnalyticsFilterStore {
  static const String _key = 'analytics_selected_days';

  @override
  Future<int?> readSelectedDays() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_key);
  }

  @override
  Future<void> saveSelectedDays(int days) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, days);
  }
}
