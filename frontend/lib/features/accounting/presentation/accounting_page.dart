import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/party_picker_field.dart';
import 'accounting_controller.dart';

String _fmtDate(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)}';
}

class AccountingPage extends StatelessWidget {
  const AccountingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const Material(
            color: Colors.transparent,
            child: TabBar(
              tabs: [
                Tab(text: 'Account Ledgers'),
                Tab(text: 'Reports'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [
                _AccountLedgersTab(),
                _ReportsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountLedgersTab extends ConsumerStatefulWidget {
  const _AccountLedgersTab();

  @override
  ConsumerState<_AccountLedgersTab> createState() => _AccountLedgersTabState();
}

class _AccountLedgersTabState extends ConsumerState<_AccountLedgersTab> {
  final _searchController = TextEditingController();
  String? _search;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ledgersAsync = ref.watch(accountLedgersListProvider(_search));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: SectionCard(
        title: 'Account Ledgers',
        subtitle: 'Customer, supplier, and general accounts. Sub-accounts roll up to a parent account.',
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
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(labelText: 'Search accounts', prefixIcon: Icon(Icons.search)),
                    onSubmitted: (value) => setState(() => _search = value.trim().isEmpty ? null : value.trim()),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _openFormDialog(context, ref),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Account'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ledgersAsync.when(
              data: (ledgers) => _AccountLedgersTable(
                ledgers: ledgers,
                onEdit: (ledger) => _openFormDialog(context, ref, initial: ledger, allLedgers: ledgers),
                onDeactivate: (ledger) => _deactivate(context, ref, ledger),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text('Error: $err', style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deactivate(BuildContext context, WidgetRef ref, Map<String, dynamic> ledger) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deactivate Account'),
        content: Text('Deactivate ${ledger['name']}? Historical ledger entries are preserved.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Deactivate')),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ref.read(accountingRepositoryProvider).deleteAccountLedger(ledger['id'] as String);
      ref.invalidate(accountLedgersListProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  Future<void> _openFormDialog(
    BuildContext context,
    WidgetRef ref, {
    Map<String, dynamic>? initial,
    List<Map<String, dynamic>>? allLedgers,
  }) async {
    List<Map<String, dynamic>> ledgers = allLedgers ?? [];
    if (ledgers.isEmpty) {
      try {
        ledgers = await ref.read(accountingRepositoryProvider).listAccountLedgers();
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load accounts: $error')));
        }
        return;
      }
    }
    if (!context.mounted) return;

    final parentOptions = ledgers
        .where((ledger) => initial == null || ledger['id'] != initial['id'])
        .map((ledger) => PickerOption(id: ledger['id'] as String, label: ledger['name'] as String))
        .toList();

    final payload = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _AccountLedgerFormDialog(initial: initial, parentOptions: parentOptions),
    );
    if (payload == null) return;

    try {
      if (initial == null) {
        await ref.read(accountingRepositoryProvider).createAccountLedger(payload);
      } else {
        await ref.read(accountingRepositoryProvider).updateAccountLedger(initial['id'] as String, payload);
      }
      ref.invalidate(accountLedgersListProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }
}

class _AccountLedgersTable extends StatelessWidget {
  const _AccountLedgersTable({required this.ledgers, required this.onEdit, required this.onDeactivate});

  final List<Map<String, dynamic>> ledgers;
  final ValueChanged<Map<String, dynamic>> onEdit;
  final ValueChanged<Map<String, dynamic>> onDeactivate;

  @override
  Widget build(BuildContext context) {
    if (ledgers.isEmpty) {
      return const Padding(padding: EdgeInsets.all(24), child: Text('No accounts found.'));
    }
    final byId = {for (final ledger in ledgers) ledger['id'] as String: ledger};
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Name')),
          DataColumn(label: Text('Category')),
          DataColumn(label: Text('Parent Account')),
          DataColumn(label: Text('Opening Balance')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Actions')),
        ],
        rows: ledgers.map((ledger) {
          final parentId = ledger['parent_account_id'] as String?;
          final parentName = parentId != null ? ((byId[parentId]?['name'] as String?) ?? '-') : '-';
          final isActive = ledger['is_active'] as bool? ?? true;
          return DataRow(
            cells: [
              DataCell(Text(ledger['name'] as String? ?? '-')),
              DataCell(Text(ledger['category'] as String? ?? '-')),
              DataCell(Text(parentName)),
              DataCell(Text((ledger['opening_balance'] ?? '0').toString())),
              DataCell(Text(isActive ? 'Active' : 'Inactive')),
              DataCell(
                Wrap(
                  spacing: 8,
                  children: [
                    IconButton(
                      tooltip: 'Edit',
                      onPressed: () => onEdit(ledger),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Deactivate',
                      onPressed: isActive ? () => onDeactivate(ledger) : null,
                      icon: const Icon(Icons.block_outlined),
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _AccountLedgerFormDialog extends StatefulWidget {
  const _AccountLedgerFormDialog({required this.initial, required this.parentOptions});

  final Map<String, dynamic>? initial;
  final List<PickerOption> parentOptions;

  @override
  State<_AccountLedgerFormDialog> createState() => _AccountLedgerFormDialogState();
}

class _AccountLedgerFormDialogState extends State<_AccountLedgerFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late final TextEditingController _openingBalanceController;
  PickerOption? _parent;
  late bool _isActive;
  late bool _openingBalanceLocked;

  @override
  void initState() {
    super.initState();
    final item = widget.initial;
    _nameController = TextEditingController(text: item?['name'] as String? ?? '');
    _categoryController = TextEditingController(text: item?['category'] as String? ?? '');
    _addressController = TextEditingController(text: item?['address'] as String? ?? '');
    _phoneController = TextEditingController(text: item?['phone'] as String? ?? '');
    final openingBalance = double.tryParse('${item?['opening_balance'] ?? 0}') ?? 0;
    _openingBalanceController = TextEditingController(text: openingBalance == 0 ? '' : openingBalance.toString());
    _openingBalanceLocked = openingBalance != 0;
    final parentId = item?['parent_account_id'] as String?;
    if (parentId != null) {
      _parent = widget.parentOptions.where((option) => option.id == parentId).firstOrNull;
    }
    _isActive = item?['is_active'] as bool? ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _openingBalanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? 'Add Account' : 'Edit Account'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    helperText: 'e.g. customer, supplier, employee, old_account, other',
                  ),
                ),
                const SizedBox(height: 12),
                PartyPickerField(
                  label: 'Parent account (for sub-accounts)',
                  options: widget.parentOptions,
                  initialOption: _parent,
                  onSelected: (option) => setState(() => _parent = option),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Address'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _openingBalanceController,
                  enabled: !_openingBalanceLocked,
                  decoration: InputDecoration(
                    labelText: 'Opening Balance',
                    helperText: _openingBalanceLocked
                        ? 'Already set — cannot be changed once posted.'
                        : 'Can only be entered once.',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  value: _isActive,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Active'),
                  onChanged: (value) => setState(() => _isActive = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: _submit, child: Text(widget.initial == null ? 'Create' : 'Save')),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop({
      'name': _nameController.text.trim(),
      'category': _categoryController.text.trim().isEmpty ? null : _categoryController.text.trim(),
      'parent_account_id': _parent?.id,
      'address': _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      'phone': _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      'opening_balance': double.tryParse(_openingBalanceController.text.trim()) ?? 0,
      'is_active': _isActive,
    });
  }
}

enum _ReportType { trialBalance, receivables, payables, cashBook, bankBook, creditBook, ledgerStatement }

class _ReportsTab extends ConsumerStatefulWidget {
  const _ReportsTab();

  @override
  ConsumerState<_ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends ConsumerState<_ReportsTab> {
  _ReportType _selected = _ReportType.trialBalance;
  DateTime? _dateFrom;
  DateTime? _dateTo;
  PickerOption? _statementAccount;
  List<PickerOption> _accountOptions = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAccounts());
  }

  Future<void> _loadAccounts() async {
    try {
      final ledgers = await ref.read(accountingRepositoryProvider).listAccountLedgers();
      setState(() {
        _accountOptions = ledgers.map((l) => PickerOption(id: l['id'] as String, label: l['name'] as String)).toList();
      });
    } catch (_) {
      // Ledger statement picker just stays empty; other reports are unaffected.
    }
  }

  bool get _usesDateRange => {
    _ReportType.cashBook,
    _ReportType.bankBook,
    _ReportType.creditBook,
    _ReportType.ledgerStatement,
  }.contains(_selected);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: SectionCard(
        title: 'Accounting Reports',
        subtitle: 'Trial balance, ledger statements, cash/bank/credit books, and outstanding balances.',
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
                  child: DropdownButtonFormField<_ReportType>(
                    initialValue: _selected,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Report'),
                    items: const [
                      DropdownMenuItem(value: _ReportType.trialBalance, child: Text('Trial Balance')),
                      DropdownMenuItem(value: _ReportType.receivables, child: Text('Receivables')),
                      DropdownMenuItem(value: _ReportType.payables, child: Text('Payables')),
                      DropdownMenuItem(value: _ReportType.cashBook, child: Text('Cash Book')),
                      DropdownMenuItem(value: _ReportType.bankBook, child: Text('Bank Book')),
                      DropdownMenuItem(value: _ReportType.creditBook, child: Text('Credit Book')),
                      DropdownMenuItem(value: _ReportType.ledgerStatement, child: Text('Ledger Statement')),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _selected = value);
                    },
                  ),
                ),
                if (_selected == _ReportType.ledgerStatement)
                  SizedBox(
                    width: 260,
                    child: PartyPickerField(
                      label: 'Account',
                      options: _accountOptions,
                      onSelected: (option) => setState(() => _statementAccount = option),
                    ),
                  ),
                if (_usesDateRange) ...[
                  SizedBox(
                    width: 160,
                    child: _DateField(label: 'From', value: _dateFrom, onChanged: (v) => setState(() => _dateFrom = v)),
                  ),
                  SizedBox(
                    width: 160,
                    child: _DateField(label: 'To', value: _dateTo, onChanged: (v) => setState(() => _dateTo = v)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            _buildReportBody(context),
          ],
        ),
      ),
    );
  }

  Widget _buildReportBody(BuildContext context) {
    switch (_selected) {
      case _ReportType.trialBalance:
        final async = ref.watch(trialBalanceProvider);
        return async.when(
          data: (rows) => _TrialBalanceTable(rows: rows),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Text('Error: $err'),
        );
      case _ReportType.receivables:
        final async = ref.watch(receivablesProvider);
        return async.when(
          data: (rows) => _OutstandingTable(rows: rows, label: 'Receivable'),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Text('Error: $err'),
        );
      case _ReportType.payables:
        final async = ref.watch(payablesProvider);
        return async.when(
          data: (rows) => _OutstandingTable(rows: rows, label: 'Payable'),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Text('Error: $err'),
        );
      case _ReportType.cashBook:
        final async = ref.watch(cashBookProvider(DateRangeQuery(dateFrom: _dateFrom, dateTo: _dateTo)));
        return async.when(
          data: (rows) => _BookTable(rows: rows),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Text('Error: $err'),
        );
      case _ReportType.bankBook:
        final async = ref.watch(bankBookProvider(DateRangeQuery(dateFrom: _dateFrom, dateTo: _dateTo)));
        return async.when(
          data: (rows) => _BookTable(rows: rows),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Text('Error: $err'),
        );
      case _ReportType.creditBook:
        final async = ref.watch(creditBookProvider(DateRangeQuery(dateFrom: _dateFrom, dateTo: _dateTo)));
        return async.when(
          data: (rows) => _BookTable(rows: rows),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Text('Error: $err'),
        );
      case _ReportType.ledgerStatement:
        if (_statementAccount == null) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Select an account to view its statement.'),
          );
        }
        final async = ref.watch(
          ledgerStatementProvider(
            LedgerStatementQuery(accountId: _statementAccount!.id, dateFrom: _dateFrom, dateTo: _dateTo),
          ),
        );
        return async.when(
          data: (statement) => _LedgerStatementView(statement: statement),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Text('Error: $err'),
        );
    }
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

class _TrialBalanceTable extends StatelessWidget {
  const _TrialBalanceTable({required this.rows});

  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const Padding(padding: EdgeInsets.all(16), child: Text('No ledger activity yet.'));
    }
    final totalDebit = rows.fold<double>(0, (sum, r) => sum + (double.tryParse('${r['total_debit']}') ?? 0));
    final totalCredit = rows.fold<double>(0, (sum, r) => sum + (double.tryParse('${r['total_credit']}') ?? 0));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Account')),
              DataColumn(label: Text('Category')),
              DataColumn(label: Text('Debit')),
              DataColumn(label: Text('Credit')),
              DataColumn(label: Text('Balance')),
            ],
            rows: rows.map((row) {
              return DataRow(
                cells: [
                  DataCell(Text(row['account_name'] as String? ?? '-')),
                  DataCell(Text(row['category'] as String? ?? '-')),
                  DataCell(Text((row['total_debit'] ?? '0').toString())),
                  DataCell(Text((row['total_credit'] ?? '0').toString())),
                  DataCell(Text((row['balance'] ?? '0').toString())),
                ],
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Total Debit: ${totalDebit.toStringAsFixed(2)}   Total Credit: ${totalCredit.toStringAsFixed(2)}'
          '${totalDebit == totalCredit ? '  ✓ Balanced' : '  ⚠ Out of balance'}',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
    );
  }
}

class _OutstandingTable extends StatelessWidget {
  const _OutstandingTable({required this.rows, required this.label});

  final List<Map<String, dynamic>> rows;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return Padding(padding: const EdgeInsets.all(16), child: Text('No outstanding $label balances.'));
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: [
          const DataColumn(label: Text('Account')),
          const DataColumn(label: Text('Category')),
          DataColumn(label: Text('$label Balance')),
        ],
        rows: rows.map((row) {
          return DataRow(
            cells: [
              DataCell(Text(row['account_name'] as String? ?? '-')),
              DataCell(Text(row['category'] as String? ?? '-')),
              DataCell(Text((row['balance'] ?? '0').toString())),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _BookTable extends StatelessWidget {
  const _BookTable({required this.rows});

  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const Padding(padding: EdgeInsets.all(16), child: Text('No entries in this period.'));
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Date')),
          DataColumn(label: Text('Account')),
          DataColumn(label: Text('Narration')),
          DataColumn(label: Text('Debit')),
          DataColumn(label: Text('Credit')),
        ],
        rows: rows.map((row) {
          return DataRow(
            cells: [
              DataCell(Text((row['date'] as String? ?? '-').split('T').first)),
              DataCell(Text(row['account_name'] as String? ?? '-')),
              DataCell(Text(row['narration'] as String? ?? '-')),
              DataCell(Text((row['debit'] ?? '0').toString())),
              DataCell(Text((row['credit'] ?? '0').toString())),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _LedgerStatementView extends StatelessWidget {
  const _LedgerStatementView({required this.statement});

  final Map<String, dynamic> statement;

  @override
  Widget build(BuildContext context) {
    final lines = List<Map<String, dynamic>>.from(statement['lines'] ?? []);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${statement['account_name']}', style: Theme.of(context).textTheme.titleSmall),
        Text('Opening Balance: ${statement['opening_balance']}'),
        const SizedBox(height: 8),
        if (lines.isEmpty)
          const Padding(padding: EdgeInsets.all(16), child: Text('No entries in this period.'))
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Date')),
                DataColumn(label: Text('Narration')),
                DataColumn(label: Text('Debit')),
                DataColumn(label: Text('Credit')),
                DataColumn(label: Text('Running Balance')),
              ],
              rows: lines.map((line) {
                return DataRow(
                  cells: [
                    DataCell(Text((line['date'] as String? ?? '-').split('T').first)),
                    DataCell(Text(line['narration'] as String? ?? '-')),
                    DataCell(Text((line['debit'] ?? '0').toString())),
                    DataCell(Text((line['credit'] ?? '0').toString())),
                    DataCell(Text((line['running_balance'] ?? '0').toString())),
                  ],
                );
              }).toList(),
            ),
          ),
        const SizedBox(height: 8),
        Text('Closing Balance: ${statement['closing_balance']}', style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}
