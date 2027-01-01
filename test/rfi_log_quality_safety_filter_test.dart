import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:er_pmis_mobile/src/app/theme/app_theme.dart';
import 'package:er_pmis_mobile/src/core/constants/api_constants.dart';
import 'package:er_pmis_mobile/src/features/rfi/data/datasources/rfi_inspection_remote_data_source.dart';
import 'package:er_pmis_mobile/src/features/rfi/domain/entities/rfi_inspection_catalog.dart';
import 'package:er_pmis_mobile/src/features/rfi/domain/entities/rfi_inspection_filter.dart';
import 'package:er_pmis_mobile/src/features/rfi/presentation/widgets/rfi_log_filter_bar.dart';

void main() {
  late RfiInspectionCatalog catalog;

  setUpAll(() async {
    catalog = await RfiInspectionRemoteDataSource(
      _qualitySafetyDio(),
    ).fetchFilters(const RfiInspectionFilter(rfiCategory: 'QUALITY_OR_SAFETY'));
  });

  test('Quality/Safety filter payload id 96 maps to Safety', () {
    expect(catalog.qualitySafety, hasLength(1));
    expect(catalog.qualitySafety.single.numberId, 96);
    expect(catalog.qualitySafety.single.label, 'Safety');
  });

  testWidgets('RFI Log Quality/Safety id 96 displays as Safety', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: RfiLogFilterBar(
            filter: const RfiInspectionFilter(
              rfiCategory: 'QUALITY_OR_SAFETY',
              qualityOrSafetyId: 96,
            ),
            catalog: catalog,
            enabled: true,
            onClear: () {},
            onCategory: (_) {},
            onProject: (_) {},
            onContract: (_) {},
            onStructureType: (_) {},
            onStructure: (_) {},
            onComponent: (_) {},
            onElement: (_) {},
            onItem: (_) {},
            onMaterial: (_) {},
            onQuality: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Quality/Safety'), findsOneWidget);
    expect(find.text('Safety'), findsOneWidget);
    expect(find.text('96'), findsNothing);
  });
}

Dio _qualitySafetyDio() {
  final Dio dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: options.path == ApiConstants.rfiLogFilterQualitySafetyPath
                ? <Map<String, dynamic>>[
                    <String, dynamic>{'id': 96, 'description': 'Safety'},
                  ]
                : options.path == ApiConstants.rfiLogFilterCategoryPath
                ? <Map<String, dynamic>>[
                    <String, dynamic>{'rfiCategory': 'QUALITY_OR_SAFETY'},
                  ]
                : const <dynamic>[],
          ),
        );
      },
    ),
  );
  return dio;
}
