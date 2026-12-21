import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:er_pmis_mobile/src/core/constants/app_assets.dart';
import 'package:er_pmis_mobile/src/features/dashboard/domain/entities/home_dashboard_data.dart';

const String dashboardReportPdfFileName = 'ER PMIS _ Godda – Mahagama.pdf';
const String dashboardProjectTitle = 'Godda – Mahagama New BG Line Project';

String dashboardCsvFileName(DateTime generatedAt) {
  final String month = generatedAt.month.toString().padLeft(2, '0');
  final String day = generatedAt.day.toString().padLeft(2, '0');
  return 'ER_PMIS_Dashboard_${generatedAt.year}-$month-$day.csv';
}

String buildDashboardCsv({
  required HomeDashboardData data,
  required DateTime generatedAt,
  String projectId = '',
}) {
  final DashboardKpis kpis = data.kpisFor(projectId: projectId);
  final List<DashboardExportProject> projects = data.exportProjects(
    projectId: projectId,
  );
  final List<List<String>> rows = <List<String>>[
    <String>['ER PMIS - Project Management Dashboard'],
    <String>['Eastern Railway - Godda-Mahagama New BG Line Project'],
    <String>['Generated on', _csvGeneratedOn(generatedAt)],
    <String>[],
    <String>['SUMMARY'],
    <String>['Total Projects', '${kpis.totalProjects}'],
    <String>['Total Length (km)', kpis.totalLengthLabel],
    <String>['Commissioned (km)', kpis.commissionedLabel],
    <String>['In Progress (km)', kpis.inProgressLabel],
    <String>[],
    <String>['PROJECTS'],
    <String>[
      'Project ID',
      'Project Name',
      'Project Type',
      'Length (km)',
      'Commissioned (km)',
    ],
    for (final DashboardExportProject project in projects)
      <String>[
        project.id,
        project.name,
        project.type,
        project.length,
        project.commissioned,
      ],
    <String>[],
    <String>['STATUS OF MAJOR ITEMS'],
    <String>[
      'Project',
      'Item',
      'Unit',
      'Scope',
      'Completed',
      'Progress %',
      'TDC',
    ],
  ];
  for (final DashboardExportProject project in projects) {
    if (project.items.isEmpty) {
      rows.add(<String>[project.name, 'No data']);
      continue;
    }
    for (final DashboardMajorItem item in project.items) {
      rows.add(<String>[
        project.name,
        item.item,
        item.unit,
        item.scopeLabel,
        item.completedLabel,
        item.progress,
        item.tdc,
      ]);
    }
  }
  return '\uFEFF${rows.map(_csvLine).join('\r\n')}';
}

String dashboardReportPlainText({
  required HomeDashboardData data,
  required DateTime generatedAt,
  String projectId = '',
}) {
  final DashboardKpis kpis = data.kpisFor(projectId: projectId);
  final List<DashboardExportProject> projects = data.exportProjects(
    projectId: projectId,
  );
  final StringBuffer buffer = StringBuffer()
    ..writeln('EASTERN RAILWAY')
    ..writeln('ER PMIS – Project Status Report')
    ..writeln('$dashboardProjectTitle | ${_pdfHeaderStamp(generatedAt)}')
    ..writeln('Summary')
    ..writeln('TOTAL PROJECTS ${kpis.totalProjects}')
    ..writeln('TOTAL LENGTH ${kpis.totalLengthLabel} km')
    ..writeln('COMMISSIONED ${kpis.commissionedLabel} km')
    ..writeln('IN PROGRESS ${kpis.inProgressLabel} km')
    ..writeln('Status of Major Items');
  for (final DashboardExportProject project in projects) {
    buffer
      ..writeln(project.name)
      ..writeln(
        '${project.type} | Length: ${project.length} km | Commissioned: ${project.commissioned} km',
      );
    for (final DashboardMajorItem item in project.items) {
      buffer.writeln(
        '${item.item} ${item.unit} ${indianGroupedNumber(item.scope)} ${indianGroupedNumber(item.completed)} ${item.progress} % ${item.tdc}',
      );
    }
  }
  buffer.writeln('Generated from ER PMIS · pmis-clfprojects-er.org');
  return buffer.toString();
}

class _DashboardPdfFonts {
  const _DashboardPdfFonts({required this.regular, required this.bold});

  final pw.Font regular;
  final pw.Font bold;
}

Future<_DashboardPdfFonts> _loadDashboardPdfFonts() async {
  try {
    return _DashboardPdfFonts(
      regular: await PdfGoogleFonts.notoSansRegular(),
      bold: await PdfGoogleFonts.notoSansBold(),
    );
  } on Object {
    return _DashboardPdfFonts(
      regular: pw.Font.helvetica(),
      bold: pw.Font.helveticaBold(),
    );
  }
}

String _pdfSafe(String text) {
  // PdfGoogleFonts can fall back to Helvetica, which cannot draw these glyphs.
  return text.replaceAll('–', '-').replaceAll('—', '-').replaceAll('·', '.');
}

