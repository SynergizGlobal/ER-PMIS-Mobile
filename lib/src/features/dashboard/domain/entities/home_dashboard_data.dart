/// Live web Home (`Efe`) hardcodes this length for TOTAL LENGTH, export
/// Length (km), and IN PROGRESS = max(27.561 − commissioned, 0).
const double dashboardHardcodedLengthKm = 27.561;

class HomeDashboardData {
  const HomeDashboardData({
    required this.totalProjects,
    required this.totalLengthKm,
    required this.commissionedKm,
    required this.inProgressKm,
    required this.orgUsers,
    required this.projects,
    required this.projectTypes,
    required this.projectsByType,
    required this.majorItemRows,
  });

  final int totalProjects;
  final double totalLengthKm;
  final double commissionedKm;
  final double inProgressKm;

  final List<DashboardOrgUser> orgUsers;
  final List<DashboardProject> projects;
  final List<DashboardProjectType> projectTypes;
  final List<DashboardProject> projectsByType;
  final List<Map<String, dynamic>> majorItemRows;

  /// Cards for [projectId], or every project when [projectId] is empty.
  DashboardKpis kpisFor({String projectId = ''}) {
    final List<DashboardProject> visible = visibleProjects(projectId);
    final double commissioned = visible.fold<double>(
      0,
      (double sum, DashboardProject item) => sum + item.commissionedLengthKm,
    );
    return DashboardKpis(
      totalProjects: visible.length,
      totalLengthKm: dashboardHardcodedLengthKm,
      commissionedKm: commissioned,
      inProgressKm: (dashboardHardcodedLengthKm - commissioned)
          .clamp(0, dashboardHardcodedLengthKm)
          .toDouble(),
    );
  }

  List<DashboardProject> visibleProjects(String projectId) {
    final String id = projectId.trim();
    if (id.isEmpty) {
      return projects;
    }
    return projects
        .where((DashboardProject project) => project.projectId == id)
        .toList(growable: false);
  }

  List<DashboardExportProject> exportProjects({String projectId = ''}) {
    return visibleProjects(projectId)
        .map((DashboardProject project) {
          final List<Map<String, dynamic>> rows = majorItemRows
              .where((Map<String, dynamic> row) {
                final String rowId = _read(row, const <String>[
                  'project_id',
                  'projectId',
                ]);
                final String rowName = _read(row, const <String>[
                  'project_name',
                  'projectName',
                ]);
                return rowId == project.projectId ||
                    (rowName.isNotEmpty && rowName == project.projectName);
              })
              .toList(growable: false);
          return DashboardExportProject(
            id: project.projectId,
            name: project.projectName,
            type: project.projectTypeName,
            length: dashboardHardcodedLengthKm.toStringAsFixed(3),
            commissioned: project.commissionedLengthKm.toStringAsFixed(2),
            items: groupMajorItems(rows),
          );
        })
        .toList(growable: false);
  }

  List<DashboardOrgUser> get caoUsers => _byType('CAO');

  List<DashboardOrgUser> get hodUsers => _byType('HOD');

  List<DashboardOrgUser> get dyhodUsers => _byType('DYHOD');

  List<DashboardOrgUser> get otherUsers {
    return orgUsers
        .where(
          (DashboardOrgUser user) =>
              user.userTypeFk != 'CAO' &&
              user.userTypeFk != 'HOD' &&
              user.userTypeFk != 'DYHOD',
        )
        .toList(growable: false);
  }

  List<DashboardOrgUser> dyhodsReportingTo(String userId) {
    return dyhodUsers
        .where((DashboardOrgUser user) => user.reportingToId == userId)
        .toList(growable: false);
  }

  List<OrgChartNode> get orgForest => buildOrgForest(orgUsers);

  /// Self plus users whose [DashboardOrgUser.reportingToId] is the viewer.
  Set<String> orgHighlightIds(String viewerUserId) {
    final String viewer = viewerUserId.trim();
    if (viewer.isEmpty) {
      return const <String>{};
    }
    return <String>{
      viewer,
      for (final DashboardOrgUser user in orgUsers)
        if (user.reportingToId == viewer) user.userId,
    };
  }

  List<DashboardOrgUser> _byType(String type) {
    return orgUsers
        .where((DashboardOrgUser user) => user.userTypeFk == type)
        .toList(growable: false);
  }

