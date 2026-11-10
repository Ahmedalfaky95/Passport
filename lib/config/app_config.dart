/// Central configuration for the app.
///
/// The original 2022 backend (PHP scripts on a shared host) is no longer
/// online, so the app runs in **demo mode** by default: every API call is
/// answered locally (data is kept on the device with SharedPreferences).
///
/// To use a real server, run with:
///   flutter run --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=https://your-server.com/passport
class AppConfig {
  AppConfig._();

  /// When true, no network requests are made; a local fake backend is used.
  static const bool useMockApi =
      bool.fromEnvironment('USE_MOCK_API', defaultValue: true);

  /// Base URL of the PHP backend (registration.php, login.php, ...).
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://example.com/passport',
  );

  /// Optional SMS gateway used to send OTP codes. Never commit a real key:
  /// pass it at build time with --dart-define=SMS_API_KEY=...
  static const String smsApiUrl = String.fromEnvironment('SMS_API_URL');
  static const String smsApiKey = String.fromEnvironment('SMS_API_KEY');
  static const String smsSender =
      String.fromEnvironment('SMS_SENDER', defaultValue: 'Passport');

  static bool get smsConfigured => smsApiUrl.isNotEmpty && smsApiKey.isNotEmpty;

  static const List<String> centers = ['Khartoum', 'Bahri', 'Omdurman'];
  static const List<String> passportTypes = ['Normal', 'Child'];
}
