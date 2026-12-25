import 'package:er_pmis_mobile/src/core/constants/api_constants.dart';

class ProgressTableRow {
  const ProgressTableRow({
    required this.id,
    required this.name,
    required this.unit,
    required this.scope,
    required this.done,
    required this.tdc,
  });

  final String id;
  final String name;
  final String unit;
  final double scope;
  final double done;
  final String tdc;

  String get drillId => id.isNotEmpty ? id : name;

  factory ProgressTableRow.fromMap(Map<String, dynamic> map) {
    return ProgressTableRow(
      id: _asText(map['id']),
      name: _asText(map['name']),
      unit: _asText(map['unit']),
      scope: _asDouble(map['scope']),
      done: _asDouble(map['done']),
      tdc: _asText(map['tdc']),
    );
  }
}

/// Query key for [progressTableProvider].
class ProgressTableQuery {
  const ProgressTableQuery({
    required this.projectId,
    this.ancestors = const <String>[],
  });

  final String projectId;
  final List<String> ancestors;

  bool get canDrill =>
      ancestors.length < ApiConstants.progressTableDrillKeys.length;

  Map<String, String> toQueryParameters() {
    final Map<String, String> params = <String, String>{'projectId': projectId};
    final List<String> keys = ApiConstants.progressTableDrillKeys;
    for (int i = 0; i < ancestors.length && i < keys.length; i++) {
      params[keys[i]] = ancestors[i];
    }
    return params;
  }

  ProgressTableQuery drill(String id) {
    return ProgressTableQuery(
      projectId: projectId,
      ancestors: <String>[...ancestors, id],
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ProgressTableQuery &&
        other.projectId == projectId &&
        _sameAncestors(other.ancestors, ancestors);
  }

  @override
  int get hashCode => Object.hash(projectId, Object.hashAll(ancestors));
}

bool _sameAncestors(List<String> a, List<String> b) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

double _asDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

String _asText(dynamic value) => value?.toString().trim() ?? '';
