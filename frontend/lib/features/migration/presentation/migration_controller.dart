import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/providers.dart';
import '../data/migration_remote_repository.dart';
import '../../transactions/presentation/transaction_controller.dart' show dioProvider;

final migrationRepositoryProvider = Provider<MigrationRemoteRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final appConfig = ref.watch(appConfigProvider);
  return MigrationRemoteRepositoryImpl(
    dio: dio,
    baseUrl: appConfig.apiBaseUrl.replaceFirst(RegExp(r'/api/v1/?$'), ''),
  );
});
