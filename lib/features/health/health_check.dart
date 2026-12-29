import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/components.dart';
import '../../core/http/api_models.dart';
import 'providers.dart';

class HealthCheck extends ConsumerStatefulWidget {
  const HealthCheck({super.key});
  @override
  ConsumerState<HealthCheck> createState() => _HealthCheckState();
}

class _HealthCheckState extends ConsumerState<HealthCheck> {
  Future<HealthResponse>? result;
  void check() =>
      setState(() => result = ref.read(healthRepositoryProvider).check());
  @override
  Widget build(BuildContext context) => FutureBuilder<HealthResponse>(
    future: result,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const LoadingState(
          label: 'API kontrol ediliyor. İlk yanıt gecikebilir.',
        );
      }
      if (snapshot.hasError) {
        final error = snapshot.error;
        return ErrorState(
          error is ApiError
              ? error.kind.description
              : 'Bağlantı kontrol edilemedi.',
          onRetry: check,
        );
      }
      return SecondaryButton(
        snapshot.hasData
            ? 'API durumu: ${snapshot.data!.status} · Yenile'
            : 'API bağlantısını kontrol et',
        onPressed: check,
      );
    },
  );
}
