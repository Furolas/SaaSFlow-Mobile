import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http/api_client.dart';
import 'health_repository.dart';

final tokenReaderProvider = Provider<TokenReader>(
  (ref) =>
      () => null,
);
final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(readToken: ref.watch(tokenReaderProvider));
  ref.onDispose(client.close);
  return client;
});
final healthRepositoryProvider = Provider<HealthRepository>(
  (ref) => HealthRepository(ref.watch(apiClientProvider)),
);
