import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../../tracking/presentation/tracking_controller.dart';
import '../../tracking/presentation/tracking_state.dart';
import '../../../core/localization/app_strings.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user!;
    final tracking = ref.watch(trackingControllerProvider);
    final strings = AppStrings.of(context);
    final active =
        tracking.status == TrackingStatus.tracking ||
        tracking.status == TrackingStatus.stopping;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        title: const Text(
          'trackwise',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF17233C),
          ),
        ),
        actions: [
          IconButton(
            tooltip: strings.signOut,
            onPressed:
                active
                    ? null
                    : () => ref.read(authControllerProvider.notifier).logout(),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh:
              () => ref.read(trackingControllerProvider.notifier).loadStatus(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Text(
                strings.hello(user.username),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF17233C),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                user.displayRole,
                style: const TextStyle(color: Color(0xFF778094)),
              ),
              const SizedBox(height: 24),
              _ShiftCard(
                active: active,
                status: tracking.status,
                strings: strings,
              ),
              if (tracking.message != null) ...[
                const SizedBox(height: 14),
                _ErrorMessage(message: tracking.message!),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _InfoCard(
                      icon:
                          active
                              ? Icons.gps_fixed_rounded
                              : Icons.gps_off_rounded,
                      title: strings.gpsStatus,
                      value: tracking.gpsStatus,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _InfoCard(
                      icon: Icons.location_on_outlined,
                      title: strings.lastLocation,
                      value:
                          tracking.lastLocation == null
                              ? '—'
                              : '${tracking.lastLocation!.latitude.toStringAsFixed(5)}, '
                                  '${tracking.lastLocation!.longitude.toStringAsFixed(5)}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed:
                    tracking.status == TrackingStatus.offline ||
                            tracking.status == TrackingStatus.error &&
                                tracking.sessionId == null
                        ? () =>
                            ref
                                .read(trackingControllerProvider.notifier)
                                .startShift()
                        : null,
                icon:
                    tracking.status == TrackingStatus.starting
                        ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                        : const Icon(Icons.play_arrow_rounded),
                label: Text(strings.startShift),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B4A),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed:
                    tracking.sessionId != null && !tracking.isBusy
                        ? () =>
                            ref
                                .read(trackingControllerProvider.notifier)
                                .stopShift()
                        : null,
                icon:
                    tracking.status == TrackingStatus.stopping
                        ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Icon(Icons.stop_rounded),
                label: Text(strings.stopShift),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShiftCard extends StatelessWidget {
  const _ShiftCard({
    required this.active,
    required this.status,
    required this.strings,
  });
  final bool active;
  final TrackingStatus status;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF17233C), Color(0xFF283B61)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color:
                    active ? const Color(0xFF60D89E) : const Color(0xFFB8C0D2),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              active ? strings.tracking : strings.offline,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          active ? strings.activeShift : strings.ready,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          active ? strings.activeHint : strings.readyHint,
          style: const TextStyle(color: Color(0xFFC7CDDA), height: 1.4),
        ),
      ],
    ),
  );
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFFFE9E4),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(message, style: const TextStyle(color: Color(0xFF8D2A19))),
  );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });
  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE6E9F0)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFFFF6B4A)),
        const SizedBox(height: 18),
        Text(
          title,
          style: const TextStyle(color: Color(0xFF7D8596), fontSize: 12),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF17233C),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
