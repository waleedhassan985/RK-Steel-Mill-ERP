import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/providers.dart';
import '../data/accounting_remote_repository.dart';
import '../../transactions/presentation/transaction_controller.dart' show dioProvider;

final accountingRepositoryProvider = Provider<AccountingRemoteRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final appConfig = ref.watch(appConfigProvider);
  return AccountingRemoteRepositoryImpl(
    dio: dio,
    baseUrl: appConfig.apiBaseUrl.replaceFirst(RegExp(r'/api/v1/?$'), ''),
  );
});

final accountLedgersListProvider = FutureProvider.family<List<Map<String, dynamic>>, String?>(
  (ref, search) async {
    final repository = ref.watch(accountingRepositoryProvider);
    return repository.listAccountLedgers(search: search);
  },
);

final trialBalanceProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(accountingRepositoryProvider);
  return repository.getTrialBalance();
});

final receivablesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(accountingRepositoryProvider);
  return repository.getReceivables();
});

final payablesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(accountingRepositoryProvider);
  return repository.getPayables();
});

final reconciliationProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repository = ref.watch(accountingRepositoryProvider);
  return repository.getReconciliation();
});

class DateRangeQuery {
  const DateRangeQuery({this.dateFrom, this.dateTo});

  final DateTime? dateFrom;
  final DateTime? dateTo;

  @override
  bool operator ==(Object other) =>
      other is DateRangeQuery && other.dateFrom == dateFrom && other.dateTo == dateTo;

  @override
  int get hashCode => Object.hash(dateFrom, dateTo);
}

final cashBookProvider = FutureProvider.family<List<Map<String, dynamic>>, DateRangeQuery>(
  (ref, query) async {
    final repository = ref.watch(accountingRepositoryProvider);
    return repository.getCashBook(dateFrom: query.dateFrom, dateTo: query.dateTo);
  },
);

final bankBookProvider = FutureProvider.family<List<Map<String, dynamic>>, DateRangeQuery>(
  (ref, query) async {
    final repository = ref.watch(accountingRepositoryProvider);
    return repository.getBankBook(dateFrom: query.dateFrom, dateTo: query.dateTo);
  },
);

final creditBookProvider = FutureProvider.family<List<Map<String, dynamic>>, DateRangeQuery>(
  (ref, query) async {
    final repository = ref.watch(accountingRepositoryProvider);
    return repository.getCreditBook(dateFrom: query.dateFrom, dateTo: query.dateTo);
  },
);

class LedgerStatementQuery {
  const LedgerStatementQuery({required this.accountId, this.dateFrom, this.dateTo});

  final String accountId;
  final DateTime? dateFrom;
  final DateTime? dateTo;

  @override
  bool operator ==(Object other) =>
      other is LedgerStatementQuery &&
      other.accountId == accountId &&
      other.dateFrom == dateFrom &&
      other.dateTo == dateTo;

  @override
  int get hashCode => Object.hash(accountId, dateFrom, dateTo);
}

final ledgerStatementProvider = FutureProvider.family<Map<String, dynamic>, LedgerStatementQuery>(
  (ref, query) async {
    final repository = ref.watch(accountingRepositoryProvider);
    return repository.getLedgerStatement(query.accountId, dateFrom: query.dateFrom, dateTo: query.dateTo);
  },
);
