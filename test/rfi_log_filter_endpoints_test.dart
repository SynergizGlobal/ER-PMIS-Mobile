import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:er_pmis_mobile/src/core/constants/api_constants.dart';
import 'package:er_pmis_mobile/src/features/rfi/data/datasources/rfi_inspection_remote_data_source.dart';
import 'package:er_pmis_mobile/src/features/rfi/domain/entities/rfi_inspection_catalog.dart';
import 'package:er_pmis_mobile/src/features/rfi/domain/entities/rfi_inspection_filter.dart';

void main() {
  const RfiInspectionFilter logFilter = RfiInspectionFilter(
    rfiCategory: 'WORK',
    projectId: 'P01',
    contractId: 'P01EN01',
    structureType: 'Important Bridge',
    structureId: 43,
    componentId: 'C1',
    elementId: 'E1',
  );

  test(
    'RFI Log filters call /api/rfiLog/filter-list-* and map web labels',
    () async {
      final List<String> paths = <String>[];
      final RfiInspectionCatalog catalog = await RfiInspectionRemoteDataSource(
        _recordingDio(paths, _logFilterData),
      ).fetchFilters(logFilter);

      expect(paths.toSet(), <String>{
        ApiConstants.rfiLogFilterCategoryPath,
        ApiConstants.rfiLogFilterProjectPath,
        ApiConstants.rfiLogFilterContractPath,
        ApiConstants.rfiLogFilterStructureTypePath,
        ApiConstants.rfiLogFilterStructurePath,
        ApiConstants.rfiLogFilterItemPath,
        ApiConstants.rfiLogFilterMaterialPath,
        ApiConstants.rfiLogFilterQualitySafetyPath,
        ApiConstants.rfiLogFilterComponentPath,
        ApiConstants.rfiLogFilterElementPath,
      });
      expect(paths, hasLength(10));
      expect(paths, isNot(contains(ApiConstants.rfiFilterContractPath)));
      expect(paths, isNot(contains(ApiConstants.rfiFilterStructurePath)));
      expect(catalog.projects.single.id, 'P01');
      expect(catalog.projects.single.label, 'Itarsi - Bhopal');
      expect(catalog.contracts.single.id, 'P01EN01');
      expect(catalog.contracts.single.label, 'EPC Contract');
      expect(catalog.structures.single.numberId, 43);
      expect(catalog.structures.single.label, '43 (RCC Box)');
      expect(catalog.components.single.label, 'RCC Box');
      expect(catalog.elements.single.label, 'Concreting');
    },
  );

  test(
    'Inspection omits componentId and elementId from filter and details posts',
    () async {
      final List<Map<String, dynamic>> bodies = <Map<String, dynamic>>[];
      final List<String> paths = <String>[];
      final RfiInspectionRemoteDataSource source =
          RfiInspectionRemoteDataSource(
            _recordingDio(paths, (_) => const <dynamic>[], bodies: bodies),
          );

      await source.fetch(logFilter);
      await source.fetchDetails(logFilter);

      expect(paths, contains(ApiConstants.rfiFilterContractPath));
      expect(paths, contains(ApiConstants.rfiFilterStructurePath));
      expect(paths, contains(ApiConstants.rfiDetailsPath));
      expect(bodies, isNotEmpty);
      for (final Map<String, dynamic> body in bodies) {
        expect(body.containsKey('componentId'), isFalse);
        expect(body.containsKey('elementId'), isFalse);
        expect(body['rfiCategory'], 'WORK');
        expect(body['structureId'], 43);
      }
    },
  );
}

Dio _recordingDio(
  List<String> paths,
  dynamic Function(String path) dataFor, {
  List<Map<String, dynamic>>? bodies,
}) {
  final Dio dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        paths.add(options.path);
        if (bodies != null && options.data is Map) {
          bodies.add(Map<String, dynamic>.from(options.data as Map));
        }
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: dataFor(options.path),
          ),
        );
      },
    ),
  );
  return dio;
}

dynamic _logFilterData(String path) {
  if (path == ApiConstants.rfiLogFilterCategoryPath) {
    return <Map<String, dynamic>>[
      <String, dynamic>{'rfiCategory': 'WORK'},
    ];
  }
  if (path == ApiConstants.rfiLogFilterProjectPath) {
    return <Map<String, dynamic>>[
      <String, dynamic>{'projectId': 'P01', 'projectName': 'Itarsi - Bhopal'},
    ];
  }
  if (path == ApiConstants.rfiLogFilterContractPath) {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'contractId': 'P01EN01',
        'contractName': 'EPC Contract',
      },
    ];
  }
  if (path == ApiConstants.rfiLogFilterStructureTypePath) {
    return <Map<String, dynamic>>[
      <String, dynamic>{'structureType': 'Important Bridge'},
    ];
  }
  if (path == ApiConstants.rfiLogFilterStructurePath) {
    return <Map<String, dynamic>>[
      <String, dynamic>{'structureId': 43, 'structure': '43 (RCC Box)'},
    ];
  }
  if (path == ApiConstants.rfiLogFilterComponentPath) {
    return <Map<String, dynamic>>[
      <String, dynamic>{'componentId': 'C1', 'componentName': 'RCC Box'},
    ];
  }
  if (path == ApiConstants.rfiLogFilterElementPath) {
    return <Map<String, dynamic>>[
      <String, dynamic>{'elementId': 'E1', 'elementName': 'Concreting'},
    ];
  }
  return const <dynamic>[];
}
