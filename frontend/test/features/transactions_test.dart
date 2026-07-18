import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/customer/application/customer_controller.dart';
import 'package:frontend/features/customer/data/customer_models.dart';
import 'package:frontend/features/customer/data/customer_repository.dart';
import 'package:frontend/features/steel/application/steel_controller.dart';
import 'package:frontend/features/steel/data/steel_models.dart';
import 'package:frontend/features/steel/data/steel_repository.dart';
import 'package:frontend/features/transactions/data/transaction_remote_repository.dart';
import 'package:frontend/features/transactions/presentation/sales_management_page.dart';
import 'package:frontend/features/transactions/presentation/transaction_controller.dart';
import 'package:frontend/features/transactions/presentation/transactions_hub_page.dart';

class _FakeTransactionRepository implements TransactionRemoteRepository {
  final List<Map<String, dynamic>> sales = [
    {
      'id': 'sale-1',
      'document_no': 'SAL-00001',
      'document_date': '2026-01-01T00:00:00Z',
      'party_name': 'Test Customer',
      'total_amount': '5000',
      'status': 'posted',
      'lines': [],
    },
  ];

  @override
  Future<Map<String, dynamic>> listDocuments(
    String endpoint, {
    DateTime? dateFrom,
    DateTime? dateTo,
    String? search,
    String? steelItemId,
    String? status,
    int page = 1,
    int size = 20,
  }) async {
    final items = endpoint == 'sales' ? sales : <Map<String, dynamic>>[];
    return {'items': items, 'total': items.length, 'page': page, 'size': size, 'total_pages': 1};
  }

  @override
  Future<Map<String, dynamic>> getDocument(String endpoint, String id) async =>
      sales.firstWhere((s) => s['id'] == id);

  @override
  Future<Map<String, dynamic>> createDocument(String endpoint, Map<String, dynamic> payload) async {
    final created = {
      'id': 'sale-${sales.length + 1}',
      'document_no': 'SAL-${(sales.length + 1).toString().padLeft(5, '0')}',
      'document_date': payload['document_date'],
      'party_name': payload['party_name'],
      'total_amount': '0',
      'status': 'posted',
      'lines': payload['lines'],
    };
    sales.add(created);
    return created;
  }

  @override
  Future<Map<String, dynamic>> cancelDocument(String endpoint, String id) async {
    final index = sales.indexWhere((s) => s['id'] == id);
    sales[index] = {...sales[index], 'status': 'cancelled'};
    return sales[index];
  }
}

class _FakeCustomerRepositoryForTx implements CustomerRepository {
  @override
  Future<CustomerListResult> listCustomers({
    String? search,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async {
    final item = CustomerItem(
      id: 'cust-1',
      name: 'Test Customer',
      mobile: '+92 300 1111111',
      phone: null,
      address: null,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: null,
      updatedBy: null,
      isActive: true,
    );
    return CustomerListResult(
      items: [item],
      pagination: CustomerPagination(
        total: 1,
        page: 1,
        size: size,
        totalPages: 1,
        sortBy: sortBy,
        sortOrder: sortOrder,
        search: search,
        status: status,
      ),
    );
  }

  @override
  Future<CustomerItem> createCustomer(CustomerUpsertRequest request) => throw UnimplementedError();

  @override
  Future<CustomerItem> updateCustomer(String id, CustomerUpsertRequest request) => throw UnimplementedError();

  @override
  Future<CustomerItem> deleteCustomer(String id) => throw UnimplementedError();
}

class _FakeSteelRepositoryForTx implements SteelRepository {
  @override
  Future<SteelListResult> listSteel({
    String? search,
    String? category,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async {
    final item = SteelItem(
      id: 'item-1',
      code: 'RND-6',
      name: '6mm Round',
      category: null,
      unit: 'KG',
      description: null,
      legacySrNo: null,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: null,
      updatedBy: null,
      isActive: true,
    );
    return SteelListResult(
      items: [item],
      pagination: SteelPagination(
        total: 1,
        page: 1,
        size: size,
        totalPages: 1,
        sortBy: sortBy,
        sortOrder: sortOrder,
        search: search,
        category: category,
        status: status,
      ),
    );
  }

  @override
  Future<SteelItem> createSteel(SteelUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SteelItem> updateSteel(String id, SteelUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SteelItem> deleteSteel(String id) => throw UnimplementedError();
}

void main() {
  group('Transactions Feature', () {
    testWidgets('TransactionsHubPage displays navigation cards', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: Scaffold(body: TransactionsHubPage())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sales'), findsOneWidget);
      expect(find.text('Purchases'), findsOneWidget);
      expect(find.text('Receipts'), findsOneWidget);
      expect(find.text('Payments'), findsOneWidget);
      expect(find.text('Vouchers'), findsOneWidget);
    });

    testWidgets('Tapping Sales card opens SalesManagementPage', (tester) async {
      final repository = _FakeTransactionRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transactionRepositoryProvider.overrideWithValue(repository),
            customerRepositoryProvider.overrideWithValue(_FakeCustomerRepositoryForTx()),
            steelRepositoryProvider.overrideWithValue(_FakeSteelRepositoryForTx()),
          ],
          child: const MaterialApp(home: Scaffold(body: TransactionsHubPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sales'));
      await tester.pumpAndSettle();

      expect(find.text('SAL-00001'), findsOneWidget);
      expect(find.text('Test Customer'), findsOneWidget);
    });

    testWidgets('SalesManagementPage lists sales from the repository', (tester) async {
      final repository = _FakeTransactionRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transactionRepositoryProvider.overrideWithValue(repository),
            customerRepositoryProvider.overrideWithValue(_FakeCustomerRepositoryForTx()),
            steelRepositoryProvider.overrideWithValue(_FakeSteelRepositoryForTx()),
          ],
          child: const MaterialApp(home: Scaffold(body: SalesManagementPage())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SAL-00001'), findsOneWidget);
      expect(find.text('5000'), findsOneWidget);
    });
  });
}
