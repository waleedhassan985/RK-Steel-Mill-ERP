class AppEnvironment {
  const AppEnvironment({
    required this.appName,
    required this.apiBaseUrl,
  });

  factory AppEnvironment.fromEnvironment() {
    return const AppEnvironment(
      appName: String.fromEnvironment(
        'APP_NAME',
        defaultValue: 'RK Steel Mill ERP',
      ),
      apiBaseUrl: String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://localhost:8000/api/v1',
      ),
    );
  }

  final String appName;
  final String apiBaseUrl;

  Uri get apiUri => Uri.parse(apiBaseUrl);
}