  factory HomeDashboardData.fromApiLists({
    required List<Map<String, dynamic>> projectList,
    required List<Map<String, dynamic>> usersByType,
    required List<Map<String, dynamic>> projectTypes,
    required List<Map<String, dynamic>> projectListByType,
  }) {
    List<DashboardProject> projects = projectList
        .map(DashboardProject.fromJson)
        .where((DashboardProject item) => item.projectId.isNotEmpty)
        .toList(growable: false);
    // Web Home falls back to unique getProjectListByType rows when the list is empty.
    if (projects.isEmpty) {
      final Map<String, DashboardProject> unique = <String, DashboardProject>{};
      for (final Map<String, dynamic> row in projectListByType) {
        final DashboardProject item = DashboardProject.fromJson(row);
        final String key = item.projectId.isNotEmpty
            ? item.projectId
            : item.projectName;
        if (key.isEmpty || unique.containsKey(key)) {
          continue;
        }
        unique[key] = item;
      }
      projects = unique.values.toList(growable: false);
    }
    final double commissionedKm = projects.fold<double>(
      0,
      (double sum, DashboardProject item) => sum + item.commissionedLengthKm,
    );
    return HomeDashboardData(
      totalProjects: projects.length,
      totalLengthKm: dashboardHardcodedLengthKm,
      commissionedKm: commissionedKm,
      inProgressKm: (dashboardHardcodedLengthKm - commissionedKm)
          .clamp(0, dashboardHardcodedLengthKm)
          .toDouble(),
      orgUsers: DashboardOrgUser.uniqueFromRows(usersByType),
      projects: projects,
      projectTypes: projectTypes
          .map(DashboardProjectType.fromJson)
          .where((DashboardProjectType item) => item.id.isNotEmpty)
          .toList(growable: false),
      projectsByType: projectListByType
          .map(DashboardProject.fromJson)
          .where((DashboardProject item) => item.projectId.isNotEmpty)
          .toList(growable: false),
      majorItemRows: projectListByType,
    );
  }
}

class DashboardKpis {
  const DashboardKpis({
    required this.totalProjects,
    required this.totalLengthKm,
    required this.commissionedKm,
    required this.inProgressKm,
  });

  final int totalProjects;
  final double totalLengthKm;
  final double commissionedKm;
  final double inProgressKm;

  String get totalLengthLabel => totalLengthKm.toStringAsFixed(3);

  String get commissionedLabel => commissionedKm.toStringAsFixed(2);

  String get inProgressLabel => inProgressKm.toStringAsFixed(3);

  String get projectUnit => totalProjects == 1 ? 'project' : 'projects';
}

class DashboardExportProject {
  const DashboardExportProject({
    required this.id,
    required this.name,
    required this.type,
    required this.length,
    required this.commissioned,
    required this.items,
  });

  final String id;
  final String name;
  final String type;
  final String length;
  final String commissioned;
  final List<DashboardMajorItem> items;
}

class DashboardMajorItem {
  const DashboardMajorItem({
    required this.item,
    required this.unit,
    required this.scope,
    required this.completed,
    required this.progress,
    required this.tdc,
  });

  final String item;
  final String unit;
  final double scope;
  final double completed;
  final String progress;
  final String tdc;

  String get scopeLabel => _plainNumber(scope);

  String get completedLabel => _plainNumber(completed);
}

/// Same grouping as web `Bfe`: one row per structure_type.
List<DashboardMajorItem> groupMajorItems(List<Map<String, dynamic>> rows) {
  final Map<String, _MajorItemAcc> byType = <String, _MajorItemAcc>{};
  final List<String> order = <String>[];
  for (final Map<String, dynamic> row in rows) {
    final String item =
        _read(row, const <String>['structure_type', 'structureType']).isEmpty
        ? 'Others'
        : _read(row, const <String>['structure_type', 'structureType']);
    final _MajorItemAcc acc = byType.putIfAbsent(item, () {
      order.add(item);
      return _MajorItemAcc(
        unit: _read(row, const <String>['unit', 'unitName']),
      );
    });
    acc.scope += _parseLeadingNumber(row['scope']);
    acc.completed += _parseLeadingNumber(row['completed']);
    final Object? progress = _firstPresent(row, const <String>[
      'financial_progress',
      'financialProgress',
    ]);
    if (progress != null) {
      acc.financialProgress = progress;
    }
    final String tdc = _read(row, const <String>[
      'revised_target_date',
      'revisedTargetDate',
    ]);
    if (tdc.isNotEmpty) {
      acc.tdc = tdc;
    }
  }
  return order
      .map((String item) {
        final _MajorItemAcc acc = byType[item]!;
        final double progress = acc.financialProgress != null
            ? _parseLeadingNumber(acc.financialProgress)
            : (acc.scope > 0 ? acc.completed / acc.scope * 100 : 0);
        return DashboardMajorItem(
          item: item,
          unit: acc.unit,
          scope: acc.scope,
          completed: acc.completed,
          progress: progress.isNaN ? '0.00' : progress.toStringAsFixed(2),
          tdc: acc.tdc,
        );
      })
      .toList(growable: false);
}

