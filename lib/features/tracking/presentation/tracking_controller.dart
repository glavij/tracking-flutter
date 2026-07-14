import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/constants/tracking_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_strings.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/models/tracking_models.dart';
import '../data/tracking_repository.dart';
import 'tracking_state.dart';

final trackingRepositoryProvider = Provider<TrackingRepository>(
  (ref) => TrackingRepository(ref.read(apiClientProvider)),
);

final trackingControllerProvider =
    NotifierProvider.autoDispose<TrackingController, TrackingState>(
      TrackingController.new,
    );

class TrackingController extends Notifier<TrackingState> {
  late final TrackingRepository _repository;
  StreamSubscription<Position>? _positionSubscription;
  DateTime? _lastSentAt;
  bool _sending = false;
  AppStrings get _strings => AppStrings.device;

  @override
  TrackingState build() {
    _repository = ref.read(trackingRepositoryProvider);
    ref.onDispose(() => _positionSubscription?.cancel());
    unawaited(loadStatus());
    return const TrackingState();
  }

  Future<void> loadStatus() async {
    try {
      final session = await _repository.getStatus();
      if (session.isTracking) {
        state = TrackingState(
          status: TrackingStatus.tracking,
          sessionId: session.sessionId,
          lastLocation: session.lastLocation,
          gpsStatus: _strings.sessionActive,
        );
        await _startLocationStream(session.sessionId!);
      } else {
        state = TrackingState(
          status: TrackingStatus.offline,
          lastLocation: session.lastLocation,
          gpsStatus: _strings.notStarted,
        );
      }
    } on AppException catch (error) {
      state = TrackingState(
        status: TrackingStatus.error,
        message: error.message,
        gpsStatus: _strings.unavailable,
      );
    }
  }

  Future<void> startShift() async {
    state = TrackingState(
      status: TrackingStatus.starting,
      lastLocation: state.lastLocation,
      gpsStatus: _strings.requestingPermission,
    );
    int? sessionId;
    try {
      final session = await _repository.startSession();
      sessionId = session.sessionId!;
      await _ensureLocationReady();
      state = TrackingState(
        status: TrackingStatus.tracking,
        sessionId: sessionId,
        lastLocation: state.lastLocation,
        gpsStatus: _strings.waitingGps,
      );
      await _startLocationStream(sessionId);
    } on AppException catch (error) {
      if (sessionId != null) {
        try {
          await _repository.stopSession(sessionId);
        } catch (_) {}
      }
      state = TrackingState(
        status: TrackingStatus.error,
        lastLocation: state.lastLocation,
        message: error.message,
        gpsStatus: _strings.unavailable,
      );
    }
  }

  Future<void> stopShift() async {
    final sessionId = state.sessionId;
    if (sessionId == null) return;
    state = TrackingState(
      status: TrackingStatus.stopping,
      sessionId: sessionId,
      lastLocation: state.lastLocation,
      gpsStatus: _strings.stopping,
    );
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    try {
      await _repository.stopSession(sessionId);
      state = TrackingState(
        status: TrackingStatus.offline,
        lastLocation: state.lastLocation,
        gpsStatus: _strings.stopped,
      );
    } on AppException catch (error) {
      state = TrackingState(
        status: TrackingStatus.error,
        sessionId: sessionId,
        lastLocation: state.lastLocation,
        message: error.message,
        gpsStatus: _strings.stopFailed,
      );
    }
  }

  Future<void> _ensureLocationReady() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw AppException(_strings.locationDisabled);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw AppException(_strings.permissionDenied);
    }
    if (permission == LocationPermission.deniedForever) {
      throw AppException(_strings.permissionForever);
    }
  }

  Future<void> _startLocationStream(int sessionId) async {
    await _ensureLocationReady();
    await _positionSubscription?.cancel();
    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: TrackingConstants.minimumDistanceMeters,
    );
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: settings,
    ).listen(
      (position) => _handlePosition(sessionId, position),
      onError: (Object error) {
        state = TrackingState(
          status: TrackingStatus.error,
          sessionId: sessionId,
          lastLocation: state.lastLocation,
          message: 'GPS update failed: $error',
          gpsStatus: 'GPS error',
        );
      },
    );
  }

  Future<void> _handlePosition(int sessionId, Position position) async {
    if (position.accuracy > 100 || _sending) return;
    final now = DateTime.now();
    if (_lastSentAt != null &&
        now.difference(_lastSentAt!) < TrackingConstants.locationInterval) {
      return;
    }
    _sending = true;
    try {
      await _repository.sendLocation(sessionId, position);
      _lastSentAt = now;
      state = TrackingState(
        status: TrackingStatus.tracking,
        sessionId: sessionId,
        gpsStatus: _strings.gpsActive,
        lastLocation: TrackingPoint(
          latitude: position.latitude,
          longitude: position.longitude,
          accuracy: position.accuracy,
          recordedAt: position.timestamp,
        ),
      );
    } on AppException catch (error) {
      state = TrackingState(
        status: TrackingStatus.tracking,
        sessionId: sessionId,
        lastLocation: state.lastLocation,
        message: error.message,
        gpsStatus: _strings.sendFailed,
      );
    } finally {
      _sending = false;
    }
  }
}
