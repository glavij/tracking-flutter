import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_token_storage.dart';
import 'models/current_user.dart';
import 'models/login_request.dart';
import 'models/login_response.dart';

class AuthRepository {
  const AuthRepository(this._apiClient, this._tokenStorage);

  final ApiClient _apiClient;
  final SecureTokenStorage _tokenStorage;

  Future<LoginResponse> login(LoginRequest request) async {
    try {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/v1/auth/login',
        data: request.toJson(),
      );
      final result = LoginResponse.fromJson(response.data!);
      await _tokenStorage.saveToken(result.accessToken);
      return result;
    } on DioException catch (error) {
      throw _apiClient.mapError(error);
    }
  }

  Future<CurrentUser> getCurrentUser() async {
    try {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/api/v1/auth/me',
      );
      return CurrentUser.fromJson(response.data!);
    } on DioException catch (error) {
      throw _apiClient.mapError(error);
    }
  }

  Future<String?> readToken() => _tokenStorage.readToken();
  Future<void> logout() => _tokenStorage.deleteToken();
}
