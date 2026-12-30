import '../../core/http/api_models.dart';
import '../dashboard/dashboard.dart';

String _text(JsonObject json, String key) => requiredValue<String>(json[key]);
DateTime _date(JsonObject json, String key) =>
    DateTime.parse(_text(json, key)).toUtc();
int _count(Object? value) {
  final count = requiredValue<int>(value);
  if (count < 0) throw const FormatException();
  return count;
}

class Plan {
  const Plan(this.code, this.name, this.limits);
  final String code, name;
  final Map<Resource, int> limits;
  factory Plan.fromJson(Object? data) {
    final j = requiredValue<JsonObject>(data);
    return Plan(_text(j, 'code'), _text(j, 'name'), {
      Resource.users: _count(j['maxUsers']),
      Resource.customers: _count(j['maxCustomers']),
      Resource.leads: _count(j['maxLeads']),
      Resource.teams: _count(j['maxTeams']),
    });
  }
}

class PlanChoice {
  const PlanChoice(this.planCode);
  final String planCode;
  JsonObject toJson() => {'planCode': planCode};
}

class Subscription {
  const Subscription(this.plan, this.startedAt, this.updatedAt, this.quota);
  final Plan plan;
  final DateTime startedAt, updatedAt;
  final Map<Resource, Quota> quota;
  factory Subscription.fromJson(Object? data) {
    final j = requiredValue<JsonObject>(data);
    final raw = requiredValue<JsonObject>(j['quota']);
    final quota = <Resource, Quota>{};
    for (final r in Resource.values) {
      final q = Quota.fromJson(requiredValue<JsonObject>(raw[r.name]));
      if (q.used < 0 || q.max < 0) throw const FormatException();
      quota[r] = q;
    }
    return Subscription(
      Plan.fromJson(j['plan']),
      _date(j, 'startedAt'),
      _date(j, 'updatedAt'),
      quota,
    );
  }
}

class Notification {
  const Notification(
    this.id,
    this.title,
    this.message,
    this.readAt,
    this.createdAt,
  );
  final String id, title, message;
  final DateTime? readAt;
  final DateTime createdAt;
  factory Notification.fromJson(Object? data) {
    final j = requiredValue<JsonObject>(data);
    return Notification(
      _text(j, 'id'),
      _text(j, 'title'),
      _text(j, 'message'),
      j['readAt'] == null ? null : _date(j, 'readAt'),
      _date(j, 'createdAt'),
    );
  }
}

class AuditLog {
  const AuditLog(
    this.id,
    this.actorId,
    this.action,
    this.entityType,
    this.entityId,
    this.createdAt,
  );
  final String id, actorId, action, entityType;
  final String? entityId;
  final DateTime createdAt;
  factory AuditLog.fromJson(Object? data) {
    final j = requiredValue<JsonObject>(data);
    return AuditLog(
      _text(j, 'id'),
      _text(j, 'actorId'),
      _text(j, 'action'),
      _text(j, 'entityType'),
      j['entityId'] == null ? null : _text(j, 'entityId'),
      _date(j, 'createdAt'),
    );
  }
}
