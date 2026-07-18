class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    // Thêm /api/v1 vào cuối đường dẫn dưới này:
    defaultValue: 'https://shiny-space-winner-qwx7j544q7r24rr9-8080.app.github.dev/api/v1',
  );
}
