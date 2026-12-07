/// Application-wide constants: storage keys, timeouts, retry policies, and thresholds.
abstract final class AppConstants {
  static const String appName = 'RideFlow';
  static const String appTagline = 'Move smarter, arrive faster';

  // Networking & Retry
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 10);
  static const int maxRetryAttempts = 3;
  static const Duration initialRetryDelay = Duration(milliseconds: 500);

  // Real-time & Reliability
  static const Duration wsReconnectBaseDelay = Duration(seconds: 2);
  static const Duration wsMaxReconnectDelay = Duration(seconds: 16);
  static const Duration driverLocationStaleThreshold = Duration(seconds: 8);
  static const Duration splashDelay = Duration(seconds: 3);
  static const Duration bookingDebounce = Duration(milliseconds: 800);

  // Secure Storage & SharedPreferences Keys
  static const String authTokenKey = 'rf_auth_token';
  static const String refreshTokenKey = 'rf_refresh_token';
  static const String userSessionKey = 'rf_user_session';
  static const String activeRideKey = 'rf_active_ride_snapshot';
  static const String themeModeKey = 'rf_theme_mode';
  static const String recentPlacesKey = 'rf_recent_places';

  // Pricing Defaults
  static const String currencySymbol = '\$';
  static const double baseSurgeMultiplier = 1.0;
}
