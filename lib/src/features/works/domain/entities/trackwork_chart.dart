class TrackworkSegment {
  const TrackworkSegment({
    required this.fromM,
    required this.toM,
    required this.qty,
    required this.unit,
    required this.status,
    required this.inspDate,
    required this.rfi,
  });

  final double fromM;
  final double toM;
  final double qty;
  final String unit;
  final String status;
  final String inspDate;
  final String rfi;

  factory TrackworkSegment.fromMap(Map<String, dynamic> map) {
    return TrackworkSegment(
      fromM: _asDouble(map['fromM']),
      toM: _asDouble(map['toM']),
      qty: _asDouble(map['qty']),
      unit: _asText(map['unit']),
      status: _asText(map['status']),
      inspDate: _asText(map['inspDate']),
      rfi: _asText(map['rfi']),
    );
  }
}

class TrackworkChart {
  const TrackworkChart({
    required this.project,
    required this.fromM,
    required this.toM,
    required this.activities,
    required this.segments,
  });

  final String project;
  final double fromM;
  final double toM;
  final List<String> activities;
  final Map<String, List<TrackworkSegment>> segments;

  bool get isEmpty => activities.isEmpty && segments.isEmpty;

  factory TrackworkChart.fromMap(Map<String, dynamic> map) {
    final List<String> activities = <String>[];
    final dynamic rawActivities = map['activities'];
    if (rawActivities is List) {
      for (final dynamic item in rawActivities) {
        final String name = _asText(item);
        if (name.isNotEmpty) {
          activities.add(name);
        }
      }
    }

    final Map<String, List<TrackworkSegment>> segments =
        <String, List<TrackworkSegment>>{};
    final dynamic rawSegments = map['segments'];
    if (rawSegments is Map) {
      rawSegments.forEach((dynamic key, dynamic value) {
        final String activity = _asText(key);
        if (activity.isEmpty || value is! List) {
          return;
        }
        segments[activity] = value
            .whereType<Map>()
            .map(
              (Map item) =>
                  TrackworkSegment.fromMap(Map<String, dynamic>.from(item)),
            )
            .toList(growable: false);
        if (!activities.contains(activity)) {
          activities.add(activity);
        }
      });
    }

    return TrackworkChart(
      project: _asText(map['project']),
      fromM: _asDouble(map['fromM']),
      toM: _asDouble(map['toM']),
      activities: List<String>.unmodifiable(activities),
      segments: Map<String, List<TrackworkSegment>>.unmodifiable(segments),
    );
  }
}

class StationStripChart {
  const StationStripChart({required this.project, required this.stations});

  final String project;
  final List<String> stations;

  factory StationStripChart.fromMap(Map<String, dynamic> map) {
    final List<String> stations = <String>[];
    final dynamic raw = map['stations'];
    if (raw is List) {
      for (final dynamic item in raw) {
        if (item is Map) {
          final Map<String, dynamic> row = Map<String, dynamic>.from(item);
          final String name = _asText(
            row['name'] ?? row['station'] ?? row['stationName'] ?? row['id'],
          );
          if (name.isNotEmpty) {
            stations.add(name);
          }
        } else {
          final String name = _asText(item);
          if (name.isNotEmpty) {
            stations.add(name);
          }
        }
      }
    }
    return StationStripChart(
      project: _asText(map['project']),
      stations: List<String>.unmodifiable(stations),
    );
  }
}

double _asDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

String _asText(dynamic value) => value?.toString().trim() ?? '';
