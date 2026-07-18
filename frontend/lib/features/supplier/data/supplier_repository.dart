import 'supplier_models.dart';

abstract class SupplierRepository {
  Future<SupplierListResult> listSuppliers({
    String? search,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  });

  Future<SupplierItem> createSupplier(SupplierUpsertRequest request);
  Future<SupplierItem> updateSupplier(String id, SupplierUpsertRequest request);
  Future<SupplierItem> deleteSupplier(String id);
}