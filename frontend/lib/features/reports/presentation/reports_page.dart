import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/party_picker_field.dart';
import '../../../shared/services/export_service.dart';
import '../../customer/application/customer_controller.dart';
import '../../supplier/application/supplier_controller.dart';
import '../../steel/application/steel_controller.dart';
import 'reports_controller.dart';

String _fmtDate(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)}';
}

enum _ReportKind { saleRegister, purchaseRegister, transactions, stock }

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  _ReportKind _kind = _ReportKind.saleRegister;
  DateTime? _dateFrom;
  DateTime? _dateTo;
  PickerOption? _party;
  PickerOption? _item;
  final _vehicleController = TextEditingController();
  final _searchController = TextEditingController();
  String _groupBy = 'none';
  String _documentType = 'all';
  String _stockFilter = 'all';

  List<PickerOption> _partyOptions = [];
  List<PickerOption> _itemOptions = [];
  bool _loadingOptions = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadOptions());
  }

  @override
  void dispose() {
    _vehicleController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    try {
      final steel = await ref.read(steelRepositoryProvider).listSteel(size: 200);
      _itemOptions = steel.items.map((s) => PickerOption(id: s.id, label: '${s.code} — ${s.name}')).toList();
      await _loadPartyOptions();
    } catch (_) {
      // Filters that depend on these lists just stay empty; report still loads unfiltered.
    }
    if (mounted) setState(() => _loadingOptions = false);
  }

  Future<void> _loadPartyOptions() async {
    if (_kind == _ReportKind.purchaseRegister) {
      final result = await ref.read(supplierRepositoryProvider).listSuppliers(size: 200);
      _partyOptions = result.items.map((s) => PickerOption(id: s.id, label: s.name)).toList();
    } else {
      final result = await ref.read(customerRepositoryProvider).listCustomers(size: 200);
      _partyOptions = result.items.map((c) => PickerOption(id: c.id, label: c.name)).toList();
    }
  }

  void _switchKind(_ReportKind kind) {
    setState(() {
      _kind = kind;
      _party = null;
      _item = null;
      _groupBy = 'none';
    });
    if (kind == _ReportKind.saleRegister || kind == _ReportKind.purchaseRegister) {
      _loadPartyOptions().then((_) => mounted ? setState(() {}) : null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: SectionCard(
        title: 'Reports',
        subtitle: 'Sale and purchase registers, cross-type transaction search, and stock health reports.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildReportSelector(),
            const SizedBox(height: 16),
            if (_loadingOptions)
              const LinearProgressIndicator()
            else
              _buildFilters(),
            const SizedBox(height: 16),
            _buildBody(context),
          ],
        ),
      ),
    );
  }

  Widget _buildReportSelector() {
    return SizedBox(
      width: 260,
      child: DropdownButtonFormField<_ReportKind>(
        initialValue: _kind,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Report'),
        items: const [
          DropdownMenuItem(value: _ReportKind.saleRegister, child: Text('Sale Register')),
          DropdownMenuItem(value: _ReportKind.purchaseRegister, child: Text('Purchase Register')),
          DropdownMenuItem(value: _ReportKind.transactions, child: Text('Transaction Report')),
          DropdownMenuItem(value: _ReportKind.stock, child: Text('Stock Report')),
        ],
        onChanged: (value) {
          if (value != null) _switchKind(value);
        },
      ),
    );
  }

  Widget _buildFilters() {
    if (_kind == _ReportKind.stock) {
      return SizedBox(
        width: 220,
        child: DropdownButtonFormField<String>(
          initialValue: _stockFilter,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Filter'),
          items: const [
            DropdownMenuItem(value: 'all', child: Text('All Items')),
            DropdownMenuItem(value: 'low', child: Text('Low Stock')),
            DropdownMenuItem(value: 'zero', child: Text('Zero Stock')),
            DropdownMenuItem(value: 'negative', child: Text('Negative Stock')),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _stockFilter = value);
          },
        ),
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(width: 160, child: _DateField(label: 'From', value: _dateFrom, onChanged: (v) => setState(() => _dateFrom = v))),
        SizedBox(width: 160, child: _DateField(label: 'To', value: _dateTo, onChanged: (v) => setState(() => _dateTo = v))),
        if (_kind == _ReportKind.saleRegister || _kind == _ReportKind.purchaseRegister) ...[
          SizedBox(
            width: 220,
            child: PartyPickerField(
              label: _kind == _ReportKind.purchaseRegister ? 'Supplier' : 'Customer',
              options: _partyOptions,
              initialOption: _party,
              onSelected: (option) => setState(() => _party = option),
            ),
          ),
          SizedBox(
            width: 220,
            child: PartyPickerField(
              label: 'Steel item',
              options: _itemOptions,
              initialOption: _item,
              onSelected: (option) => setState(() => _item = option),
            ),
          ),
          SizedBox(
            width: 160,
            child: TextField(
              controller: _vehicleController,
              decoration: const InputDecoration(labelText: 'Vehicle No'),
              onSubmitted: (_) => setState(() {}),
            ),
          ),
          SizedBox(
            width: 180,
            child: DropdownButtonFormField<String>(
              initialValue: _groupBy,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Group By'),
              items: const [
                DropdownMenuItem(value: 'none', child: Text('None (list)')),
                DropdownMenuItem(value: 'day', child: Text('Day')),
                DropdownMenuItem(value: 'month', child: Text('Month')),
                DropdownMenuItem(value: 'party', child: Text('Party')),
                DropdownMenuItem(value: 'item', child: Text('Item')),
                DropdownMenuItem(value: 'vehicle', child: Text('Vehicle')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _groupBy = value);
              },
            ),
          ),
        ],
        if (_kind == _ReportKind.transactions) ...[
          SizedBox(
            width: 220,
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(labelText: 'Search (document no / party)', prefixIcon: Icon(Icons.search)),
              onSubmitted: (_) => setState(() {}),
            ),
          ),
          SizedBox(
            width: 180,
            child: DropdownButtonFormField<String>(
              initialValue: _documentType,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Type'),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All Types')),
                DropdownMenuItem(value: 'sale', child: Text('Sale')),
                DropdownMenuItem(value: 'purchase', child: Text('Purchase')),
                DropdownMenuItem(value: 'receipt', child: Text('Receipt')),
                DropdownMenuItem(value: 'payment', child: Text('Payment')),
                DropdownMenuItem(value: 'voucher', child: Text('Voucher')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _documentType = value);
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    switch (_kind) {
      case _ReportKind.saleRegister:
        return _buildRegister(context, isSale: true);
      case _ReportKind.purchaseRegister:
        return _buildRegister(context, isSale: false);
      case _ReportKind.transactions:
        return _buildTransactionReport(context);
      case _ReportKind.stock:
        return _buildStockReport(context);
    }
  }

  Widget _buildRegister(BuildContext context, {required bool isSale}) {
    final query = RegisterQuery(
      dateFrom: _dateFrom,
      dateTo: _dateTo,
      partyId: _party?.id,
      steelItemId: _item?.id,
      vehicleNo: _vehicleController.text.trim().isEmpty ? null : _vehicleController.text.trim(),
      groupBy: _groupBy,
    );
    final async = ref.watch(isSale ? saleRegisterProvider(query) : purchaseRegisterProvider(query));

    return async.when(
      data: (data) {
        final rows = data['rows'] as List<dynamic>?;
        final groups = data['groups'] as List<dynamic>?;
        final title = isSale ? 'Sale Register' : 'Purchase Register';

        if (groups != null) {
          final columns = ['Group', 'Documents', 'Total Weight (kg)', 'Total Amount', 'Avg Rate'];
          final tableRows = groups
              .map(
                (g) => [
                  g['group_key'].toString(),
                  g['document_count'].toString(),
                  g['total_quantity'].toString(),
                  g['total_amount'].toString(),
                  g['average_rate'].toString(),
                ],
              )
              .toList();
          return _ReportTable(
            title: title,
            columns: columns,
            rows: tableRows,
            totalLabel: 'Total: ${data['total_quantity']} kg, ${data['total_amount']}',
          );
        }

        final flatRows = rows ?? [];
        final columns = ['Doc No', 'Date', 'Party', 'Item', 'Weight (kg)', 'Rate', 'Amount', 'Vehicle'];
        final tableRows = flatRows
            .map<List<String>>(
              (r) => [
                r['document_no'].toString(),
                (r['date'] as String? ?? '').split('T').first,
                (r['party_name'] ?? '-').toString(),
                (r['item_name'] ?? '-').toString(),
                r['quantity_kg'].toString(),
                r['rate'].toString(),
                r['amount'].toString(),
                (r['vehicle_no'] ?? '-').toString(),
              ],
            )
            .toList();
        return _ReportTable(
          title: title,
          columns: columns,
          rows: tableRows,
          totalLabel: 'Total: ${data['total_quantity']} kg, ${data['total_amount']}',
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Text('Error: $err', style: TextStyle(color: Theme.of(context).colorScheme.error)),
    );
  }

  Widget _buildTransactionReport(BuildContext context) {
    final query = TransactionReportQuery(
      dateFrom: _dateFrom,
      dateTo: _dateTo,
      search: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
      steelItemId: _item?.id,
      documentType: _documentType == 'all' ? null : _documentType,
      vehicleNo: _vehicleController.text.trim().isEmpty ? null : _vehicleController.text.trim(),
    );
    final async = ref.watch(transactionReportProvider(query));

    return async.when(
      data: (rows) {
        final columns = ['Type', 'Doc No', 'Date', 'Party', 'Vehicle', 'Weight (kg)', 'Amount', 'Status'];
        final tableRows = rows
            .map(
              (r) => [
                r['document_type'].toString(),
                r['document_no'].toString(),
                (r['date'] as String? ?? '').split('T').first,
                (r['party_name'] ?? '-').toString(),
                (r['vehicle_no'] ?? '-').toString(),
                r['quantity_kg'].toString(),
                r['amount'].toString(),
                r['status'].toString(),
              ],
            )
            .toList();
        return _ReportTable(title: 'Transaction Report', columns: columns, rows: tableRows);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Text('Error: $err', style: TextStyle(color: Theme.of(context).colorScheme.error)),
    );
  }

  Widget _buildStockReport(BuildContext context) {
    final async = ref.watch(stockReportProvider(_stockFilter));
    return async.when(
      data: (rows) {
        final columns = ['Code', 'Item', 'Current Qty (kg)', 'Reorder Level', 'Status'];
        final tableRows = rows
            .map(
              (r) => [
                r['item_code'].toString(),
                r['item_name'].toString(),
                r['current_qty'].toString(),
                r['reorder_level'].toString(),
                r['status'].toString(),
              ],
            )
            .toList();
        return _ReportTable(title: 'Stock Report', columns: columns, rows: tableRows);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Text('Error: $err', style: TextStyle(color: Theme.of(context).colorScheme.error)),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.value, required this.onChanged});

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      readOnly: true,
      controller: TextEditingController(text: value == null ? '' : _fmtDate(value!)),
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: value != null
            ? IconButton(icon: const Icon(Icons.clear), onPressed: () => onChanged(null))
            : const Icon(Icons.calendar_today, size: 18),
      ),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        onChanged(picked);
      },
    );
  }
}

