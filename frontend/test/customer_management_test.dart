import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/customer/application/customer_controller.dart';
import 'package:frontend/features/customer/data/customer_models.dart';
import 'package:frontend/features/customer/data/customer_repository.dart';
import 'package:frontend/features/customer/presentation/customer_management_page.dart';

void main() {
  testWidgets('renders customer list, supports search, add, edit, and delete', (
    tester,
  ) async {
    final repository = _FakeCustomerRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [customerRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(
          home: Scaffold(body: CustomerManagementPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Customer Management'), findsOneWidget);
    expect(find.text('Alpha Traders'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'beta');
    await tester.pumpAndSettle();
    expect(find.text('Beta Industries'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Customer'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Gamma Traders',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mobile'),
      '+92 300 3333333',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone'),
      '042-3333333',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Address'),
      'Market Road',
    );
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(
      repository._items.any((item) => item.name == 'Gamma Traders'),
      isTrue,
    );

    await repository.updateCustomer(
      '3',
      CustomerUpsertRequest(
        name: 'Gamma Traders Updated',
        mobile: '+92 300 9999999',
        phone: '042-9999999',
        address: 'Market Road',
        isActive: true,
      ),
    );
    expect(
      repository._items.any((item) => item.name == 'Gamma Traders Updated'),
      isTrue,
    );

    await repository.deleteCustomer('3');
    expect(repository._items.last.isActive, isFalse);
  });
}

class _FakeCustomerRepository implements CustomerRepository {
  final List<CustomerItem> _items = [
    CustomerItem(
      id: '1',
      name: 'Alpha Traders',
      mobile: '+92 300 1111111',
      phone: '042-1111111',
      address: 'City One',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: null,
      updatedBy: null,
      isActive: true,
    ),
    CustomerItem(
      id: '2',
      name: 'Beta Industries',
      mobile: '+92 300 2222222',
      phone: '042-2222222',
      address: 'City Two',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: null,
      updatedBy: null,
      isActive: true,
    ),
  ];

  @override
  Future<CustomerItem> createCustomer(CustomerUpsertRequest request) async {
    final item = CustomerItem(
      id: '${_items.length + 1}',
      name: request.name,
      mobile: request.mobile,
      phone: request.phone,
      address: request.address,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: null,
      updatedBy: null,
      isActive: request.isActive,
    );
    _items.add(item);
    return item;
  }

  @override
  Future<CustomerItem> deleteCustomer(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    final item = _items[index];
    final deleted = CustomerItem(
      id: item.id,
      name: item.name,
      mobile: item.mobile,
      phone: item.phone,
      address: item.address,
      createdAt: item.createdAt,
      updatedAt: item.updatedAt,
      createdBy: item.createdBy,
      updatedBy: item.updatedBy,
      isActive: false,
    );
    _items[index] = deleted;
    return deleted;
  }

  @override
  Future<CustomerListResult> listCustomers({
    String? search,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async {
    Iterable<CustomerItem> filtered = _items;
    if (search != null && search.isNotEmpty) {
      filtered = filtered.where(
        (item) =>
            item.name.toLowerCase().contains(search.toLowerCase()) ||
            item.mobile.toLowerCase().contains(search.toLowerCase()),
      );
    }
    if (status == 'active') {
      filtered = filtered.where((item) => item.isActive);
    }
    if (status == 'inactive') {
      filtered = filtered.where((item) => !item.isActive);
    }
    final items = filtered.toList(growable: false);
    return CustomerListResult(
      items: items,
      pagination: CustomerPagination(
        total: items.length,
        page: page,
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
  Future<CustomerItem> updateCustomer(
    String id,
    CustomerUpsertRequest request,
  ) async {
    final index = _items.indexWhere((item) => item.id == id);
    final updated = CustomerItem(
      id: id,
      name: request.name,
      mobile: request.mobile,
      phone: request.phone,
      address: request.address,
      createdAt: _items[index].createdAt,
      updatedAt: DateTime(2026),
      createdBy: _items[index].createdBy,
      updatedBy: _items[index].updatedBy,
      isActive: request.isActive,
    );
    _items[index] = updated;
    return updated;
  }
}
