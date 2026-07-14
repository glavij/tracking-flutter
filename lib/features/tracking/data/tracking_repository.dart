import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/network/api_client.dart';
import 'models/tracking_models.dart';

class TrackingRepository {
  const TrackingRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<TrackingSessionInfo> getStatus() => _request(
    () => _apiClient.dio.get<Map<String, dynamic>>('/api/v1/tracking/status'),
  );

  Future<TrackingSessionInfo> startSession() => _request(
    () => _apiClient.dio.post<Map<String, dynamic>>(
      '/api/v1/tracking/sessions/start',
    ),
  );

  Future<TrackingSessionInfo> stopSession(int sessionId) => _request(
    () => _apiClient.dio.post<Map<String, dynamic>>(
      '/api/v1/tracking/sessions/$sessionId/stop',
    ),
  );

  Future<void> sendLocation(int sessionId, Position position) async {
    try {
      await _apiClient.dio.post<void>(
        '/api/v1/tracking/locations',
        data: {
          'trackingSessionId': sessionId,
          'latitude': position.latitude,
          'longitude': position.longitude,
          'accuracy': position.accuracy,
          'speed': position.speed < 0 ? 0 : position.speed,
          'heading': position.heading < 0 ? 0 : position.heading,
          'altitude': position.altitude,
          'recordedAt': position.timestamp.toUtc().toIso8601String(),
        },
      );
    } on DioException catch (error) {
      throw _apiClient.mapError(error);
    }
  }

  Future<TrackingSessionInfo> _request(
    Future<Response<Map<String, dynamic>>> Function() request,
  ) async {
    try {
      final response = await request();
      return TrackingSessionInfo.fromJson(response.data!);
    } on DioException catch (error) {
      throw _apiClient.mapError(error);
    }
  }
}
