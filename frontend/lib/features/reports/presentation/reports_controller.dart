import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/providers.dart';
import '../data/reports_remote_repository.dart';
import '../../transactions/presentation/transaction_controller.dart' show dioProvider;

final reportsRepositoryProvider = Provider<ReportsRemoteRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final appConfig = ref.watch(appConfigProvider);
  return ReportsRemoteRepositoryImpl(
    dio: dio,
    baseUrl: appConfig.apiBaseUrl.replaceFirst(RegExp(r'/api/v1/?$'), ''),
  );
});

class RegisterQuery {
  const RegisterQuery({
    this.dateFrom,
    this.dateTo,
    this.partyId,
    this.steelItemId,
    this.vehicleNo,
    this.groupBy = 'none',
  });

  final DateTime? dateFrom;
  final DateTime? dateTo;
  final String? partyId;
  final String? steelItemId;
  final String? vehicleNo;
  final String groupBy;

  @override
  bool operator ==(Object other) =>
      other is RegisterQuery &&
      other.dateFrom == dateFrom &&
      other.dateTo == dateTo &&
      other.partyId == partyId &&
      other.steelItemId == steelItemId &&
      other.vehicleNo == vehicleNo &&
      other.groupBy == groupBy;

  @override
  int get hashCode => Object.hash(dateFrom, dateTo, partyId, steelItemId, vehicleNo, groupBy);
}

final saleRegisterProvider = FutureProvider.family<Map<String, dynamic>, RegisterQuery>(
  (ref, query) async {
    final repository = ref.watch(reportsRepositoryProvider);
    return repository.getSaleRegister(
      dateFrom: query.dateFrom,
      dateTo: query.dateTo,
      customerId: query.partyId,
      steelItemId: query.steelItemId,
      vehicleNo: query.vehicleNo,
      groupBy: query.groupBy,
    );
  },
);

final purchaseRegisterProvider = FutureProvider.family<Map<String, dynamic>, RegisterQuery>(
  (ref, query) async {
    final repository = ref.watch(reportsRepositoryProvider);
    return repository.getPurchaseRegister(
      dateFrom: query.dateFrom,
      dateTo: query.dateTo,
      supplierId: query.partyId,
      steelItemId: query.steelItemId,
      vehicleNo: query.vehicleNo,
      groupBy: query.groupBy,
    );
  },
);

class TransactionReportQuery {
  const TransactionReportQuery({
    this.dateFrom,
    this.dateTo,
    this.search,
    this.steelItemId,
    this.documentType,
    this.vehicleNo,
  });

  final DateTime? dateFrom;
  final DateTime? dateTo;
  final String? search;
  final String? steelItemId;
  final String? documentType;
  final String? vehicleNo;

  @override
  bool operator ==(Object other) =>
      other is TransactionReportQuery &&
      other.dateFrom == dateFrom &&
      other.dateTo == dateTo &&
      other.search == search &&
      other.steelItemId == steelItemId &&
      other.documentType == documentType &&
      other.vehicleNo == vehicleNo;

  @override
  int get hashCode => Object.hash(dateFrom, dateTo, search, steelItemId, documentType, vehicleNo);
}

final transactionReportProvider = FutureProvider.family<List<Map<String, dynamic>>, TransactionReportQuery>(
  (ref, query) async {
    final repository = ref.watch(reportsRepositoryProvider);
    return repository.getTransactionReport(
      dateFrom: query.dateFrom,
      dateTo: query.dateTo,
      search: query.search,
      steelItemId: query.steelItemId,
      documentType: query.documentType,
      vehicleNo: query.vehicleNo,
    );
  },
);

final stockReportProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, filter) async {
    final repository = ref.watch(reportsRepositoryProvider);
    return repository.getStockReport(filter: filter);
  },
);
