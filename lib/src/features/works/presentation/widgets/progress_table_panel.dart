import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:er_pmis_mobile/src/core/network/user_friendly_error_message.dart';
import 'package:er_pmis_mobile/src/core/widgets/app_fullscreen_loader.dart';
import 'package:er_pmis_mobile/src/features/works/domain/entities/progress_table_row.dart';
import 'package:er_pmis_mobile/src/features/works/presentation/providers/works_providers.dart';

/// Progress Table: `GET /api/progresstablev2?projectId=` with drill-down.
class ProgressTablePanel extends ConsumerStatefulWidget {
  const ProgressTablePanel({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProgressTablePanel> createState() => _ProgressTablePanelState();
}

class _ProgressTablePanelState extends ConsumerState<ProgressTablePanel> {
  late ProgressTableQuery _query;

  @override
  void initState() {
    super.initState();
    _query = ProgressTableQuery(projectId: widget.projectId);
  }

  @override
  void didUpdateWidget(covariant ProgressTablePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.projectId != widget.projectId) {
      _query = ProgressTableQuery(projectId: widget.projectId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<ProgressTableRow>> rows = ref.watch(
      progressTableProvider(_query),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (_query.ancestors.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  _query = ProgressTableQuery(
                    projectId: widget.projectId,
                    ancestors: _query.ancestors.sublist(
                      0,
                      _query.ancestors.length - 1,
                    ),
                  );
                });
              },
              icon: const Icon(Icons.arrow_back, size: 18),
              label: Text(_query.ancestors.join(' / ')),
            ),
          ),
        Expanded(
          child: rows.when(
            loading: () => const AppFullscreenLoader(),
            error: (Object error, StackTrace _) => _Retry(
              message: error is DioException
                  ? userFriendlyErrorMessage(error)
                  : error.toString(),
              onRetry: () => ref.invalidate(progressTableProvider(_query)),
            ),
            data: (List<ProgressTableRow> data) {
              if (data.isEmpty) {
                return _Retry(
                  message: 'No progress table rows for this project.',
                  onRetry: () => ref.invalidate(progressTableProvider(_query)),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                itemCount: data.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (BuildContext context, int index) {
                  final ProgressTableRow row = data[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(row.name.isEmpty ? row.id : row.name),
                    subtitle: Text(
                      '${_num(row.done)} / ${_num(row.scope)} ${row.unit}'
                      '${row.tdc.isEmpty ? '' : '  ·  TDC ${row.tdc}'}',
                    ),
                    trailing: _query.canDrill
                        ? const Icon(Icons.chevron_right)
                        : null,
                    onTap: !_query.canDrill
                        ? null
                        : () {
                            setState(() {
                              _query = _query.drill(row.drillId);
                            });
                          },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

String _num(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(2);
}
