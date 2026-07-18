import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/party_picker_field.dart';
import '../../../shared/widgets/item_line_editor.dart';
import '../../customer/application/customer_controller.dart';
import '../../supplier/application/supplier_controller.dart';
import '../../steel/application/steel_controller.dart';
import '../../accounting/presentation/accounting_controller.dart';
import 'transaction_controller.dart';

String _formatDateYmd(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)}';
}

enum PartyKind { customer, supplier, ledger }

/// What a document's lines represent: full item/qty/rate lines (sale,
/// purchase) or a single amount line (receipt, payment, voucher).
enum LineKind { items, amount }

/// Shared list + filter + create/view/cancel screen for one financial
/// document type. Sales, Purchases, Receipts, Payments, and Vouchers all
/// have the same shape (header + party + lines + posting), so this one
/// widget backs all five thin per-module pages, matching every other
/// screen's dialog/grid style.
class TransactionDocumentPage extends ConsumerStatefulWidget {
  const TransactionDocumentPage({
    super.key,
    required this.endpoint,
    required this.title,
    required this.partyKind,
    required this.lineKind,
    this.showVehicleFields = false,
    this.voucherLines = false,
  });

  final String endpoint;
  final String title;
  final PartyKind partyKind;
  final LineKind lineKind;
  final bool showVehicleFields;
  final bool voucherLines;

  @override
  ConsumerState<TransactionDocumentPage> createState() => _TransactionDocumentPageState();
}

class _TransactionDocumentPageState extends ConsumerState<TransactionDocumentPage> {
  final _searchController = TextEditingController();
  DateTime? _dateFrom;
  DateTime? _dateTo;
  int _page = 1;

