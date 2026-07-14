class TrackingPoint {
  const TrackingPoint({
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
    this.accuracy,
  });

  final double latitude;
  final double longitude;
  final double? accuracy;
  final DateTime recordedAt;

  factory TrackingPoint.fromJson(Map<String, dynamic> json) => TrackingPoint(
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    accuracy: (json['accuracy'] as num?)?.toDouble(),
    recordedAt: DateTime.parse(json['recordedAt'] as String),
  );
}

class TrackingSessionInfo {
  const TrackingSessionInfo({
    required this.status,
    this.sessionId,
    this.startedAt,
    this.lastLocation,
  });

  final int? sessionId;
  final String status;
  final DateTime? startedAt;
  final TrackingPoint? lastLocation;

  bool get isTracking => status == 'TRACKING' && sessionId != null;

  factory TrackingSessionInfo.fromJson(Map<String, dynamic> json) =>
      TrackingSessionInfo(
        sessionId: (json['trackingSessionId'] as num?)?.toInt(),
        status: json['status'] as String? ?? 'STOPPED',
        startedAt: DateTime.tryParse(json['startedAt']?.toString() ?? ''),
        lastLocation:
            json['lastLocation'] is Map<String, dynamic>
                ? TrackingPoint.fromJson(
                  json['lastLocation'] as Map<String, dynamic>,
                )
                : null,
      );
}
