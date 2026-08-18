import 'environment.dart';

class AppConfig {
  final Environment environment;
  final String apiBaseUrl;
  final String appName;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final bool enableMockData;

  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.appName,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 15),
    this.enableMockData = true,
  });

  static AppConfig current = const AppConfig(
    environment: Environment.dev,
    apiBaseUrl: 'https://api-dev.hrmssaas.in/v1',
    appName: 'HRMS SaaS Dev',
    enableMockData: true,
  );

  static void initialize(Environment env) {
    switch (env) {
      case Environment.dev:
        current = const AppConfig(
          environment: Environment.dev,
          apiBaseUrl: 'https://api-dev.hrmssaas.in/v1',
          appName: 'HRMS Dev',
          enableMockData: true,
        );
        break;
      case Environment.staging:
        current = const AppConfig(
          environment: Environment.staging,
          apiBaseUrl: 'https://api-staging.hrmssaas.in/v1',
          appName: 'HRMS Staging',
          enableMockData: true,
        );
        break;
      case Environment.prod:
        current = const AppConfig(
          environment: Environment.prod,
          apiBaseUrl: 'https://api.hrmssaas.in/v1',
          appName: 'HRMS SaaS',
          enableMockData: false,
        );
        break;
    }
  }
}
