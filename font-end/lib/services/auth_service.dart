import '../core/network/api_client.dart';
import '../models/login_response_model.dart';
import '../models/user_model.dart';

class AuthService {
  final _dio = ApiClient.instance.dio;

  Future<LoginResponseModel> login(String email, String password) async {
    final response = await _dio.post('/auth/login', data: {'email': email, 'password': password});
    return LoginResponseModel.fromJson(response.data['data']);
  }

  Future<LoginResponseModel> register(String email, String password, String fullName, String role, {String? phone}) async {
    final response = await _dio.post('/auth/register', data: {
      'email': email,
      'password': password,
      'fullName': fullName,
      'phone': phone,
      'role': role,
    });
    return LoginResponseModel.fromJson(response.data['data']);
  }

  Future<UserModel> me() async {
    final response = await _dio.get('/auth/me');
    return UserModel.fromJson(response.data['data']);
  }

  Future<void> logout(String refreshToken) async {
    await _dio.post('/auth/logout', data: {'refreshToken': refreshToken});
  }

  Future<void> forgotPassword(String email, String newPassword) async {
    await _dio.post('/auth/forgot-password', data: {'email': email, 'newPassword': newPassword});
  }
}
