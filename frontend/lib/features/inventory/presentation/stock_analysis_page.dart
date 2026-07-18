import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/party_picker_field.dart';
import '../../steel/application/steel_controller.dart';
import 'inventory_controller.dart';

/// Movement trend and velocity ranking view — the "Stock Analysis" screen
/// from the Phase 6 plan (module 4: Stock Movement Analysis).
class StockAnalysisPage extends ConsumerStatefulWidget {
  const StockAnalysisPage({super.key});

  @override
  ConsumerState<StockAnalysisPage> createState() => _StockAnalysisPageState();
}

class _StockAnalysisPageState extends ConsumerState<StockAnalysisPage> {
  PickerOption? _item;
  int _days = 30;
  List<PickerOption> _itemOptions = [];
  bool _loadingItems = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadItems());
  }

  Future<void> _loadItems() async {
    try {
      final steel = await ref.read(steelRepositoryProvider).listSteel(size: 200);
      setState(() {
        _itemOptions = steel.items.map((s) => PickerOption(id: s.id, label: '${s.code} — ${s.name}')).toList();
        _loadingItems = false;
      });
    } catch (error) {
      setState(() => _loadingItems = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load steel items: $error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = MovementQuery(steelItemId: _item?.id, days: _days);
    final analysisAsync = ref.watch(movementAnalysisProvider(query));
    final seriesAsync = ref.watch(movementSeriesProvider(query));
    final velocityAsync = ref.watch(velocityRankingProvider(_days));

    return Scaffold(
      appBar: AppBar(title: const Text('Stock Analysis')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionCard(
              title: 'Movement Trend',
              subtitle: 'Inbound/outbound movement for a steel item over a selected period.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 280,
                        child: _loadingItems
                            ? const LinearProgressIndicator()
                            : PartyPickerField(
                                label: 'Steel item (all items if empty)',
                                options: _itemOptions,
                                onSelected: (option) => setState(() => _item = option),
                              ),
                      ),
                      SizedBox(
                        width: 160,
                        child: DropdownButtonFormField<int>(
                          initialValue: _days,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Period'),
                          items: const [
                            DropdownMenuItem(value: 7, child: Text('Last 7 days')),
                            DropdownMenuItem(value: 30, child: Text('Last 30 days')),
                            DropdownMenuItem(value: 60, child: Text('Last 60 days')),
                            DropdownMenuItem(value: 90, child: Text('Last 90 days')),
                          ],
                          onChanged: (value) {
                            if (value != null) setState(() => _days = value);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  analysisAsync.when(
                    data: (data) => _AnalysisSummary(data: data),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Text('Error: $err'),
                  ),
                  const SizedBox(height: 16),
                  Text('Daily Movement', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  seriesAsync.when(
                    data: (rows) => _DailyMovementTable(rows: rows),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Text('Error: $err'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: 'Velocity Ranking',
              subtitle: 'Items ranked by total outbound weight over the selected period (fastest movers first).',
              child: velocityAsync.when(
                data: (rows) => _VelocityTable(rows: rows),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Text('Error: $err'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalysisSummary extends StatelessWidget {
  const _AnalysisSummary({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final trend = data['trend'] as String? ?? 'STABLE';
    final trendColor = switch (trend) {
      'INCREASING' => Colors.red,
      'DECREASING' => Colors.green,
      _ => Colors.blueGrey,
    };
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: [
        _StatTile(label: 'Total Inward (kg)', value: '${data['total_inward'] ?? 0}'),
        _StatTile(label: 'Total Outward (kg)', value: '${data['total_outward'] ?? 0}'),
        _StatTile(label: 'Avg Daily Outflow (kg)', value: '${data['average_daily_outflow'] ?? 0}'),
        _StatTile(label: 'Movement Std. Dev.', value: '${data['movement_variance'] ?? 0}'),
        Chip(
          label: Text('Trend: $trend', style: const TextStyle(color: Colors.white)),
          backgroundColor: trendColor,
        ),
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

class _DailyMovementTable extends StatelessWidget {
  const _DailyMovementTable({required this.rows});

  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const Padding(padding: EdgeInsets.all(16), child: Text('No movement in this period.'));
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Date')),
          DataColumn(label: Text('Inward (kg)')),
          DataColumn(label: Text('Outward (kg)')),
        ],
        rows: rows.map((row) {
          return DataRow(
            cells: [
              DataCell(Text(row['movement_date']?.toString() ?? '-')),
              DataCell(Text((row['inward'] ?? '0').toString())),
              DataCell(Text((row['outward'] ?? '0').toString())),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _VelocityTable extends StatelessWidget {
  const _VelocityTable({required this.rows});

  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const Padding(padding: EdgeInsets.all(16), child: Text('No movement in this period.'));
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Rank')),
          DataColumn(label: Text('Item')),
          DataColumn(label: Text('Total Inward (kg)')),
          DataColumn(label: Text('Total Outward (kg)')),
        ],
        rows: [
          for (var i = 0; i < rows.length; i++)
            DataRow(
              cells: [
                DataCell(Text('${i + 1}')),
                DataCell(Text('${rows[i]['item_code']} — ${rows[i]['item_name']}')),
                DataCell(Text((rows[i]['total_inward'] ?? '0').toString())),
                DataCell(Text((rows[i]['total_outward'] ?? '0').toString())),
              ],
            ),
        ],
      ),
    );
  }
}
