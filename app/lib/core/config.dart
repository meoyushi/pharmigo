import 'package:flutter/foundation.dart' show kReleaseMode;

class Config {
  /// Demo mode uses sample data and the fake OTP 123456.
  ///
  /// It is ON by default for debug runs and tests, and OFF by default for
  /// release builds (`flutter build web --release`), so a production deploy
  /// can never fall back to demo login by accident. To ship a public demo on
  /// purpose, pass `--dart-define=DEMO_MODE=true` explicitly.
  static const demoMode = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: !kReleaseMode,
  );
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );
  static const razorpayKeyId = String.fromEnvironment('RAZORPAY_KEY_ID');
  static const googleMapsKey = String.fromEnvironment('GOOGLE_MAPS_KEY');
}