class _ReportTable extends StatelessWidget {
  const _ReportTable({required this.title, required this.columns, required this.rows, this.totalLabel});

  final String title;
  final List<String> columns;
  final List<List<String>> rows;
  final String? totalLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('$title (${rows.length})', style: Theme.of(context).textTheme.titleSmall),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: rows.isEmpty ? null : () => ExportService.printOrExportPdf(title: title, columns: columns, rows: rows),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('PDF / Print'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: rows.isEmpty
                  ? null
                  : () async {
                      try {
                        await ExportService.exportToExcel(title: title, columns: columns, rows: rows);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Excel file saved.')));
                        }
                      } catch (error) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
                        }
                      }
                    },
              icon: const Icon(Icons.table_view_outlined),
              label: const Text('Excel'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (rows.isEmpty)
          const Padding(padding: EdgeInsets.all(16), child: Text('No records found for the selected filters.'))
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: columns.map((c) => DataColumn(label: Text(c))).toList(),
              rows: rows.map((row) => DataRow(cells: row.map((cell) => DataCell(Text(cell))).toList())).toList(),
            ),
          ),
        if (totalLabel != null) ...[
          const SizedBox(height: 8),
          Text(totalLabel!, style: Theme.of(context).textTheme.titleSmall),
        ],
      ],
    );
  }
}
