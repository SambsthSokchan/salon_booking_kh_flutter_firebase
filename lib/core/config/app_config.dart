/// Application-wide runtime configuration.
/// Pass `--dart-define=USE_MOCK=true` to run against in-memory mock data
/// without live Firebase credentials.
abstract final class AppConfig {
  static const bool useMockData = bool.fromEnvironment(
    'USE_MOCK',
    defaultValue: true,
  );
}
