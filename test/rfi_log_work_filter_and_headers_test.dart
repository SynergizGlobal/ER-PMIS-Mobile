import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:er_pmis_mobile/src/app/theme/app_theme.dart';
import 'package:er_pmis_mobile/src/features/rfi/domain/entities/rfi_filter_option.dart';
import 'package:er_pmis_mobile/src/features/rfi/domain/entities/rfi_inspection_catalog.dart';
import 'package:er_pmis_mobile/src/features/rfi/domain/entities/rfi_inspection_filter.dart';
import 'package:er_pmis_mobile/src/features/rfi/domain/entities/rfi_log_row.dart';
import 'package:er_pmis_mobile/src/features/rfi/presentation/widgets/rfi_log_filter_bar.dart';
import 'package:er_pmis_mobile/src/features/rfi/presentation/widgets/rfi_log_table.dart';

void main() {
  const RfiInspectionCatalog catalog = RfiInspectionCatalog(
    categories: <RfiFilterOption>[
      RfiFilterOption(id: 'WORK', label: 'WORK'),
      RfiFilterOption(id: 'QUALITY_OR_SAFETY', label: 'QUALITY_OR_SAFETY'),
    ],
    components: <RfiFilterOption>[RfiFilterOption(id: 'C1', label: 'RCC Box')],
    elements: <RfiFilterOption>[RfiFilterOption(id: 'E1', label: 'Concreting')],
    items: <RfiFilterOption>[
      RfiFilterOption(id: '4', label: 'Item', numberId: 4),
    ],
    materials: <RfiFilterOption>[
      RfiFilterOption(id: '2', label: 'Material', numberId: 2),
    ],
    qualitySafety: <RfiFilterOption>[
      RfiFilterOption(id: '96', label: 'Safety', numberId: 96),
    ],
  );

  testWidgets('WORK RFI Log filters match the web field set', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: RfiLogFilterBar(
            filter: const RfiInspectionFilter(rfiCategory: 'WORK'),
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

    expect(find.text('RFI Category'), findsOneWidget);
    expect(find.text('Project'), findsOneWidget);
    expect(find.text('Contract'), findsOneWidget);
    expect(find.text('Structure Type'), findsOneWidget);
    expect(find.text('Structure'), findsOneWidget);
    expect(find.text('Component'), findsOneWidget);
    expect(find.text('Element'), findsOneWidget);
    expect(find.text('Quality/Safety'), findsNothing);
    expect(find.text('Item'), findsNothing);
    expect(find.text('Material'), findsNothing);
  });

  testWidgets('RFI Log headers match the web for WORK and QUALITY_OR_SAFETY', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: RfiLogTable(
            rows: <RfiLogRow>[
              _row(
                category: 'WORK',
                description: 'Concreting',
                rfiId: 'RFI_W_1',
              ),
              _row(
                category: 'WORK',
                description: 'Excavation',
                rfiId: 'RFI_W_2',
              ),
              _row(
                category: 'QUALITY_OR_SAFETY',
                description: 'Safety',
                rfiId: 'RFI_Q_1',
              ),
            ],
            onPreview: (_) {},
            onDownload: (_) {},
            onAction: (_, _) {},
            canReopenAccess: false,
          ),
        ),
      ),
    );

    for (final String label in RfiLogTable.headerLabels) {
      expect(find.text(label), findsWidgets);
    }
    expect(find.text('Concreting'), findsOneWidget);
    expect(find.text('Excavation'), findsOneWidget);
    expect(find.text('Safety'), findsOneWidget);
    expect(find.text('96'), findsNothing);
  });
}

RfiLogRow _row({
  required String category,
  required String description,
  required String rfiId,
}) {
  return RfiLogRow(
    id: 1,
    status: 'CREATED',
    contract: 'P01EN01',
    structure: '43 (RCC Box)',
    project: 'P01',
    rfiCategory: category,
    rfiDescription: description,
    rfiId: rfiId,
    nameOfRepresentative: 'Rep',
    person: 'Engineer',
    dateRaised: '25-12-2026',
    conRespondedDate: '',
    enggRespondedDate: '',
    notes: '',
    txnId: '1',
    validationStatus: '',
  );
}
