/// Environment configuration for dev, staging, and production.
enum AppEnvironment { dev, staging, prod }

/// Environment-based configuration & REST API / WebSocket endpoints.
/// Values can be overridden at build time using `--dart-define`:
/// - `--dart-define=APP_ENV=prod`
/// - `--dart-define=USE_MOCK_BACKEND=false`
/// - `--dart-define=GOOGLE_MAPS_API_KEY=your_key`
abstract final class ApiEndpoints {
  static const String _envName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  static const bool useMockBackend = bool.fromEnvironment(
    'USE_MOCK_BACKEND',
    defaultValue: true,
  );

  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: '',
  );

  static AppEnvironment get environment {
    switch (_envName.toLowerCase()) {
      case 'prod':
      case 'production':
        return AppEnvironment.prod;
      case 'staging':
        return AppEnvironment.staging;
      default:
        return AppEnvironment.dev;
    }
  }

  static String get baseUrl {
    switch (environment) {
      case AppEnvironment.prod:
        return 'https://api.rideflow.example.com';
      case AppEnvironment.staging:
        return 'https://staging-api.rideflow.example.com';
      case AppEnvironment.dev:
        return 'https://dev-api.rideflow.example.com';
    }
  }

  static String get wsUrl {
    switch (environment) {
      case AppEnvironment.prod:
        return 'wss://ws.rideflow.example.com/rides';
      case AppEnvironment.staging:
        return 'wss://staging-ws.rideflow.example.com/rides';
      case AppEnvironment.dev:
        return 'wss://dev-ws.rideflow.example.com/rides';
    }
  }

  // Auth endpoints
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';
  static const String currentUser = '/api/auth/me';

  // Ride-hailing endpoints (Task C)
  static const String estimateFare = '/api/rides/estimate';
  static const String createRide = '/api/rides';
  static String rideDetails(String rideId) => '/api/rides/$rideId';
  static String cancelRide(String rideId) => '/api/rides/$rideId/cancel';
  static const String nearbyDrivers = '/api/drivers/nearby';
}
