import 'package:dio/dio.dart';

abstract class MigrationRemoteRepository {
  Future<Map<String, dynamic>> importLegacyWorkbook({required String filePath, required bool commit});
}

class MigrationRemoteRepositoryImpl implements MigrationRemoteRepository {
  final Dio dio;
  final String baseUrl;

  MigrationRemoteRepositoryImpl({required this.dio, required this.baseUrl});

  @override
  Future<Map<String, dynamic>> importLegacyWorkbook({required String filePath, required bool commit}) async {
    try {
      final response = await dio.post(
        '$baseUrl/api/v1/migration/legacy-import',
        data: {'file_path': filePath, 'commit': commit},
      );
      return response.data['data'] as Map<String, dynamic>;
    } catch (e) {
      if (e is DioException) {
        final data = e.response?.data;
        if (data is Map && data['detail'] is String) {
          throw Exception(data['detail']);
        }
      }
      throw Exception('Migration request failed: $e');
    }
  }
}
