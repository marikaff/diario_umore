class Settings {
  final bool darkMode;
  final String? password;
  final bool biometrics;
  final int notifications;

  Settings({
    required this.darkMode,
    required this.password,
    required this.biometrics,
    required this.notifications,
  });

  factory Settings.fromMap(Map<String, dynamic> map) {
    return Settings(
      darkMode: map['darkMode'] == 1,
      password: map['password'],
      biometrics: map['biometrics'] == 1,
      notifications: map['notifications'] ?? 0,
    );
  }
}