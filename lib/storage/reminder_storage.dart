import 'package:shared_preferences/shared_preferences.dart';

class ReminderStorage {
  static const _expireDateKey = 'expireDate';
  static const _creditDateKey = 'creditDate';

  Future<void> saveExpireDate(String date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_expireDateKey, date);
  }

  Future<String?> getExpireDate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_expireDateKey);
  }

  Future<void> saveCreditDate(String date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_creditDateKey, date);
  }

  Future<String?> getCreditDate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_creditDateKey);
  }
}
