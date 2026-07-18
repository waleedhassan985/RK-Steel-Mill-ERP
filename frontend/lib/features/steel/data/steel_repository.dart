import 'steel_models.dart';

abstract class SteelRepository {
  Future<SteelListResult> listSteel({
    String? search,
    String? category,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  });

  Future<SteelItem> createSteel(SteelUpsertRequest request);
  Future<SteelItem> updateSteel(String id, SteelUpsertRequest request);
  Future<SteelItem> deleteSteel(String id);
}
