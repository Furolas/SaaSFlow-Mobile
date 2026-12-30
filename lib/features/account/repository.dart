import '../../core/http/api_client.dart';
import '../../core/http/api_models.dart';
import 'models.dart';

Future<T> _decode<T>(
  Future<Object?> response,
  T Function(Object?) parse,
) async {
  final data = await response;
  try {
    return parse(data);
  } on FormatException {
    throw const ApiError(ApiFailure.invalidResponse);
  }
}

Future<PaginatedResponse<T>> _page<T>(
  ApiClient client,
  String path,
  int page,
  T Function(Object?) parse,
) => _decode(
  client.request(ApiMethod.get, path, query: {'page': page, 'size': 20}),
  (raw) => PaginatedResponse.fromJson(requiredValue<JsonObject>(raw), parse),
);

class SubscriptionRepository {
  const SubscriptionRepository(this.client);
  final ApiClient client;
  Future<List<Plan>> plans() => _decode(
    client.request(ApiMethod.get, 'plans'),
    (data) =>
        List<Plan>.unmodifiable(requiredValue<List>(data).map(Plan.fromJson)),
  );
  Future<Subscription> current() => _decode(
    client.request(ApiMethod.get, 'subscription'),
    Subscription.fromJson,
  );
  Future<Subscription> change(PlanChoice choice) => _decode(
    client.request(ApiMethod.put, 'subscription', body: choice.toJson()),
    Subscription.fromJson,
  );
}

class NotificationRepository {
  const NotificationRepository(this.client);
  final ApiClient client;
  Future<PaginatedResponse<Notification>> list(int page) =>
      _page(client, 'notifications', page, Notification.fromJson);
  Future<Notification> read(String id) => _decode(
    client.request(ApiMethod.patch, 'notifications/$id/read'),
    Notification.fromJson,
  );
  Future<void> readAll() async {
    await client.request(ApiMethod.patch, 'notifications/read-all');
  }
}

class AuditRepository {
  const AuditRepository(this.client);
  final ApiClient client;
  Future<PaginatedResponse<AuditLog>> list(int page) =>
      _page(client, 'audit-logs', page, AuditLog.fromJson);
}
