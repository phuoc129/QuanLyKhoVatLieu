class AppConfig {
  const AppConfig._();

  // Override with: flutter run --dart-define=API_BASE_URL=http://localhost:8000/api
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api',
  );
}
