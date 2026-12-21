import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:er_pmis_mobile/src/app/theme/app_theme.dart';
import 'package:er_pmis_mobile/src/features/dashboard/domain/entities/home_dashboard_data.dart';
import 'package:er_pmis_mobile/src/features/dashboard/presentation/home/home_page.dart';
import 'package:er_pmis_mobile/src/features/dashboard/presentation/home/providers/home_dashboard_provider.dart';

const HomeDashboardData _sample = HomeDashboardData(
  totalProjects: 2,
  totalLengthKm: 27.561,
  commissionedKm: 0,
  inProgressKm: 27.561,
  orgUsers: <DashboardOrgUser>[],
  projects: <DashboardProject>[
    DashboardProject(
      projectId: 'P01',
      projectName: 'Godda – Mahagama',
      projectTypeId: '1',
      projectTypeName: 'New Lines',
      status: 'Open',
      lengthKm: 27.561,
      commissionedLengthKm: 0,
      structureType: '',
      scope: '',
      completed: '',
    ),
    DashboardProject(
      projectId: 'P02',
      projectName: 'Second project',
      projectTypeId: '1',
      projectTypeName: 'New Lines',
      status: 'Open',
      lengthKm: 10,
      commissionedLengthKm: 0,
      structureType: '',
      scope: '',
      completed: '',
    ),
  ],
  projectTypes: <DashboardProjectType>[],
  projectsByType: <DashboardProject>[],
  majorItemRows: <Map<String, dynamic>>[],
);

Future<void> _pumpHome(WidgetTester tester, ThemeData theme) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        homeDashboardProvider.overrideWith((Ref ref) async => _sample),
      ],
      child: MaterialApp(
        theme: theme,
        home: const Scaffold(body: HomePage()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('dark Home keeps Export and project selector readable', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester, AppTheme.dark);

    expect(find.text('Export'), findsOneWidget);
    expect(find.text('All Projects'), findsOneWidget);
    expect(find.text('Generate Report'), findsOneWidget);

    final OutlinedButton exportButton = tester.widget(
      find.widgetWithText(OutlinedButton, 'Export'),
    );
    final Color exportColor = exportButton.style!.foregroundColor!.resolve(
      <WidgetState>{},
    )!;
    expect(
      exportColor.computeLuminance(),
      greaterThan(0.4),
      reason: 'Export label must stay light on the dark Home card',
    );

    final DropdownButtonFormField<String> selector = tester.widget(
      find.byType(DropdownButtonFormField<String>),
    );
    final Color? selectedColor = DefaultTextStyle.of(
      tester.element(find.text('All Projects')),
    ).style.color;
    expect(
      selectedColor?.computeLuminance(),
      greaterThan(0.4),
      reason: 'Project selector text must stay light on the dark field',
    );
    expect(selector.decoration.fillColor, AppPalette.dark.fieldFill);
  });

  testWidgets('light Home keeps Export and project selector readable', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester, AppTheme.light);

    expect(find.text('Export'), findsOneWidget);
    expect(find.text('All Projects'), findsOneWidget);

    final OutlinedButton exportButton = tester.widget(
      find.widgetWithText(OutlinedButton, 'Export'),
    );
    final Color exportColor = exportButton.style!.foregroundColor!.resolve(
      <WidgetState>{},
    )!;
    expect(exportColor.computeLuminance(), lessThan(0.4));

    final DropdownButtonFormField<String> selector = tester.widget(
      find.byType(DropdownButtonFormField<String>),
    );
    expect(selector.decoration.fillColor, AppPalette.light.fieldFill);
  });
}