class _MajorItemAcc {
  _MajorItemAcc({required this.unit});

  final String unit;
  double scope = 0;
  double completed = 0;
  Object? financialProgress;
  String tdc = '';
}

String _plainNumber(double value) {
  if (value == value.roundToDouble()) {
    return value.round().toString();
  }
  return value.toString();
}

double _parseLeadingNumber(Object? value) {
  if (value == null) {
    return 0;
  }
  if (value is num) {
    return value.toDouble();
  }
  final Match? match = RegExp(
    r'[-+]?\d*\.?\d+',
  ).firstMatch(value.toString().trim().replaceAll(',', ''));
  if (match == null) {
    return 0;
  }
  return double.tryParse(match.group(0)!) ?? 0;
}

class DashboardProjectType {
  const DashboardProjectType({required this.id, required this.name});

  final String id;
  final String name;

  factory DashboardProjectType.fromJson(Map<String, dynamic> json) {
    return DashboardProjectType(
      id: _read(json, const <String>['project_type_id', 'id']),
      name: _read(json, const <String>[
        'project_type_name',
        'name',
        'type_name',
      ]),
    );
  }
}

class DashboardProject {
  const DashboardProject({
    required this.projectId,
    required this.projectName,
    required this.projectTypeId,
    required this.projectTypeName,
    required this.status,
    required this.lengthKm,
    required this.commissionedLengthKm,
    required this.structureType,
    required this.scope,
    required this.completed,
  });

  final String projectId;
  final String projectName;
  final String projectTypeId;
  final String projectTypeName;
  final String status;
  final double lengthKm;
  final double commissionedLengthKm;
  final String structureType;
  final String scope;
  final String completed;

  factory DashboardProject.fromJson(Map<String, dynamic> json) {
    return DashboardProject(
      projectId: _read(json, const <String>['project_id', 'projectId']),
      projectName: _read(json, const <String>['project_name', 'projectName']),
      projectTypeId: _read(json, const <String>[
        'project_type_id_fk',
        'project_type_id',
        'projectTypeIdFk',
        'projectTypeId',
      ]),
      projectTypeName: _read(json, const <String>[
        'project_type_name',
        'projectTypeName',
      ]),
      status: _read(json, const <String>['project_status', 'status']),
      // Per-project length only — never map total_length (portfolio aggregate).
      lengthKm: _toDouble(
        _firstPresent(json, const <String>[
          'proposed_length',
          'proposedLength',
          'length_km',
          'lengthKm',
          'length',
          'project_length',
          'projectLength',
        ]),
      ),
      // No portfolio-level commissioned field in live API; sum per project.
      commissionedLengthKm: _toDouble(
        _firstPresent(json, const <String>[
          'commissioned_length',
          'commissionedLength',
          'commissioned_length_km',
          'commissioned',
        ]),
      ),
      structureType: _read(json, const <String>[
        'structure_type',
        'structureType',
      ]),
      scope: _read(json, const <String>['scope']),
      completed: _read(json, const <String>['completed']),
    );
  }
}

class DashboardOrgUser {
  const DashboardOrgUser({
    required this.userId,
    required this.userName,
    required this.designation,
    required this.userTypeFk,
    required this.reportingToId,
    required this.projectCount,
    required this.projectName,
  });

  final String userId;
  final String userName;
  final String designation;
  final String userTypeFk;
  final String reportingToId;
  final int projectCount;
  final String projectName;

  static List<DashboardOrgUser> uniqueFromRows(
    List<Map<String, dynamic>> rows,
  ) {
    final Map<String, DashboardOrgUser> byId = <String, DashboardOrgUser>{};
    final List<String> order = <String>[];
    for (final Map<String, dynamic> row in rows) {
      final DashboardOrgUser user = DashboardOrgUser.fromJson(row);
      if (user.userId.isEmpty) {
        continue;
      }
      final DashboardOrgUser? existing = byId[user.userId];
      if (existing == null) {
        order.add(user.userId);
        byId[user.userId] = user;
      } else if (user.projectCount > existing.projectCount) {
        byId[user.userId] = user;
      }
    }
    return order.map((String id) => byId[id]!).toList(growable: false);
  }

