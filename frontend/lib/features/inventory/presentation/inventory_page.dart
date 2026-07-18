import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/party_picker_field.dart';
import '../../steel/application/steel_controller.dart';
import 'inventory_controller.dart';
import 'stock_analysis_page.dart';

class InventoryPage extends ConsumerWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentStockAsync = ref.watch(currentStockProvider);
    final agingAsync = ref.watch(stockAgingProvider);
    final stockHistoryAsync = ref.watch(stockHistoryProvider(null));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionCard(
            title: 'Inventory Dashboard',
            subtitle: 'Current stock by item, aging summary, and recent movements.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _openAdjustmentDialog(context, ref),
                      icon: const Icon(Icons.tune),
                      label: const Text('Stock Adjustment'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openPhysicalCountDialog(context, ref),
                      icon: const Icon(Icons.fact_check_outlined),
                      label: const Text('Physical Count'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const StockAnalysisPage()),
                      ),
                      icon: const Icon(Icons.query_stats),
                      label: const Text('Stock Analysis'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Current Stock', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                currentStockAsync.when(
                  data: (items) => _CurrentStockTable(items: items),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Text('Error: $err'),
                ),
                const SizedBox(height: 20),
                Text('Stock Aging Summary', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                agingAsync.when(
                  data: (items) => _AgingSummary(items: items),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Text('Error: $err'),
                ),
                const SizedBox(height: 20),
                Text('Recent Movements', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                stockHistoryAsync.when(
                  data: (history) => _MovementTable(rows: history.take(10).toList()),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Text('Error: $err'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<List<PickerOption>> _loadItemOptions(WidgetRef ref) async {
    final steel = await ref.read(steelRepositoryProvider).listSteel(size: 200);
    return steel.items.map((s) => PickerOption(id: s.id, label: '${s.code} — ${s.name}')).toList();
  }

  Future<void> _openAdjustmentDialog(BuildContext context, WidgetRef ref) async {
    List<PickerOption> itemOptions;
    try {
      itemOptions = await _loadItemOptions(ref);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load steel items: $error')));
      }
      return;
    }
    if (!context.mounted) return;

    final payload = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _StockAdjustmentDialog(itemOptions: itemOptions),
    );
    if (payload == null) return;

    try {
      await ref.read(inventoryRepositoryProvider).createStockAdjustment(payload);
      ref.invalidate(stockSummaryProvider);
      ref.invalidate(stockHistoryProvider);
      ref.invalidate(stockAdjustmentHistoryProvider);
      ref.invalidate(currentStockProvider);
      ref.invalidate(stockAgingProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Stock adjustment recorded.')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  Future<void> _openPhysicalCountDialog(BuildContext context, WidgetRef ref) async {
    List<PickerOption> itemOptions;
    try {
      itemOptions = await _loadItemOptions(ref);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load steel items: $error')));
      }
      return;
    }
    if (!context.mounted) return;

    final payload = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _PhysicalCountDialog(itemOptions: itemOptions),
    );
    if (payload == null) return;

    try {
      final result = await ref.read(inventoryRepositoryProvider).submitPhysicalCount(payload);
      ref.invalidate(stockSummaryProvider);
      ref.invalidate(stockHistoryProvider);
      ref.invalidate(stockAdjustmentHistoryProvider);
      ref.invalidate(currentStockProvider);
      ref.invalidate(stockAgingProvider);
      if (context.mounted) {
        final message = result['document_id'] == null
            ? 'Physical count matched system stock — no adjustment needed.'
            : 'Physical count reconciled. Adjustment ${result['document_no']} posted.';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }
}

class _CurrentStockTable extends StatelessWidget {
  const _CurrentStockTable({required this.items});

  final List<Map<String, dynamic>> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Padding(padding: EdgeInsets.all(16), child: Text('No active steel items.'));
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Code')),
          DataColumn(label: Text('Item')),
          DataColumn(label: Text('Current Qty (kg)')),
          DataColumn(label: Text('Reorder Level')),
          DataColumn(label: Text('Status')),
        ],
        rows: items.map((item) {
          final status = item['status'] as String? ?? 'HEALTHY';
          return DataRow(
            cells: [
              DataCell(Text(item['item_code'] as String? ?? '-')),
              DataCell(Text(item['item_name'] as String? ?? '-')),
              DataCell(Text((item['current_qty'] ?? '0').toString())),
              DataCell(Text((item['reorder_level'] ?? '0').toString())),
              DataCell(_StatusChip(status: status)),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final Color color = switch (status) {
      'CRITICAL' => Colors.red,
      'LOW' => Colors.orange,
      _ => Colors.green,
    };
    return Chip(
      label: Text(status, style: const TextStyle(color: Colors.white, fontSize: 12)),
      backgroundColor: color,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
    );
  }
}

class _AgingSummary extends StatelessWidget {
  const _AgingSummary({required this.items});

  final List<Map<String, dynamic>> items;

  @override
  Widget build(BuildContext context) {
    final categories = ['FRESH', 'ACTIVE', 'AGED', 'STALE', 'NO_MOVEMENT'];
    final counts = {
      for (final category in categories)
        category: items.where((item) => item['aging_category'] == category).length,
    };
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: categories.map((category) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text('${counts[category]}', style: Theme.of(context).textTheme.titleMedium),
              Text(category, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _MovementTable extends StatelessWidget {
  const _MovementTable({required this.rows});

  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const Padding(padding: EdgeInsets.all(16), child: Text('No records found.'));
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Date')),
          DataColumn(label: Text('Item')),
          DataColumn(label: Text('Direction')),
          DataColumn(label: Text('Weight (kg)')),
          DataColumn(label: Text('Reference')),
        ],
        rows: rows.map((row) {
          return DataRow(
            cells: [
              DataCell(Text((row['transaction_date'] as String? ?? '-').split('T').first)),
              DataCell(Text(row['legacy_item_name'] as String? ?? '-')),
              DataCell(Text(row['direction'] as String? ?? '-')),
              DataCell(Text((row['quantity_kg'] ?? '0').toString())),
              DataCell(Text(row['description'] as String? ?? row['document_no'] as String? ?? '-')),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _StockAdjustmentDialog extends StatefulWidget {
  const _StockAdjustmentDialog({required this.itemOptions});

  final List<PickerOption> itemOptions;

  @override
  State<_StockAdjustmentDialog> createState() => _StockAdjustmentDialogState();
}

class _StockAdjustmentDialogState extends State<_StockAdjustmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _reasonController = TextEditingController();
  PickerOption? _item;
  String _direction = 'in';

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Stock Adjustment'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PartyPickerField(
                  label: 'Steel item',
                  options: widget.itemOptions,
                  onSelected: (option) => setState(() => _item = option),
                  validator: (value) => value == null ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'in', label: Text('Increase (In)')),
                    ButtonSegment(value: 'out', label: Text('Decrease (Out)')),
                  ],
                  selected: {_direction},
                  onSelectionChanged: (value) => setState(() => _direction = value.first),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _quantityController,
                  decoration: const InputDecoration(labelText: 'Weight (kg)'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    final parsed = double.tryParse(value?.trim() ?? '');
                    if (parsed == null || parsed <= 0) return 'Enter a weight greater than zero.';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _reasonController,
                  decoration: const InputDecoration(labelText: 'Reason'),
                  maxLines: 2,
                  validator: (value) => (value == null || value.trim().isEmpty) ? 'Reason is required.' : null,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate() || _item == null) {
      setState(() {});
      return;
    }
    Navigator.of(context).pop({
      'document_date': DateTime.now().toUtc().toIso8601String(),
      'reason': _reasonController.text.trim(),
      'lines': [
        {
          'steel_item_id': _item!.id,
          'quantity_kg': double.parse(_quantityController.text.trim()),
          'direction': _direction,
        },
      ],
    });
  }
}

class _PhysicalCountLine {
  _PhysicalCountLine()
    : physicalQtyController = TextEditingController(),
      reasonController = TextEditingController();

  PickerOption? item;
  final TextEditingController physicalQtyController;
  final TextEditingController reasonController;

  void dispose() {
    physicalQtyController.dispose();
    reasonController.dispose();
  }
}

class _PhysicalCountDialog extends StatefulWidget {
  const _PhysicalCountDialog({required this.itemOptions});

  final List<PickerOption> itemOptions;

  @override
  State<_PhysicalCountDialog> createState() => _PhysicalCountDialogState();
}

class _PhysicalCountDialogState extends State<_PhysicalCountDialog> {
  final List<_PhysicalCountLine> _lines = [_PhysicalCountLine()];

  @override
  void dispose() {
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Physical Count'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter the physically counted weight per item. A stock adjustment is posted automatically for any variance.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < _lines.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: PartyPickerField(
                          label: 'Steel item',
                          options: widget.itemOptions,
                          initialOption: _lines[i].item,
                          onSelected: (option) => setState(() => _lines[i].item = option),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _lines[i].physicalQtyController,
                          decoration: const InputDecoration(labelText: 'Physical qty (kg)'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _lines[i].reasonController,
                          decoration: const InputDecoration(labelText: 'Reason (if variance)'),
                        ),
                      ),
                      IconButton(
                        onPressed: _lines.length > 1
                            ? () => setState(() {
                                _lines[i].dispose();
                                _lines.removeAt(i);
                              })
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                    ],
                  ),
                ),
              TextButton.icon(
                onPressed: () => setState(() => _lines.add(_PhysicalCountLine())),
                icon: const Icon(Icons.add),
                label: const Text('Add line'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: _submit, child: const Text('Submit Count')),
      ],
    );
  }

  void _submit() {
    final validLines = _lines.where((line) => line.item != null).toList();
    if (validLines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one item to count.')),
      );
      return;
    }
    Navigator.of(context).pop({
      'count_date': DateTime.now().toUtc().toIso8601String(),
      'items': [
        for (final line in validLines)
          {
            'steel_item_id': line.item!.id,
            'physical_qty': double.tryParse(line.physicalQtyController.text.trim()) ?? 0,
            if (line.reasonController.text.trim().isNotEmpty) 'reason_variance': line.reasonController.text.trim(),
          },
      ],
    });
  }
}
