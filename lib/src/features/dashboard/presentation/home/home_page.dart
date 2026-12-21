import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:er_pmis_mobile/src/app/theme/app_theme.dart';
import 'package:er_pmis_mobile/src/core/constants/app_assets.dart';
import 'package:er_pmis_mobile/src/core/network/user_friendly_error_message.dart';
import 'package:er_pmis_mobile/src/core/widgets/app_fullscreen_loader.dart';
import 'package:er_pmis_mobile/src/features/dashboard/data/dashboard_export.dart';
import 'package:er_pmis_mobile/src/features/dashboard/domain/entities/home_dashboard_data.dart';
import 'package:er_pmis_mobile/src/features/dashboard/presentation/home/providers/home_dashboard_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const String routeName = 'home';
  static const String routePath = '/home';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<HomeDashboardData> dashboard = ref.watch(
      homeDashboardProvider,
    );

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(
          AppAssets.dashboardBackground,
          fit: BoxFit.cover,
          alignment: Alignment.center,
          errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF0F2A5C)),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0x66FFFFFF), Color(0x33FFFFFF)],
            ),
          ),
        ),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double minHeight = constraints.hasBoundedHeight
                ? constraints.maxHeight
                : 0;
            final double minWidth = constraints.hasBoundedWidth
                ? constraints.maxWidth
                : 0;
            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(homeDashboardProvider);
                await ref.read(homeDashboardProvider.future);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: minWidth,
                    minHeight: minHeight,
                  ),
                  child: dashboard.when(
                    loading: () => const AppFullscreenLoader(),
                    error: (Object error, StackTrace stackTrace) {
                      final String message = error is DioException
                          ? userFriendlyErrorMessage(error)
                          : error.toString();
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(message, textAlign: TextAlign.center),
                                  const SizedBox(height: 12),
                                  FilledButton(
                                    onPressed: () =>
                                        ref.invalidate(homeDashboardProvider),
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    data: (HomeDashboardData data) =>
                        _DashboardBody(data: data),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _DashboardBody extends StatefulWidget {
  const _DashboardBody({required this.data});

  final HomeDashboardData data;

  @override
  State<_DashboardBody> createState() => _DashboardBodyState();
}

class _DashboardBodyState extends State<_DashboardBody> {
  String _projectId = '';
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _syncDefaultProject();
  }

  @override
  void didUpdateWidget(_DashboardBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data.projects != widget.data.projects) {
      _syncDefaultProject();
    }
  }

  void _syncDefaultProject() {
    final List<DashboardProject> projects = widget.data.projects;
    if (projects.length == 1) {
      _projectId = projects.single.projectId;
      return;
    }
    if (_projectId.isNotEmpty &&
        projects.every(
          (DashboardProject project) => project.projectId != _projectId,
        )) {
      _projectId = '';
    }
  }

  Future<void> _exportCsv() async {
    await _runExport(() {
      return shareDashboardCsv(data: widget.data, projectId: _projectId);
    });
  }

  Future<void> _generateReport() async {
    await _runExport(() {
      return shareDashboardPdf(data: widget.data, projectId: _projectId);
    });
  }

  Future<void> _runExport(Future<void> Function() action) async {
    if (_exporting) {
      return;
    }
    setState(() => _exporting = true);
    try {
      await action();
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() => _exporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final HomeDashboardData data = widget.data;
    final DashboardKpis kpis = data.kpisFor(projectId: _projectId);
    final AppPalette palette = AppPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x1F0F2A5C),
                  blurRadius: 24,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'EASTERN RAILWAY – PMIS',
                    style: TextStyle(
                      color: palette.mutedText,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Project Management Dashboard',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F2A5C),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _dropdownValue(data),
                    isExpanded: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFCFD8E3)),
                      ),
                    ),
                    items: <DropdownMenuItem<String>>[
                      if (data.projects.length != 1)
                        const DropdownMenuItem<String>(
                          value: '',
                          child: Text('All Projects'),
                        ),
                      for (final DashboardProject project in data.projects)
                        DropdownMenuItem<String>(
                          value: project.projectId,
                          child: Text(
                            project.projectName,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (String? value) {
                      setState(() => _projectId = value ?? '');
                    },
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCF5E3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.circle,
                            size: 10,
                            color: Color(0xFF16A34A),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Live',
                            style: TextStyle(
                              color: Color(0xFF166534),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _exporting ? null : _exportCsv,
                          icon: const Icon(Icons.download_outlined, size: 18),
                          label: const Text('Export'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _exporting ? null : _generateReport,
                          icon: const Icon(
                            Icons.description_outlined,
                            size: 18,
                          ),
                          label: const Text('Generate Report'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF0F2A5C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool twoCol = constraints.maxWidth >= 360;
              final List<Widget> cards = <Widget>[
                _StatCard(
                  icon: Icons.work_outline_rounded,
                  iconFill: const Color(0xFFFBE0E3),
                  iconColor: const Color(0xFFC1121F),
                  accent: const Color(0xFFC1121F),
                  label: 'TOTAL\nPROJECTS',
                  value: '${kpis.totalProjects}',
                  unit: kpis.projectUnit,
                  inlineUnit: true,
                ),
                _StatCard(
                  icon: Icons.straighten_rounded,
                  iconFill: const Color(0xFFFBE0E3),
                  iconColor: const Color(0xFFC1121F),
                  accent: const Color(0xFFC1121F),
                  label: 'TOTAL\nLENGTH',
                  value: kpis.totalLengthLabel,
                  unit: 'km',
                ),
                _StatCard(
                  icon: Icons.workspace_premium_outlined,
                  iconFill: const Color(0xFFDCF3E2),
                  iconColor: const Color(0xFF198754),
                  accent: const Color(0xFF198754),
                  label: 'COMMISSIONED',
                  value: kpis.commissionedLabel,
                  unit: 'km',
                ),
                _StatCard(
                  icon: Icons.groups_outlined,
                  iconFill: const Color(0xFFDBEAFB),
                  iconColor: const Color(0xFF1A5FC4),
                  accent: const Color(0xFF1A5FC4),
                  label: 'IN PROGRESS',
                  value: kpis.inProgressLabel,
                  unit: 'km',
                ),
              ];
              if (!twoCol) {
                return Column(
                  children: <Widget>[
                    for (int i = 0; i < cards.length; i++) ...<Widget>[
                      if (i > 0) const SizedBox(height: 8),
                      cards[i],
                    ],
                  ],
                );
              }
              return Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(child: cards[0]),
                      const SizedBox(width: 8),
                      Expanded(child: cards[1]),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(child: cards[2]),
                      const SizedBox(width: 8),
                      Expanded(child: cards[3]),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String? _dropdownValue(HomeDashboardData data) {
    if (data.projects.length == 1) {
      return data.projects.single.projectId;
    }
    if (_projectId.isEmpty) {
      return '';
    }
    final bool exists = data.projects.any(
      (DashboardProject project) => project.projectId == _projectId,
    );
    return exists ? _projectId : '';
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconFill,
    required this.iconColor,
    required this.accent,
    required this.label,
    required this.value,
    required this.unit,
    this.inlineUnit = false,
  });

  final IconData icon;
  final Color iconFill;
  final Color iconColor;
  final Color accent;
  final String label;
  final String value;
  final String unit;
  final bool inlineUnit;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 108),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.95)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x1F0F2A5C),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(width: 4, color: accent),
          const SizedBox(width: 10),
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: iconFill,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      height: 1.25,
                      color: Color(0xFF1F2A44),
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (inlineUnit)
                    Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          TextSpan(
                            text: value,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F2A5C),
                            ),
                          ),
                          TextSpan(
                            text: ' $unit',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF0F2A5C),
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...<Widget>[
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F2A5C),
                      ),
                    ),
                    Text(
                      unit,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF0F2A5C),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
