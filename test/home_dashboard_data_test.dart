import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:er_pmis_mobile/src/features/dashboard/data/dashboard_export.dart';
import 'package:er_pmis_mobile/src/features/dashboard/domain/entities/home_dashboard_data.dart';

HomeDashboardData _erSampleDashboard() {
  return HomeDashboardData.fromApiLists(
    projectList: <Map<String, dynamic>>[
      <String, dynamic>{
        'project_id': 'P01',
        'project_name':
            'Godda – Mahagama New Rail Line (Km 32.439 to Km 60.00)',
        'project_status': 'Open',
        'project_type_name': 'New Lines',
        'total_length': 27.561,
        'proposed_length': 27.561,
        'commissioned_length': null,
      },
    ],
    usersByType: const <Map<String, dynamic>>[],
    projectTypes: <Map<String, dynamic>>[
      <String, dynamic>{
        'project_type_id': '1',
        'project_type_name': 'New Lines',
      },
    ],
    projectListByType: <Map<String, dynamic>>[
      <String, dynamic>{
        'project_id': 'P01',
        'project_name':
            'Godda – Mahagama New Rail Line (Km 32.439 to Km 60.00)',
        'length': 27.561,
        'financial_progress': 0,
        'revised_target_date': '08-01-2028',
        'unit': 'Cum',
        'scope': '95304 Cum',
        'completed': '0 Cum',
        'structure_type': 'Blanketing',
      },
      <String, dynamic>{
        'project_id': 'P01',
        'structure_type': 'Earthwork',
        'unit': 'Cum',
        'scope': '4083198 Cum',
        'completed': '1 Cum',
        'financial_progress': 0,
        'revised_target_date': '31-12-2027',
      },
      <String, dynamic>{
        'project_id': 'P01',
        'structure_type': 'Major Bridge',
        'unit': 'Nos',
        'scope': '17',
        'completed': '0',
        'financial_progress': 0,
        'revised_target_date': '03-12-2027',
      },
      <String, dynamic>{
        'project_id': 'P01',
        'structure_type': 'Minor Bridge',
        'unit': 'Nos',
        'scope': '39',
        'completed': '0',
        'financial_progress': 0,
        'revised_target_date': '26-01-2028',
      },
      <String, dynamic>{
        'project_id': 'P01',
        'structure_type': 'RUB',
        'unit': 'Nos',
        'scope': '15',
        'completed': '0',
        'financial_progress': 0,
        'revised_target_date': '31-01-2028',
      },
      <String, dynamic>{
        'project_id': 'P01',
        'structure_type': 'Track Supply',
        'unit': 'Nos',
        'scope': '6',
        'completed': '0',
        'financial_progress': 0,
        'revised_target_date': '02-11-2027',
      },
      <String, dynamic>{
        'project_id': 'P01',
        'structure_type': 'Track Work',
        'unit': 'Tkm',
        'scope': '28',
        'completed': '0',
        'financial_progress': 0,
        'revised_target_date': '04-02-2028',
      },
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'ER web cards: 1 project, 27.561 km, 0.00 commissioned, 27.561 in progress',
    () {
      final HomeDashboardData data = _erSampleDashboard();
      final DashboardKpis kpis = data.kpisFor();

      expect(kpis.totalProjects, 1);
      expect(kpis.totalLengthLabel, '27.561');
      expect(kpis.commissionedLabel, '0.00');
      expect(kpis.inProgressLabel, '27.561');
      expect(kpis.projectUnit, 'project');
    },
  );

  test('commissioned length is subtracted from the hardcoded 27.561 km', () {
    final HomeDashboardData data = HomeDashboardData.fromApiLists(
      projectList: <Map<String, dynamic>>[
        <String, dynamic>{
          'project_id': 'P01',
          'project_name': 'Godda',
          'commissioned_length': '2.5',
        },
      ],
      usersByType: const <Map<String, dynamic>>[],
      projectTypes: const <Map<String, dynamic>>[],
      projectListByType: const <Map<String, dynamic>>[],
    );

    expect(data.kpisFor().commissionedLabel, '2.50');
    expect(data.kpisFor().inProgressLabel, '25.061');
  });

  test('dashboard CSV matches the web export columns and ER sample rows', () {
    final String csv = buildDashboardCsv(
      data: _erSampleDashboard(),
      generatedAt: DateTime(2026, 12, 21, 21, 53, 1),
    );

    expect(csv.startsWith('\uFEFF'), isTrue);
    expect(csv.contains('\r\n'), isTrue);
    expect(
      dashboardCsvFileName(DateTime(2026, 12, 21)),
      'ER_PMIS_Dashboard_2026-12-21.csv',
    );
    expect(
      csv.replaceFirst('\uFEFF', ''),
      'ER PMIS - Project Management Dashboard\r\n'
      'Eastern Railway - Godda-Mahagama New BG Line Project\r\n'
      'Generated on,"21/12/2026, 9:53:01 pm"\r\n'
      '\r\n'
      'SUMMARY\r\n'
      'Total Projects,1\r\n'
      'Total Length (km),27.561\r\n'
      'Commissioned (km),0.00\r\n'
      'In Progress (km),27.561\r\n'
      '\r\n'
      'PROJECTS\r\n'
      'Project ID,Project Name,Project Type,Length (km),Commissioned (km)\r\n'
      'P01,Godda – Mahagama New Rail Line (Km 32.439 to Km 60.00),New Lines,27.561,0.00\r\n'
      '\r\n'
      'STATUS OF MAJOR ITEMS\r\n'
      'Project,Item,Unit,Scope,Completed,Progress %,TDC\r\n'
      'Godda – Mahagama New Rail Line (Km 32.439 to Km 60.00),Blanketing,Cum,95304,0,0.00,08-01-2028\r\n'
      'Godda – Mahagama New Rail Line (Km 32.439 to Km 60.00),Earthwork,Cum,4083198,1,0.00,31-12-2027\r\n'
      'Godda – Mahagama New Rail Line (Km 32.439 to Km 60.00),Major Bridge,Nos,17,0,0.00,03-12-2027\r\n'
      'Godda – Mahagama New Rail Line (Km 32.439 to Km 60.00),Minor Bridge,Nos,39,0,0.00,26-01-2028\r\n'
      'Godda – Mahagama New Rail Line (Km 32.439 to Km 60.00),RUB,Nos,15,0,0.00,31-01-2028\r\n'
      'Godda – Mahagama New Rail Line (Km 32.439 to Km 60.00),Track Supply,Nos,6,0,0.00,02-11-2027\r\n'
      'Godda – Mahagama New Rail Line (Km 32.439 to Km 60.00),Track Work,Tkm,28,0,0.00,04-02-2028',
    );
  });

  test('dashboard PDF includes the project name and summary figures', () async {
    final DateTime generatedAt = DateTime(2026, 12, 21, 21, 53);
    final String report = dashboardReportPlainText(
      data: _erSampleDashboard(),
      generatedAt: generatedAt,
    );
    expect(report, contains('Godda – Mahagama New BG Line Project'));
    expect(
      report,
      contains('Godda – Mahagama New Rail Line (Km 32.439 to Km 60.00)'),
    );
    expect(report, contains('TOTAL PROJECTS 1'));
    expect(report, contains('TOTAL LENGTH 27.561 km'));
    expect(report, contains('COMMISSIONED 0.00 km'));
    expect(report, contains('IN PROGRESS 27.561 km'));
    expect(report, contains('Blanketing Cum 95,304 0 0.00 % 08-01-2028'));
    expect(report, contains('Earthwork Cum 40,83,198 1 0.00 % 31-12-2027'));

    final Uint8List bytes = await buildDashboardPdfBytes(
      data: _erSampleDashboard(),
      generatedAt: generatedAt,
    );
    expect(bytes.sublist(0, 4), utf8.encode('%PDF'));
    expect(dashboardReportPdfFileName, 'ER PMIS _ Godda – Mahagama.pdf');
  });

  test('org chart groups CAO, HOD and reporting DYHOD users', () {
    final HomeDashboardData data = HomeDashboardData.fromApiLists(
      projectList: const <Map<String, dynamic>>[],
      usersByType: <Map<String, dynamic>>[
        <String, dynamic>{
          'userId': 'PMIS_SU_001',
          'userName': 'ABHAY KUMAR SHARMA',
          'designation': 'CAO/CN/BNC',
          'userTypeFk': 'CAO',
          'reportingToIdSrfk': 'PMIS_SU_001',
          'projectCount': 1,
        },
        <String, dynamic>{
          'userId': 'PMIS_CE_001',
          'userName': 'CE One',
          'designation': 'CE/CN/III/BNC',
          'userTypeFk': 'HOD',
          'reportingToIdSrfk': 'PMIS_SU_001',
          'projectCount': 1,
        },
        <String, dynamic>{
          'userId': 'PMIS_DY_001',
          'userName': 'Dy CE',
          'designation': 'Dy. CE',
          'userTypeFk': 'DYHOD',
          'reportingToIdSrfk': 'PMIS_CE_001',
          'projectCount': 1,
        },
      ],
      projectTypes: <Map<String, dynamic>>[
        <String, dynamic>{
          'project_type_id': '1',
          'project_type_name': 'New Lines',
        },
      ],
      projectListByType: const <Map<String, dynamic>>[],
    );

    expect(data.caoUsers.single.designation, 'CAO/CN/BNC');
    expect(data.hodUsers.single.userId, 'PMIS_CE_001');
    expect(data.dyhodsReportingTo('PMIS_CE_001').single.userId, 'PMIS_DY_001');
    expect(data.projectTypes.single.name, 'New Lines');
  });

  test(
    'org child is nested under its parent and is not a sibling of the root',
    () {
      final HomeDashboardData data = HomeDashboardData.fromApiLists(
        projectList: const <Map<String, dynamic>>[],
        usersByType: <Map<String, dynamic>>[
          <String, dynamic>{
            'userId': 'PMIS_SU_001',
            'designation': 'CAO/CN/BNC',
            'userTypeFk': 'CAO',
            'reportingToIdSrfk': 'PMIS_SU_001',
            'projectCount': 1,
          },
          <String, dynamic>{
            'userId': 'PMIS_CE_001',
            'designation': 'CE/CN/I/BNC',
            'userTypeFk': 'HOD',
            'reportingToIdSrfk': 'PMIS_SU_001',
            'projectCount': 0,
          },
          <String, dynamic>{
            'userId': 'PMIS_CE_002',
            'designation': 'CE/CN/II/BNC',
            'userTypeFk': 'HOD',
            'reportingToIdSrfk': 'PMIS_SU_001',
            'projectCount': 0,
          },
          <String, dynamic>{
            'userId': 'PMIS_DY_001',
            'designation': 'Dy.CE/CE1/CN/BNC',
            'userTypeFk': 'DYHOD',
            'reportingToIdSrfk': 'PMIS_CE_001',
            'projectCount': 0,
          },
          <String, dynamic>{
            'userId': 'PMIS_TL_001',
            'designation': 'TEAM LEADER',
            'userTypeFk': 'OTHER',
            'reportingToIdSrfk': 'PMIS_CE_001',
            'projectCount': 0,
          },
        ],
        projectTypes: const <Map<String, dynamic>>[],
        projectListByType: const <Map<String, dynamic>>[],
      );

      final List<OrgChartNode> forest = data.orgForest;
      expect(forest.map((OrgChartNode node) => node.user.userId), <String>[
        'PMIS_SU_001',
      ]);
      final OrgChartNode root = forest.single;
      expect(
        root.children.map((OrgChartNode node) => node.user.userId).toList(),
        <String>['PMIS_CE_001', 'PMIS_CE_002'],
      );
      expect(
        root.children.first.children
            .map((OrgChartNode node) => node.user.userId)
            .toList(),
        <String>['PMIS_DY_001', 'PMIS_TL_001'],
      );
      expect(root.children.last.children, isEmpty);
      expect(
        forest.map((OrgChartNode node) => node.user.userId),
        isNot(contains('PMIS_DY_001')),
      );
      expect(
        root.children.map((OrgChartNode node) => node.user.userId),
        isNot(contains('PMIS_DY_001')),
      );
    },
  );

  test('org highlight is self plus direct reportees only', () {
    final HomeDashboardData data = HomeDashboardData.fromApiLists(
      projectList: const <Map<String, dynamic>>[],
      usersByType: <Map<String, dynamic>>[
        <String, dynamic>{
          'userId': 'PMIS_SU_001',
          'designation': 'CAO/CN/BNC',
          'userTypeFk': 'CAO',
          'reportingToIdSrfk': 'PMIS_SU_001',
          'projectCount': 1,
        },
        <String, dynamic>{
          'userId': 'PMIS_SU_009',
          'designation': 'CE/CN/II/UBL',
          'userTypeFk': 'HOD',
          'reportingToIdSrfk': 'PMIS_SU_001',
          'projectCount': 1,
        },
        <String, dynamic>{
          'userId': 'PMIS_CE_001',
          'designation': 'CE/CN/I/UBL',
          'userTypeFk': 'HOD',
          'reportingToIdSrfk': 'PMIS_SU_001',
          'projectCount': 0,
        },
        <String, dynamic>{
          'userId': 'PMIS_IU_035',
          'designation': 'XEN/C/KURJ',
          'userTypeFk': 'OTHER',
          'reportingToIdSrfk': 'PMIS_SU_009',
          'projectCount': 0,
        },
        <String, dynamic>{
          'userId': 'PMIS_IU_036',
          'designation': 'AXEN/C/Khajuraho',
          'userTypeFk': 'OTHER',
          'reportingToIdSrfk': 'PMIS_SU_009',
          'projectCount': 5,
        },
      ],
      projectTypes: const <Map<String, dynamic>>[],
      projectListByType: const <Map<String, dynamic>>[],
    );

    expect(data.orgHighlightIds('PMIS_SU_009'), <String>{
      'PMIS_SU_009',
      'PMIS_IU_035',
      'PMIS_IU_036',
    });
    expect(data.orgHighlightIds('PMIS_SU_009'), isNot(contains('PMIS_SU_001')));
    expect(data.orgHighlightIds('PMIS_SU_009'), isNot(contains('PMIS_CE_001')));
    expect(data.orgHighlightIds(''), isEmpty);
  });

  test('missing parent ids follow CAO then HOD then DYHOD', () {
    final HomeDashboardData data = HomeDashboardData.fromApiLists(
      projectList: const <Map<String, dynamic>>[],
      usersByType: const <Map<String, dynamic>>[
        <String, dynamic>{
          'userId': 'CAO_1',
          'designation': 'CAO/CN/BNC',
          'userTypeFk': 'CAO',
          'projectCount': 1,
        },
        <String, dynamic>{
          'userId': 'HOD_1',
          'designation': 'CE/CN/I/BNC',
          'userTypeFk': 'HOD',
          'projectCount': 0,
        },
        <String, dynamic>{
          'userId': 'DY_1',
          'designation': 'Dy. CE',
          'userTypeFk': 'DYHOD',
          'projectCount': 0,
        },
      ],
      projectTypes: <Map<String, dynamic>>[],
      projectListByType: <Map<String, dynamic>>[],
    );

    final OrgChartNode root = data.orgForest.single;
    expect(root.user.userId, 'CAO_1');
    expect(root.children.single.user.userId, 'HOD_1');
    expect(root.children.single.children.single.user.userId, 'DY_1');
    expect(
      root.children.map((OrgChartNode node) => node.user.userId),
      isNot(contains('DY_1')),
    );
  });
}
