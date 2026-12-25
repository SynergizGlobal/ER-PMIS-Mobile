import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:er_pmis_mobile/src/core/network/user_friendly_error_message.dart';
import 'package:er_pmis_mobile/src/core/widgets/app_fullscreen_loader.dart';
import 'package:er_pmis_mobile/src/features/works/domain/entities/trackwork_chart.dart';
import 'package:er_pmis_mobile/src/features/works/presentation/providers/works_providers.dart';

/// Track Strip Chart body: `GET /api/trackwork?project=`.
class TrackStripChartPanel extends ConsumerWidget {
  const TrackStripChartPanel({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<TrackworkChart> chart = ref.watch(
      trackworkProvider(projectId),
    );
    return chart.when(
      loading: () => const SizedBox(height: 220, child: AppFullscreenLoader()),
      error: (Object error, StackTrace _) => _RetryMessage(
        message: error is DioException
            ? userFriendlyErrorMessage(error)
            : error.toString(),
        onRetry: () => ref.invalidate(trackworkProvider(projectId)),
      ),
      data: (TrackworkChart data) {
        if (data.isEmpty) {
          return _RetryMessage(
            message: 'No track work data for this project.',
            onRetry: () => ref.invalidate(trackworkProvider(projectId)),
          );
        }
        return _TrackworkBody(data: data);
      },
    );
  }
}

/// Station Strip Chart body: `GET /api/station-detail?project=`.
class StationStripChartPanel extends ConsumerWidget {
  const StationStripChartPanel({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<StationStripChart> chart = ref.watch(
      stationDetailProvider(projectId),
    );
    return chart.when(
      loading: () => const SizedBox(height: 220, child: AppFullscreenLoader()),
      error: (Object error, StackTrace _) => _RetryMessage(
        message: error is DioException
            ? userFriendlyErrorMessage(error)
            : error.toString(),
        onRetry: () => ref.invalidate(stationDetailProvider(projectId)),
      ),
      data: (StationStripChart data) {
        if (data.stations.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('No stations for this project.'),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final String name in data.stations)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(name),
              ),
          ],
        );
      },
    );
  }
}

class _TrackworkBody extends StatelessWidget {
  const _TrackworkBody({required this.data});

  final TrackworkChart data;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'KM ${_km(data.fromM)} – ${_km(data.toM)}',
          style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        for (final String activity in data.activities) ...<Widget>[
          Text(
            activity,
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          ..._segmentsFor(activity).map(_SegmentTile.new),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  List<TrackworkSegment> _segmentsFor(String activity) =>
      data.segments[activity] ?? const <TrackworkSegment>[];
}

class _SegmentTile extends StatelessWidget {
  const _SegmentTile(this.segment);

  final TrackworkSegment segment;

  @override
  Widget build(BuildContext context) {
    final String qty = segment.qty == segment.qty.roundToDouble()
        ? segment.qty.toStringAsFixed(0)
        : segment.qty.toStringAsFixed(2);
    final String unit = segment.unit.isEmpty ? '' : ' ${segment.unit}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        'KM ${_km(segment.fromM)} – ${_km(segment.toM)}  ·  '
        '$qty$unit  ·  ${_statusLabel(segment.status)}',
      ),
    );
  }
}

class _RetryMessage extends StatelessWidget {
  const _RetryMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

String _km(double meters) => (meters / 1000).toStringAsFixed(3);

String _statusLabel(String status) {
  switch (status) {
    case 'completed':
      return 'Completed';
    case 'in_progress':
      return 'In progress';
    case 'not_started':
      return 'Not started';
    default:
      return status.isEmpty ? 'Unknown' : status;
  }
}