  DocumentQuery get _query => DocumentQuery(
    endpoint: widget.endpoint,
    dateFrom: _dateFrom,
    dateTo: _dateTo,
    search: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
    page: _page,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listAsync = ref.watch(documentListProvider(_query));

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SectionCard(
          title: widget.title,
          subtitle: 'Create, filter, view, and cancel ${widget.title.toLowerCase()}.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 260,
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        labelText: 'Search',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onSubmitted: (_) => setState(() => _page = 1),
                    ),
                  ),
                  SizedBox(
                    width: 160,
                    child: _DatePickerField(
                      label: 'From',
                      value: _dateFrom,
                      onChanged: (value) => setState(() {
                        _dateFrom = value;
                        _page = 1;
                      }),
                    ),
                  ),
                  SizedBox(
                    width: 160,
                    child: _DatePickerField(
                      label: 'To',
                      value: _dateTo,
                      onChanged: (value) => setState(() {
                        _dateTo = value;
                        _page = 1;
                      }),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => _openCreateDialog(context),
                    icon: const Icon(Icons.add),
                    label: Text('New ${widget.title}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => setState(() {
                      _searchController.clear();
                      _dateFrom = null;
                      _dateTo = null;
                      _page = 1;
                    }),
                    icon: const Icon(Icons.clear_all),
                    label: const Text('Reset Filters'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              listAsync.when(
                data: (data) {
                  final items = List<Map<String, dynamic>>.from(data['items'] ?? []);
                  final total = data['total'] as int? ?? items.length;
                  final totalPages = data['total_pages'] as int? ?? 1;
                  if (items.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('No records found.')),
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Document No')),
                            DataColumn(label: Text('Date')),
                            DataColumn(label: Text('Party')),
                            DataColumn(label: Text('Amount')),
                            DataColumn(label: Text('Status')),
                            DataColumn(label: Text('Actions')),
                          ],
                          rows: items.map((doc) {
                            final status = doc['status'] as String? ?? 'posted';
                            return DataRow(
                              cells: [
                                DataCell(Text(doc['document_no'] as String? ?? '-')),
                                DataCell(Text(_formatDate(doc['document_date'] as String?))),
                                DataCell(Text(doc['party_name'] as String? ?? '-')),
                                DataCell(Text((doc['total_amount'] ?? '0').toString())),
                                DataCell(Text(status)),
                                DataCell(
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      IconButton(
                                        tooltip: 'View',
                                        onPressed: () => _openDetailDialog(context, doc),
                                        icon: const Icon(Icons.visibility_outlined),
                                      ),
                                      IconButton(
                                        tooltip: 'Cancel',
                                        onPressed: status == 'cancelled'
                                            ? null
                                            : () => _cancel(context, doc['id'] as String),
                                        icon: const Icon(Icons.cancel_outlined),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text('Showing page $_page of ${totalPages == 0 ? 1 : totalPages} · $total records'),
                          const Spacer(),
                          TextButton(
                            onPressed: _page > 1 ? () => setState(() => _page -= 1) : null,
                            child: const Text('Previous'),
                          ),
                          TextButton(
                            onPressed: _page < totalPages ? () => setState(() => _page += 1) : null,
                            child: const Text('Next'),
                          ),
                        ],
                      ),
                    ],
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, stack) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Error: $error', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String? iso) {
    if (iso == null) return '-';
    final parsed = DateTime.tryParse(iso);
    return parsed == null ? iso : _formatDateYmd(parsed);
  }

  Future<void> _cancel(BuildContext context, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Transaction'),
        content: const Text(
          'Cancelling reverses its stock and ledger postings. This cannot be undone. Continue?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Back')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Cancel Transaction')),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ref.read(transactionRepositoryProvider).cancelDocument(widget.endpoint, id);
      ref.invalidate(documentListProvider(_query));
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  Future<void> _openDetailDialog(BuildContext context, Map<String, dynamic> doc) async {
    final lines = List<Map<String, dynamic>>.from(doc['lines'] ?? []);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${widget.title} ${doc['document_no']}'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Date: ${_formatDate(doc['document_date'] as String?)}'),
                Text('Party: ${doc['party_name'] ?? '-'}'),
                if (widget.showVehicleFields) Text('Vehicle: ${doc['vehicle_no'] ?? '-'}'),
                if (widget.showVehicleFields) Text('Driver: ${doc['driver_name'] ?? '-'}'),
                if (doc['reference_no'] != null) Text('Reference: ${doc['reference_no']}'),
                if (doc['description'] != null) Text('Description: ${doc['description']}'),
                Text('Status: ${doc['status']}'),
                const SizedBox(height: 12),
                Text('Lines', style: Theme.of(context).textTheme.titleSmall),
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      '${line['legacy_item_name'] ?? line['description'] ?? '-'} — qty ${line['quantity_kg']} × rate ${line['rate']} = ${line['amount']}',
                    ),
                  ),
                const SizedBox(height: 8),
                Text('Total: ${doc['total_amount']}', style: Theme.of(context).textTheme.titleSmall),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> _openCreateDialog(BuildContext context) async {
    List<PickerOption> partyOptions = [];
    List<PickerOption> itemOptions = [];
    try {
      switch (widget.partyKind) {
        case PartyKind.customer:
          final result = await ref.read(customerRepositoryProvider).listCustomers(size: 100);
          partyOptions = result.items.map((c) => PickerOption(id: c.id, label: c.name)).toList();
        case PartyKind.supplier:
          final result = await ref.read(supplierRepositoryProvider).listSuppliers(size: 100);
          partyOptions = result.items.map((s) => PickerOption(id: s.id, label: s.name)).toList();
        case PartyKind.ledger:
          final result = await ref.read(accountingRepositoryProvider).listAccountLedgers();
          partyOptions = result.map((l) => PickerOption(id: l['id'] as String, label: l['name'] as String)).toList();
      }
      if (widget.lineKind == LineKind.items) {
        final steel = await ref.read(steelRepositoryProvider).listSteel(size: 200);
        itemOptions = steel.items.map((s) => PickerOption(id: s.id, label: '${s.code} — ${s.name}')).toList();
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load form data: $error')));
      }
      return;
    }
    if (!context.mounted) return;

    final payload = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _DocumentFormDialog(
        title: 'New ${widget.title}',
        partyLabel: widget.partyKind == PartyKind.customer
            ? 'Customer'
            : widget.partyKind == PartyKind.supplier
            ? 'Supplier'
            : 'Account',
        partyOptions: partyOptions,
        itemOptions: itemOptions,
        showVehicleFields: widget.showVehicleFields,
        lineKind: widget.lineKind,
        voucherLines: widget.voucherLines,
      ),
    );
    if (payload == null) return;

    try {
      await ref.read(transactionRepositoryProvider).createDocument(widget.endpoint, payload);
      ref.invalidate(documentListProvider(_query));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${widget.title} created.')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }
}

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({required this.label, required this.value, required this.onChanged});

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      readOnly: true,
      controller: TextEditingController(text: value == null ? '' : _formatDateYmd(value!)),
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

class _DocumentFormDialog extends StatefulWidget {
  const _DocumentFormDialog({
    required this.title,
    required this.partyLabel,
    required this.partyOptions,
    required this.itemOptions,
    required this.showVehicleFields,
    required this.lineKind,
    required this.voucherLines,
  });

  final String title;
  final String partyLabel;
  final List<PickerOption> partyOptions;
  final List<PickerOption> itemOptions;
  final bool showVehicleFields;
  final LineKind lineKind;
  final bool voucherLines;

  @override
  State<_DocumentFormDialog> createState() => _DocumentFormDialogState();
}

class _DocumentFormDialogState extends State<_DocumentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _vehicleController = TextEditingController();
  final _driverController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _amountLines = <TextEditingController>[TextEditingController(), TextEditingController()];
  DateTime _date = DateTime.now();
  PickerOption? _party;
  final _itemLineKey = GlobalKey<ItemLineEditorState>();

  @override
  void dispose() {
    _vehicleController.dispose();
    _driverController.dispose();
    _descriptionController.dispose();
    _amountController.dispose();
    for (final c in _amountLines) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 640,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        readOnly: true,
                        controller: TextEditingController(text: _formatDateYmd(_date)),
                        decoration: const InputDecoration(labelText: 'Date', suffixIcon: Icon(Icons.calendar_today, size: 18)),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _date,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => _date = picked);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PartyPickerField(
                        label: widget.partyLabel,
                        options: widget.partyOptions,
                        onSelected: (option) => setState(() => _party = option),
                        validator: (value) => value == null ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                if (widget.showVehicleFields) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _vehicleController,
                          decoration: const InputDecoration(labelText: 'Vehicle No'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _driverController,
                          decoration: const InputDecoration(labelText: 'Driver Name'),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                if (widget.lineKind == LineKind.items)
                  ItemLineEditor(key: _itemLineKey, itemOptions: widget.itemOptions, onChanged: (_) {})
                else if (widget.voucherLines)
                  _buildVoucherLines()
                else
                  TextField(
                    controller: _amountController,
                    decoration: const InputDecoration(labelText: 'Amount'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: _submit, child: const Text('Create')),
      ],
    );
  }

  Widget _buildVoucherLines() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Journal Lines (odd = debit, even = credit)', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        for (var i = 0; i < _amountLines.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 70,
                  child: Text(i.isEven ? 'Debit' : 'Credit'),
                ),
                Expanded(
                  child: TextField(
                    controller: _amountLines[i],
                    decoration: const InputDecoration(labelText: 'Amount'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textAlign: TextAlign.right,
                  ),
                ),
                IconButton(
                  onPressed: _amountLines.length > 2
                      ? () => setState(() {
                          final removed = _amountLines.removeAt(i);
                          removed.dispose();
                        })
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ],
            ),
          ),
        TextButton.icon(
          onPressed: () => setState(() => _amountLines.add(TextEditingController())),
          icon: const Icon(Icons.add),
          label: const Text('Add line'),
        ),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate() || _party == null) {
      setState(() {});
      return;
    }

