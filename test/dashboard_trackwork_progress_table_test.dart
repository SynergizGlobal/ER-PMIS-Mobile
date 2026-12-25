import 'package:flutter_test/flutter_test.dart';
import 'package:er_pmis_mobile/src/core/constants/api_constants.dart';
import 'package:er_pmis_mobile/src/features/works/domain/entities/progress_table_row.dart';
import 'package:er_pmis_mobile/src/features/works/domain/entities/trackwork_chart.dart';

void main() {
  test('dashboard strip and progress table paths match the web', () {
    expect(ApiConstants.trackworkPath, '/api/trackwork');
    expect(ApiConstants.stationDetailPath, '/api/station-detail');
    expect(ApiConstants.progressTablePath, '/api/progresstablev2');
    expect(ApiConstants.progressTableDrillKeys, <String>[
      'structureType',
      'structure',
      'component',
      'element',
    ]);
  });

  test('TrackworkChart.fromMap reads live trackwork fields', () {
    final TrackworkChart chart = TrackworkChart.fromMap(<String, dynamic>{
      'project': 'P01',
      'fromM': 32439.0,
      'toM': 60000.0,
      'activities': <String>['Ballast Spreading'],
      'segments': <String, dynamic>{
        'Ballast Spreading': <Map<String, dynamic>>[
          <String, dynamic>{
            'inspDate': '',
            'fromM': 32439.0,
            'unit': 'Tkm',
            'toM': 37000.0,
            'rfi': '',
            'qty': 4.6,
            'status': 'not_started',
          },
        ],
      },
    });

    expect(chart.project, 'P01');
    expect(chart.fromM, 32439.0);
    expect(chart.toM, 60000.0);
    expect(chart.activities, <String>['Ballast Spreading']);
    expect(chart.segments['Ballast Spreading'], hasLength(1));
    expect(chart.segments['Ballast Spreading']!.first.toM, 37000.0);
    expect(chart.segments['Ballast Spreading']!.first.qty, 4.6);
    expect(chart.isEmpty, isFalse);
  });

  test('StationStripChart.fromMap accepts an empty stations list', () {
    final StationStripChart chart = StationStripChart.fromMap(<String, dynamic>{
      'project': 'P01',
      'stations': <dynamic>[],
    });
    expect(chart.project, 'P01');
    expect(chart.stations, isEmpty);
  });

  test('ProgressTableRow.fromMap and drill query match the web', () {
    final ProgressTableRow row = ProgressTableRow.fromMap(<String, dynamic>{
      'id': 'Major Bridge',
      'name': 'Major Bridge',
      'unit': '%',
      'scope': 100.0,
      'done': 0.0,
      'tdc': '2027-02-22',
    });
    expect(row.drillId, 'Major Bridge');
    expect(row.scope, 100.0);

    const ProgressTableQuery root = ProgressTableQuery(projectId: 'P01');
    expect(root.toQueryParameters(), <String, String>{'projectId': 'P01'});

    final ProgressTableQuery drilled = root.drill('Major Bridge');
    expect(drilled.toQueryParameters(), <String, String>{
      'projectId': 'P01',
      'structureType': 'Major Bridge',
    });
    expect(drilled.canDrill, isTrue);

    final ProgressTableQuery leaf = drilled
        .drill('MJB 74')
        .drill('Foundation')
        .drill('Abutment A1');
    expect(leaf.toQueryParameters(), <String, String>{
      'projectId': 'P01',
      'structureType': 'Major Bridge',
      'structure': 'MJB 74',
      'component': 'Foundation',
      'element': 'Abutment A1',
    });
    expect(leaf.canDrill, isFalse);
  });
}
