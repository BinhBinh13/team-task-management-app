class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    // Thêm /api/v1 vào cuối đường dẫn dưới này:
    defaultValue: 'http://localhost:8080/api/v1',
  );
}
