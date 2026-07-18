import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_environment.dart';
import '../network/api_client.dart';

final appConfigProvider = Provider<AppEnvironment>((ref) {
  return AppEnvironment.fromEnvironment();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  return ApiClient(baseUri: config.apiUri);
});