Future<Uint8List> buildDashboardPdfBytes({
  required HomeDashboardData data,
  required DateTime generatedAt,
  String projectId = '',
  Uint8List? logoBytes,
}) async {
  final DashboardKpis kpis = data.kpisFor(projectId: projectId);
  final List<DashboardExportProject> projects = data.exportProjects(
    projectId: projectId,
  );
  final _DashboardPdfFonts fonts = await _loadDashboardPdfFonts();
  final pw.Document document = pw.Document(
    title: _pdfSafe('ER PMIS – Project Status Report'),
    producer: 'ER PMIS',
    theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold),
  );
  final pw.MemoryImage? logo = logoBytes == null || logoBytes.isEmpty
      ? null
      : pw.MemoryImage(logoBytes);
  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(28, 28, 28, 32),
      footer: (pw.Context context) {
        return pw.Column(
          children: <pw.Widget>[
            pw.SizedBox(height: 8),
            pw.Center(
              child: pw.Text(
                _pdfSafe('Generated from ER PMIS · pmis-clfprojects-er.org'),
                style: pw.TextStyle(
                  font: fonts.regular,
                  fontSize: 9,
                  color: PdfColors.blueGrey400,
                ),
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: <pw.Widget>[
                pw.Text(
                  _pdfFooterStamp(generatedAt),
                  style: pw.TextStyle(font: fonts.regular, fontSize: 8),
                ),
                pw.Text(
                  'ER PMIS Report - ${_isoDate(generatedAt)}',
                  style: pw.TextStyle(font: fonts.regular, fontSize: 8),
                ),
                pw.Text(
                  '${context.pageNumber}/${context.pagesCount}',
                  style: pw.TextStyle(font: fonts.regular, fontSize: 8),
                ),
              ],
            ),
          ],
        );
      },
      build: (pw.Context context) {
        return <pw.Widget>[
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              if (logo != null) ...<pw.Widget>[
                pw.Image(logo, width: 42, height: 42),
                pw.SizedBox(width: 10),
              ],
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: <pw.Widget>[
                  pw.Text(
                    'EASTERN RAILWAY',
                    style: pw.TextStyle(
                      font: fonts.bold,
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromInt(0xFF0F2A5C),
                    ),
                  ),
                ],
              ),
              pw.Spacer(),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: <pw.Widget>[
                  pw.Text(
                    _pdfSafe('ER PMIS – Project Status Report'),
                    style: pw.TextStyle(
                      font: fonts.bold,
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    _pdfSafe(
                      '$dashboardProjectTitle | ${_pdfHeaderStamp(generatedAt)}',
                    ),
                    style: pw.TextStyle(font: fonts.regular, fontSize: 9),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Summary',
            style: pw.TextStyle(
              font: fonts.bold,
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            children: <pw.Widget>[
              _pdfStat('TOTAL PROJECTS', '${kpis.totalProjects}', fonts),
              _pdfStat('TOTAL LENGTH', '${kpis.totalLengthLabel} km', fonts),
              _pdfStat('COMMISSIONED', '${kpis.commissionedLabel} km', fonts),
              _pdfStat('IN PROGRESS', '${kpis.inProgressLabel} km', fonts),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Status of Major Items',
            style: pw.TextStyle(
              font: fonts.bold,
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          if (projects.isEmpty)
            pw.Text(
              'No projects to show.',
              style: pw.TextStyle(font: fonts.regular),
            )
          else
            for (final DashboardExportProject project
                in projects) ...<pw.Widget>[
              pw.Text(
                _pdfSafe(project.name),
                style: pw.TextStyle(
                  font: fonts.bold,
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                '${project.type} | Length: ${project.length} km | Commissioned: ${project.commissioned} km',
                style: pw.TextStyle(
                  font: fonts.regular,
                  fontSize: 9,
                  color: PdfColors.blueGrey700,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.TableHelper.fromTextArray(
                headers: const <String>[
                  'Item',
                  'Unit',
                  'Scope',
                  'Completed',
                  'Progress %',
                  'TDC',
                ],
                data: project.items.isEmpty
                    ? <List<String>>[
                        <String>['No data', '', '', '', '', ''],
                      ]
                    : <List<String>>[
                        for (final DashboardMajorItem item in project.items)
                          <String>[
                            item.item,
                            item.unit,
                            indianGroupedNumber(item.scope),
                            indianGroupedNumber(item.completed),
                            '${item.progress} %',
                            item.tdc,
                          ],
                      ],
                headerStyle: pw.TextStyle(
                  font: fonts.bold,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                  fontSize: 8,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColor.fromInt(0xFF0F2A5C),
                ),
                cellStyle: pw.TextStyle(font: fonts.regular, fontSize: 8),
                cellAlignment: pw.Alignment.centerLeft,
                headerAlignment: pw.Alignment.centerLeft,
                cellAlignments: <int, pw.Alignment>{
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                  4: pw.Alignment.centerRight,
                },
                border: pw.TableBorder.all(
                  color: PdfColors.blueGrey200,
                  width: 0.4,
                ),
              ),
              pw.SizedBox(height: 12),
            ],
        ];
      },
    ),
  );
  return document.save();
}

Future<void> shareDashboardCsv({
  required HomeDashboardData data,
  String projectId = '',
  DateTime? generatedAt,
  Rect? sharePositionOrigin,
}) async {
  final DateTime stamp = generatedAt ?? DateTime.now();
  final String csv = buildDashboardCsv(
    data: data,
    generatedAt: stamp,
    projectId: projectId,
  );
  final String fileName = dashboardCsvFileName(stamp);
  final Directory directory = await getTemporaryDirectory();
  final File file = File('${directory.path}/$fileName');
  await file.writeAsBytes(utf8.encode(csv), flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: <XFile>[XFile(file.path, mimeType: 'text/csv', name: fileName)],
      sharePositionOrigin: sharePositionOrigin,
    ),
  );
}

Future<void> shareDashboardPdf({
  required HomeDashboardData data,
  String projectId = '',
  DateTime? generatedAt,
  Rect? sharePositionOrigin,
}) async {
  final DateTime stamp = generatedAt ?? DateTime.now();
  Uint8List? logoBytes;
  try {
    final ByteData asset = await rootBundle.load(AppAssets.railwayLogo);
    logoBytes = asset.buffer.asUint8List();
  } on Object {
    logoBytes = null;
  }
  final Uint8List bytes = await buildDashboardPdfBytes(
    data: data,
    generatedAt: stamp,
    projectId: projectId,
    logoBytes: logoBytes,
  );
  final Directory directory = await getTemporaryDirectory();
  final File file = File('${directory.path}/$dashboardReportPdfFileName');
  await file.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: <XFile>[
        XFile(
          file.path,
          mimeType: 'application/pdf',
          name: dashboardReportPdfFileName,
        ),
      ],
      sharePositionOrigin: sharePositionOrigin,
    ),
  );
}

pw.Widget _pdfStat(String label, String value, _DashboardPdfFonts fonts) {
  return pw.Expanded(
    child: pw.Container(
      margin: const pw.EdgeInsets.only(right: 6),
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.blueGrey200),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Text(
            label,
            style: pw.TextStyle(
              font: fonts.regular,
              fontSize: 7,
              color: PdfColors.blueGrey600,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              font: fonts.bold,
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );
}

String _csvLine(List<String> cells) => cells.map(_csvCell).join(',');

String _csvCell(String value) {
  if (value.contains(',') || value.contains('"') || value.contains('\n')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}

String _csvGeneratedOn(DateTime value) {
  final String hour = _hour12(value.hour).toString();
  final String minute = value.minute.toString().padLeft(2, '0');
  final String second = value.second.toString().padLeft(2, '0');
  return '${value.day}/${value.month}/${value.year}, $hour:$minute:$second ${_ampm(value.hour)}';
}

String _pdfHeaderStamp(DateTime value) {
  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final String day = value.day.toString().padLeft(2, '0');
  final String hour = _hour12(value.hour).toString().padLeft(2, '0');
  final String minute = value.minute.toString().padLeft(2, '0');
  return '$day ${months[value.month - 1]} ${value.year}, $hour:$minute ${_ampm(value.hour)}';
}

String _pdfFooterStamp(DateTime value) {
  final String day = value.day.toString().padLeft(2, '0');
  final String month = value.month.toString().padLeft(2, '0');
  final String hour = value.hour.toString().padLeft(2, '0');
  final String minute = value.minute.toString().padLeft(2, '0');
  return '$day/$month/${value.year}, $hour:$minute';
}

String _isoDate(DateTime value) {
  final String month = value.month.toString().padLeft(2, '0');
  final String day = value.day.toString().padLeft(2, '0');
  return '${value.year}-$month-$day';
}

int _hour12(int hour) {
  final int hour12 = hour % 12;
  return hour12 == 0 ? 12 : hour12;
}

String _ampm(int hour) => hour >= 12 ? 'pm' : 'am';

String indianGroupedNumber(double value) {
  final bool whole = value == value.roundToDouble();
  final String raw = whole ? value.round().toString() : value.toString();
  final List<String> parts = raw.split('.');
  final String digits = parts[0].replaceFirst('-', '');
  final String sign = raw.startsWith('-') ? '-' : '';
  if (digits.length <= 3) {
    return '$sign$digits${parts.length > 1 ? '.${parts[1]}' : ''}';
  }
  final String last3 = digits.substring(digits.length - 3);
  String rest = digits.substring(0, digits.length - 3);
  final List<String> groups = <String>[];
  while (rest.length > 2) {
    groups.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) {
    groups.insert(0, rest);
  }
  return '$sign${groups.join(',')},$last3${parts.length > 1 ? '.${parts[1]}' : ''}';
}
