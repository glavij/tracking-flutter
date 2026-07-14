import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../errors/app_exception.dart';
import '../storage/secure_token_storage.dart';

class ApiClient {
  ApiClient(this._tokenStorage) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        contentType: Headers.jsonContentType,
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await _tokenStorage.deleteToken();
            onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  final SecureTokenStorage _tokenStorage;
  late final Dio dio;
  void Function()? onUnauthorized;

  AppException mapError(Object error) {
    if (error is! DioException) {
      return const AppException('Something went wrong. Please try again.');
    }
    final status = error.response?.statusCode;
    final data = error.response?.data;
    final serverMessage = data is Map ? data['message']?.toString() : null;
    if (serverMessage != null && serverMessage.isNotEmpty) {
      return AppException(serverMessage, statusCode: status);
    }
    return switch (status) {
      400 => const AppException(
        'Please check the entered information.',
        statusCode: 400,
      ),
      401 => const AppException(
        'Username or password is incorrect.',
        statusCode: 401,
      ),
      403 => const AppException(
        'You do not have access to this action.',
        statusCode: 403,
      ),
      404 => const AppException(
        'The requested service was not found.',
        statusCode: 404,
      ),
      int value when value >= 500 => AppException(
        'The server is temporarily unavailable.',
        statusCode: status,
      ),
      _
          when error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.receiveTimeout =>
        const AppException('The server took too long to respond.'),
      _ when error.type == DioExceptionType.connectionError =>
        const AppException('Cannot connect to the server. Check your network.'),
      _ => AppException(error.message ?? 'Network request failed.'),
    };
  }
}
