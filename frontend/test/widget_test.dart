// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:frontend/app/app.dart';
import 'package:frontend/features/auth/application/auth_controller.dart';
import 'package:frontend/features/auth/data/auth_models.dart';
import 'package:frontend/features/auth/data/auth_repository.dart';
import 'package:frontend/features/steel/application/steel_controller.dart';
import 'package:frontend/features/steel/data/steel_models.dart';
import 'package:frontend/features/steel/data/steel_repository.dart';

void main() {
  testWidgets('login routes to protected home page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          steelRepositoryProvider.overrideWithValue(_FakeSteelRepository()),
        ],
        child: const SteelErpApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('RK Steel Mill ERP'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'admin');
    await tester.enterText(find.byType(TextFormField).at(1), 'admin123');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Logout'), findsOneWidget);
    expect(find.text('Steel Management'), findsWidgets);
    expect(find.text('Add Steel'), findsOneWidget);
  });
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    return AuthSession(
      user: AuthUser(
        id: 'user-1',
        username: username,
        fullName: 'Admin User',
        isActive: true,
        roles: const [
          AuthRole(
            code: 'admin',
            name: 'Administrator',
            permissions: [AuthPermission(code: 'auth:login', name: 'Login')],
          ),
        ],
      ),
      tokens: const AuthTokens(
        accessToken: 'access-token',
        refreshToken: 'refresh-token',
        tokenType: 'bearer',
        expiresIn: 1800,
        sessionId: 'session-1',
      ),
    );
  }

  @override
  Future<void> logout({required String accessToken}) async {}
}

class _FakeSteelRepository implements SteelRepository {
  @override
  Future<SteelItem> createSteel(SteelUpsertRequest request) async {
    return SteelItem(
      id: '3',
      code: request.code,
      name: request.name,
      category: request.category,
      unit: request.unit,
      description: request.description,
      legacySrNo: request.legacySrNo,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      createdBy: null,
      updatedBy: null,
      isActive: request.isActive,
    );
  }

  @override
  Future<SteelItem> deleteSteel(String id) async {
    return SteelItem(
      id: id,
      code: 'ST-001',
      name: '6mm Round',
      category: 'Round',
      unit: 'KG',
      description: 'Deleted item',
      legacySrNo: 1,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      createdBy: null,
      updatedBy: null,
      isActive: false,
    );
  }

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
    final items = [
      SteelItem(
        id: '1',
        code: 'ST-001',
        name: '6mm Round',
        category: 'Round',
        unit: 'KG',
        description: 'Primary item',
        legacySrNo: 1,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        createdBy: null,
        updatedBy: null,
        isActive: true,
      ),
    ];
    return SteelListResult(
      items: items,
      pagination: SteelPagination(
        total: items.length,
        page: page,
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
  Future<SteelItem> updateSteel(String id, SteelUpsertRequest request) async {
    return SteelItem(
      id: id,
      code: request.code,
      name: request.name,
      category: request.category,
      unit: request.unit,
      description: request.description,
      legacySrNo: request.legacySrNo,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      createdBy: null,
      updatedBy: null,
      isActive: request.isActive,
    );
  }
}
