import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/section_card.dart';
import 'migration_controller.dart';

/// Phase 9: legacy MiniSoft workbook import. Always dry-runs first; commit
/// is only enabled once a dry-run reconciles cleanly, and requires an
/// explicit confirmation since it writes historical rows into the live
/// database (08_MIGRATION.md: "Do not overwrite production data without
/// confirmation").
class MigrationPage extends ConsumerStatefulWidget {
  const MigrationPage({super.key});

  @override
  ConsumerState<MigrationPage> createState() => _MigrationPageState();
}

class _MigrationPageState extends ConsumerState<MigrationPage> {
  final _pathController = TextEditingController(text: '../MiniSoft Version 2.0.1 (1).xlsm');
  Map<String, dynamic>? _report;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _pathController.dispose();
    super.dispose();
  }

  bool get _canCommit {
    final report = _report;
    if (report == null) return false;
    return report['reconciliation_ok'] == true && (report['movement_rows_failed'] as int? ?? 1) == 0;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: SectionCard(
        title: 'Legacy Data Migration',
        subtitle: 'Import the MiniSoft Excel workbook\'s stock movement history and master data. '
            'Always dry-run first — it makes zero database writes and only reports what would happen.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _pathController,
              decoration: const InputDecoration(
                labelText: 'Workbook path (server-side, relative to the backend process)',
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: _loading ? null : () => _run(commit: false),
                  icon: const Icon(Icons.play_arrow_outlined),
                  label: const Text('Run Dry Run'),
                ),
                OutlinedButton.icon(
                  onPressed: (_loading || !_canCommit) ? null : _confirmAndCommit,
                  icon: const Icon(Icons.warning_amber_outlined),
                  label: const Text('Commit Import'),
                ),
              ],
            ),
            if (!_canCommit && _report != null) ...[
              const SizedBox(height: 8),
              Text(
                'Commit is disabled: the dry-run has reconciliation mismatches or failed rows. Fix and re-run before committing.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            if (_loading) const LinearProgressIndicator(),
            if (_error != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer)),
              ),
            if (_report != null) _ReportView(report: _report!),
          ],
        ),
      ),
    );
  }

  Future<void> _run({required bool commit}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final report = await ref.read(migrationRepositoryProvider).importLegacyWorkbook(
            filePath: _pathController.text.trim(),
            commit: commit,
          );
      setState(() => _report = report);
    } catch (error) {
      setState(() => _error = '$error');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _confirmAndCommit() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Commit Legacy Import?'),
        content: Text(
          'This will write ${_report?['movement_rows_imported'] ?? 0} stock movement rows, '
          '${_report?['steel_items_created'] ?? 0} new steel items, and '
          '${_report?['account_ledgers_created'] ?? 0} new account ledgers into the live database. '
          'This affects real, shared data and is not easily reversible. Continue?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Commit'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _run(commit: true);
    }
  }
}

class _ReportView extends StatelessWidget {
  const _ReportView({required this.report});

  final Map<String, dynamic> report;

  @override
  Widget build(BuildContext context) {
    final reconciliation = List<Map<String, dynamic>>.from(report['stock_reconciliation'] ?? []);
    final errors = List<Map<String, dynamic>>.from(report['errors'] ?? []);
    final typeCounts = Map<String, dynamic>.from(report['transaction_type_counts'] ?? {});

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _StatTile(label: 'Mode', value: '${report['mode']}'),
            _StatTile(label: 'Rows Read', value: '${report['movement_rows_read']}'),
            _StatTile(label: 'Imported', value: '${report['movement_rows_imported']}'),
            _StatTile(label: 'Skipped (already imported)', value: '${report['movement_rows_skipped_existing']}'),
            _StatTile(label: 'Failed Rows', value: '${report['movement_rows_failed']}'),
            _StatTile(label: 'Steel Items to Create', value: '${report['steel_items_created']} of ${report['steel_items_read']}'),
            _StatTile(label: 'Account Ledgers to Create', value: '${report['account_ledgers_created']} of ${report['account_ledgers_read']}'),
          ],
        ),
        const SizedBox(height: 16),
        Text('Transaction Type Counts', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: typeCounts.entries.map((e) => Chip(label: Text('${e.key}: ${e.value}'))).toList(),
        ),
        const SizedBox(height: 16),
        Text('Stock Reconciliation vs. Workbook STOCK Sheet', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Item')),
              DataColumn(label: Text('Expected Closing')),
              DataColumn(label: Text('Computed Closing')),
              DataColumn(label: Text('Status')),
            ],
            rows: reconciliation.map((row) {
              final matches = row['matches'] == true;
              return DataRow(
                cells: [
                  DataCell(Text('${row['item_name']}')),
                  DataCell(Text('${row['expected_closing']}')),
                  DataCell(Text('${row['computed_closing']}')),
                  DataCell(
                    Icon(
                      matches ? Icons.check_circle : Icons.error,
                      color: matches ? Colors.green : Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
        if (errors.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Row Errors (${errors.length})', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          ...errors.take(20).map(
                (e) => Text('Row ${e['row_no']} (SrNO ${e['sr_no']}): ${e['message']}'),
              ),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: Theme.of(context).textTheme.titleMedium),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
