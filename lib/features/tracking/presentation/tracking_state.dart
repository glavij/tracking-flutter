import '../data/models/tracking_models.dart';

enum TrackingStatus { loading, offline, starting, tracking, stopping, error }

class TrackingState {
  const TrackingState({
    this.status = TrackingStatus.loading,
    this.sessionId,
    this.lastLocation,
    this.message,
    this.gpsStatus = 'Checking…',
  });

  final TrackingStatus status;
  final int? sessionId;
  final TrackingPoint? lastLocation;
  final String? message;
  final String gpsStatus;

  bool get isBusy =>
      status == TrackingStatus.starting || status == TrackingStatus.stopping;
}