    List<Map<String, dynamic>> lines;
    if (widget.lineKind == LineKind.items) {
      final drafts = _itemLineKey.currentState?.lines ?? [];
      if (drafts.any((d) => d.item == null || d.quantity <= 0)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Every line needs an item and a weight greater than zero.')),
        );
        return;
      }
      lines = [
        for (var i = 0; i < drafts.length; i++)
          {
            'line_no': i + 1,
            'steel_item_id': drafts[i].item!.id,
            'quantity_kg': drafts[i].quantity,
            'rate': drafts[i].rate,
            'amount': drafts[i].amount,
          },
      ];
    } else if (widget.voucherLines) {
      lines = [
        for (var i = 0; i < _amountLines.length; i++)
          {
            'line_no': i + 1,
            'description': i.isEven ? 'Debit' : 'Credit',
            'quantity_kg': 0,
            'rate': 0,
            'amount': double.tryParse(_amountLines[i].text.trim()) ?? 0,
          },
      ];
      if (lines.any((line) => (line['amount'] as double) <= 0)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Every journal line needs an amount greater than zero.')),
        );
        return;
      }
    } else {
      final amount = double.tryParse(_amountController.text.trim()) ?? 0;
      if (amount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Amount must be greater than zero.')),
        );
        return;
      }
      lines = [
        {
          'line_no': 1,
          'description': _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
          'quantity_kg': 0,
          'rate': 0,
          'amount': amount,
        },
      ];
    }

    final payload = <String, dynamic>{
      'document_date': _date.toUtc().toIso8601String(),
      'party_name': _party!.label,
      'description': _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
      if (widget.showVehicleFields && _vehicleController.text.trim().isNotEmpty) 'vehicle_no': _vehicleController.text.trim(),
      if (widget.showVehicleFields && _driverController.text.trim().isNotEmpty) 'driver_name': _driverController.text.trim(),
      'lines': lines,
    };

    switch (widget.partyLabel) {
      case 'Customer':
        payload['customer_id'] = _party!.id;
      case 'Supplier':
        payload['supplier_id'] = _party!.id;
      default:
        payload['account_ledger_id'] = _party!.id;
    }

    Navigator.of(context).pop(payload);
  }
}
