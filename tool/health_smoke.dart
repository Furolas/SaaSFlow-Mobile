import 'dart:io';

import 'package:saasflow_mobile/core/http/api_client.dart';
import 'package:saasflow_mobile/core/http/api_models.dart';
import 'package:saasflow_mobile/features/health/health_repository.dart';

Future<void> main() async {
  final client = ApiClient();
  try {
    final health = await HealthRepository(client).check();
    stdout.writeln('GET /health: ${health.status}');
    if (health.status != 'UP') exitCode = 1;
  } on ApiError catch (error) {
    stderr.writeln(error.kind.description);
    exitCode = 1;
  } finally {
    client.close();
  }
}
