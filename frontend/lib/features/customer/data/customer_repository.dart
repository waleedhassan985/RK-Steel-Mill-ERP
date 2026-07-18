import 'customer_models.dart';

abstract class CustomerRepository {
  Future<CustomerListResult> listCustomers({
    String? search,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  });

  Future<CustomerItem> createCustomer(CustomerUpsertRequest request);
  Future<CustomerItem> updateCustomer(String id, CustomerUpsertRequest request);
  Future<CustomerItem> deleteCustomer(String id);
}