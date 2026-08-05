import '../database/database_helper.dart';
import '../models/settings.dart';

class SettingsService {
  Future<Settings> load() async {
    final map = await DatabaseHelper.instance.getSettings();
    return Settings.fromMap(map);
  }

  Future<void> setDarkMode(bool value) async {
    await DatabaseHelper.instance.updateSetting("darkMode", value ? 1 : 0);
  }

  Future<void> setPassword(String? value) async {
    await DatabaseHelper.instance.updateSetting("password", value);
  }

  Future<void> setBiometrics(bool value) async {
    await DatabaseHelper.instance.updateSetting("biometrics", value ? 1 : 0);
  }

  Future<void> setNotifications(int value) async {
    await DatabaseHelper.instance.updateSetting("notifications", value);
  }

  Future<void> resetData() async {
    await DatabaseHelper.instance.clearAllData();
  }
}