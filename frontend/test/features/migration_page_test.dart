import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/migration/data/migration_remote_repository.dart';
import 'package:frontend/features/migration/presentation/migration_controller.dart';
import 'package:frontend/features/migration/presentation/migration_page.dart';

class _FakeMigrationRepository implements MigrationRemoteRepository {
  bool lastCommit = false;

  @override
  Future<Map<String, dynamic>> importLegacyWorkbook({required String filePath, required bool commit}) async {
    lastCommit = commit;
    return {
      'mode': commit ? 'commit' : 'dry_run',
      'source_file': filePath,
      'movement_rows_read': 100,
      'movement_rows_imported': 100,
      'movement_rows_skipped_existing': 0,
      'movement_rows_failed': 0,
      'steel_items_read': 5,
      'steel_items_created': 5,
      'account_ledgers_read': 3,
      'account_ledgers_created': 3,
      'transaction_type_counts': {'SALE': 60, 'PURCHASE': 40},
      'reconciliation_ok': true,
      'stock_reconciliation': [
        {'item_name': '6mm Round', 'expected_closing': '740', 'computed_closing': '740', 'matches': true},
      ],
      'errors': <Map<String, dynamic>>[],
    };
  }
}

void main() {
  group('Migration Feature', () {
    testWidgets('Dry run shows the reconciliation report and enables Commit', (tester) async {
      final repository = _FakeMigrationRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [migrationRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: Scaffold(body: MigrationPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Run Dry Run'));
      await tester.pumpAndSettle();

      expect(repository.lastCommit, isFalse);
      expect(find.text('dry_run'), findsOneWidget);
      expect(find.text('6mm Round'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      final commitButton = tester.widget<OutlinedButton>(
        find.ancestor(of: find.text('Commit Import'), matching: find.byType(OutlinedButton)),
      );
      expect(commitButton.onPressed, isNotNull);
    });

    testWidgets('Commit button is disabled before any dry run has been made', (tester) async {
      final repository = _FakeMigrationRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [migrationRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: Scaffold(body: MigrationPage())),
        ),
      );
      await tester.pumpAndSettle();

      final commitButton = tester.widget<OutlinedButton>(
        find.ancestor(of: find.text('Commit Import'), matching: find.byType(OutlinedButton)),
      );
      expect(commitButton.onPressed, isNull);
    });

    testWidgets('Commit requires confirmation before calling the repository with commit=true', (tester) async {
      final repository = _FakeMigrationRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [migrationRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: Scaffold(body: MigrationPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Run Dry Run'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Commit Import'));
      await tester.pumpAndSettle();

      expect(find.text('Commit Legacy Import?'), findsOneWidget);
      expect(repository.lastCommit, isFalse); // not yet confirmed

      await tester.tap(find.text('Commit').last);
      await tester.pumpAndSettle();

      expect(repository.lastCommit, isTrue);
    });
  });
}
