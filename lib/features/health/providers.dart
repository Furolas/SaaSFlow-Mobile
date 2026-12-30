import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session.dart';
import 'health_repository.dart';

export '../auth/session.dart' show apiClientProvider, tokenReaderProvider;

final healthRepositoryProvider = Provider<HealthRepository>(
  (ref) => HealthRepository(ref.watch(apiClientProvider)),
);
