class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'https://api.truenikaah.com',
  );
}
