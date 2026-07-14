/// Backend base URL, resolved at build time via `--dart-define`.
///
/// `flutter run -d chrome` uses the localhost default; production build:
/// `flutter build web --release --dart-define=API_BASE_URL=https://<backend-host>`.
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );
}
