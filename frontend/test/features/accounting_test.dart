import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/accounting/data/accounting_remote_repository.dart';
import 'package:frontend/features/accounting/presentation/accounting_controller.dart';
import 'package:frontend/features/accounting/presentation/accounting_page.dart';

class _FakeAccountingRepository implements AccountingRemoteRepository {
  final List<Map<String, dynamic>> ledgers = [
    {
      'id': 'ledger-1',
      'name': 'Test Customer',
      'category': 'customer',
      'parent_account_id': null,
      'opening_balance': '0',
      'is_active': true,
    },
  ];

  @override
  Future<List<Map<String, dynamic>>> listAccountLedgers({String? search}) async {
    if (search == null) return ledgers;
    return ledgers.where((l) => (l['name'] as String).toLowerCase().contains(search.toLowerCase())).toList();
  }

  @override
  Future<Map<String, dynamic>> getAccountLedger(String id) async => ledgers.firstWhere((l) => l['id'] == id);

  @override
  Future<Map<String, dynamic>> createAccountLedger(Map<String, dynamic> payload) async {
    final created = {'id': 'ledger-${ledgers.length + 1}', ...payload, 'is_active': true};
    ledgers.add(created);
    return created;
  }

  @override
  Future<Map<String, dynamic>> updateAccountLedger(String id, Map<String, dynamic> payload) async {
    final index = ledgers.indexWhere((l) => l['id'] == id);
    ledgers[index] = {...ledgers[index], ...payload};
    return ledgers[index];
  }

  @override
  Future<void> deleteAccountLedger(String id) async {
    final index = ledgers.indexWhere((l) => l['id'] == id);
    ledgers[index] = {...ledgers[index], 'is_active': false};
  }

  @override
  Future<List<Map<String, dynamic>>> getTrialBalance() async => [
    {
      'account_ledger_id': 'ledger-1',
      'account_name': 'Test Customer',
      'category': 'customer',
      'total_debit': '1000',
      'total_credit': '0',
      'balance': '1000',
    },
  ];

  @override
  Future<Map<String, dynamic>> getLedgerStatement(String accountId, {DateTime? dateFrom, DateTime? dateTo}) async => {
    'account_ledger_id': accountId,
    'account_name': 'Test Customer',
    'opening_balance': '0',
    'closing_balance': '1000',
    'lines': [],
  };

  @override
  Future<List<Map<String, dynamic>>> getCashBook({DateTime? dateFrom, DateTime? dateTo}) async => [];

  @override
  Future<List<Map<String, dynamic>>> getBankBook({DateTime? dateFrom, DateTime? dateTo}) async => [];

  @override
  Future<List<Map<String, dynamic>>> getCreditBook({DateTime? dateFrom, DateTime? dateTo}) async => [];

  @override
  Future<List<Map<String, dynamic>>> getReceivables() async => [
    {'account_ledger_id': 'ledger-1', 'account_name': 'Test Customer', 'category': 'customer', 'balance': '1000'},
  ];

  @override
  Future<List<Map<String, dynamic>>> getPayables() async => [];

  @override
  Future<Map<String, dynamic>> getReconciliation() async => {
    'total_debit': '1000',
    'total_credit': '1000',
    'is_balanced': true,
    'difference': '0',
  };
}

void main() {
  group('Accounting Feature', () {
    testWidgets('AccountingPage displays account ledgers tab', (tester) async {
      final repository = _FakeAccountingRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [accountingRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: Scaffold(body: AccountingPage())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Account Ledgers'), findsWidgets);
      expect(find.text('Test Customer'), findsOneWidget);
    });

    testWidgets('Reports tab shows trial balance', (tester) async {
      final repository = _FakeAccountingRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [accountingRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: Scaffold(body: AccountingPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reports').last);
      await tester.pumpAndSettle();

      expect(find.text('Trial Balance'), findsWidgets);
    });

    testWidgets('Can create a new account ledger', (tester) async {
      final repository = _FakeAccountingRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [accountingRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: Scaffold(body: AccountingPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add Account'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'New Account');
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      expect(repository.ledgers.any((l) => l['name'] == 'New Account'), isTrue);
    });
  });
}