  factory DashboardOrgUser.fromJson(Map<String, dynamic> json) {
    return DashboardOrgUser(
      userId: _read(json, const <String>['userId', 'user_id']),
      userName: _read(json, const <String>['userName', 'user_name']),
      designation: _read(json, const <String>['designation']),
      userTypeFk: _read(json, const <String>[
        'userTypeFk',
        'user_type_fk',
      ]).toUpperCase(),
      reportingToId: _read(json, const <String>[
        'reportingToIdSrfk',
        'reporting_to_id_srfk',
      ]),
      projectCount: _toInt(json['projectCount'] ?? json['project_count']),
      projectName: _read(json, const <String>['projectName', 'project_name']),
    );
  }
}

String _read(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    final Object? value = json[key];
    if (value == null) {
      continue;
    }
    final String text = value.toString().trim();
    if (text.isNotEmpty && text.toLowerCase() != 'null') {
      return text;
    }
  }
  return '';
}

Object? _firstPresent(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    final Object? value = json[key];
    if (value == null) {
      continue;
    }
    if (value is String && value.trim().isEmpty) {
      continue;
    }
    return value;
  }
  return null;
}

double _toDouble(Object? value) {
  if (value == null) {
    return 0;
  }
  return double.tryParse(value.toString().trim().replaceAll(',', '')) ?? 0;
}

int _toInt(Object? value) {
  if (value == null) {
    return 0;
  }
  return int.tryParse(value.toString().trim().split('.').first) ?? 0;
}

class OrgChartNode {
  const OrgChartNode({required this.user, required this.children});

  final DashboardOrgUser user;
  final List<OrgChartNode> children;
}

List<OrgChartNode> buildOrgForest(List<DashboardOrgUser> users) {
  if (users.isEmpty) {
    return const <OrgChartNode>[];
  }
  final Map<String, DashboardOrgUser> byId = <String, DashboardOrgUser>{
    for (final DashboardOrgUser user in users) user.userId: user,
  };
  final Map<String, String> parentOf = <String, String>{};
  for (final DashboardOrgUser user in users) {
    final String? parentId = _parentId(user, byId, users);
    if (parentId != null) {
      parentOf[user.userId] = parentId;
    }
  }
  final Map<String, String> linked = _withoutCycles(parentOf);
  final Map<String, List<DashboardOrgUser>> childrenOf =
      <String, List<DashboardOrgUser>>{};
  for (final DashboardOrgUser user in users) {
    final String? parentId = linked[user.userId];
    if (parentId == null) {
      continue;
    }
    childrenOf.putIfAbsent(parentId, () => <DashboardOrgUser>[]).add(user);
  }

  OrgChartNode nodeFor(DashboardOrgUser user, Set<String> stack) {
    if (!stack.add(user.userId)) {
      return OrgChartNode(user: user, children: const <OrgChartNode>[]);
    }
    final List<OrgChartNode> children = <OrgChartNode>[
      for (final DashboardOrgUser child
          in childrenOf[user.userId] ?? const <DashboardOrgUser>[])
        nodeFor(child, stack),
    ];
    stack.remove(user.userId);
    return OrgChartNode(
      user: user,
      children: List<OrgChartNode>.unmodifiable(children),
    );
  }

  return <OrgChartNode>[
    for (final DashboardOrgUser user in users)
      if (!linked.containsKey(user.userId)) nodeFor(user, <String>{}),
  ];
}

String? _parentId(
  DashboardOrgUser user,
  Map<String, DashboardOrgUser> byId,
  List<DashboardOrgUser> users,
) {
  final String raw = user.reportingToId;
  if (raw.isNotEmpty) {
    if (raw != user.userId && byId.containsKey(raw)) {
      return raw;
    }
    return null;
  }
  return _fallbackParentId(user, users);
}

String? _fallbackParentId(DashboardOrgUser user, List<DashboardOrgUser> users) {
  String? firstOf(String type) {
    for (final DashboardOrgUser candidate in users) {
      if (candidate.userId == user.userId) {
        continue;
      }
      if (candidate.userTypeFk == type) {
        return candidate.userId;
      }
    }
    return null;
  }

  switch (user.userTypeFk) {
    case 'CAO':
      return null;
    case 'HOD':
      return firstOf('CAO');
    case 'DYHOD':
      return firstOf('HOD') ?? firstOf('CAO');
    default:
      return firstOf('HOD') ?? firstOf('CAO');
  }
}

Map<String, String> _withoutCycles(Map<String, String> parentOf) {
  final Map<String, String> linked = <String, String>{};
  for (final MapEntry<String, String> entry in parentOf.entries) {
    final Set<String> seen = <String>{entry.key};
    String? current = entry.value;
    var cycle = false;
    while (current != null) {
      if (!seen.add(current)) {
        cycle = true;
        break;
      }
      current = parentOf[current];
    }
    if (!cycle) {
      linked[entry.key] = entry.value;
    }
  }
  return linked;
}
