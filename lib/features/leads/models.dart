import '../../core/http/api_models.dart';
import 'status.dart';
export 'status.dart' show LeadStatus;

LeadStatus parseStatus(Object? raw) => LeadStatus.values.firstWhere(
  (s) => s.code == raw,
  orElse: () => throw const FormatException(),
);

bool isUuid(String id) =>
    RegExp(r'^[0-9a-fA-F]{8}-(?:[0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$')
        .hasMatch(id);

class Amount {
  const Amount._(this.units);
  final int units;
  static Amount? parse(String raw) {
    final value = raw.trim().replaceAll(',', '.');
    if (!RegExp(r'^\d{1,12}(?:\.\d{1,2})?$').hasMatch(value)) return null;
    final parts = value.split('.');
    return Amount._(
      int.parse(parts.first) * 100 +
          (parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0'))),
    );
  }

  String get decimal =>
      '${units ~/ 100}.${(units % 100).toString().padLeft(2, '0')}';
  String get label => decimal.replaceAll('.', ',');
  // Only the wire boundary uses num. The 14 significant digits round-trip in JSON.
  num get number => num.parse(decimal);
}

class LeadInput {
  LeadInput({
    required String title,
    required this.customerId,
    required this.estimatedValue,
    required this.status,
    this.assignedUserId,
  }) : title = title.trim();
  final String title, customerId;
  final String? assignedUserId;
  final Amount estimatedValue;
  final LeadStatus status;
  bool get valid =>
      title.length >= 3 &&
      title.length <= 150 &&
      isUuid(customerId) &&
      (assignedUserId == null || isUuid(assignedUserId!));
  JsonObject toJson() => {
    'title': title,
    'customerId': customerId,
    'assignedUserId': assignedUserId,
    'estimatedValue': estimatedValue.number,
    'status': status.code,
  };
}

class Lead {
  final String title, customerId;
  final String? assignedUserId;
  final Amount estimatedValue;
  final LeadStatus status;
  Lead._({
    required this.id,
    required this.customerName,
    required this.createdAt,
    required this.updatedAt,
    required this.title,
    required this.customerId,
    required this.assignedUserId,
    required this.estimatedValue,
    required this.status,
  });
  final String id, customerName;
  final DateTime createdAt, updatedAt;
  factory Lead.fromJson(Object? raw) {
    final json = requiredValue<JsonObject>(raw);
    String field(String key) => requiredValue<String>(json[key]);
    return Lead._(
      id: field('id'),
      title: field('title'),
      customerId: field('customerId'),
      customerName: field('customerName'),
      assignedUserId: requiredValue<String?>(json['assignedUserId']),
      estimatedValue:
          Amount.parse(requiredValue<num>(json['estimatedValue']).toString()) ??
          (throw const FormatException()),
      status: parseStatus(json['status']),
      createdAt: DateTime.parse(field('createdAt')).toUtc(),
      updatedAt: DateTime.parse(field('updatedAt')).toUtc(),
    );
  }
  JsonObject toJson() => {
    'title': title,
    'customerId': customerId,
    'estimatedValue': estimatedValue.number,
    'status': status.code,
    'assignedUserId': assignedUserId,
    'id': id,
    'customerName': customerName,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}

class LeadStatusUpdate {
  const LeadStatusUpdate(this.status);
  final LeadStatus status;
  JsonObject toJson() => {'status': status.code};
}

class LeadActivity {
  LeadActivity._(this.id, this.type, this.text, this.authorId, this.createdAt);
  final String id, type, text, authorId;
  final DateTime createdAt;
  factory LeadActivity.fromJson(Object? raw) {
    final json = requiredValue<JsonObject>(raw);
    String field(String key) => requiredValue<String>(json[key]);
    return LeadActivity._(
      field('id'),
      field('type'),
      field('text'),
      field('authorId'),
      DateTime.parse(field('createdAt')).toUtc(),
    );
  }
  JsonObject toJson() => {
    'id': id,
    'type': type,
    'text': text,
    'authorId': authorId,
    'createdAt': createdAt.toIso8601String(),
  };
}

class Assignee {
  const Assignee(this.id, this.name, this.active);
  final String id, name;
  final bool active;
  factory Assignee.fromJson(Object? raw) {
    final json = requiredValue<JsonObject>(raw);
    return Assignee(
      requiredValue<String>(json['id']),
      requiredValue<String>(json['fullName']),
      requiredValue<bool>(json['active']),
    );
  }
}

String? activityError(String text) {
  if (text.trim().isEmpty) return 'Aktivite boş olamaz.';
  if (text.length > 1000) return 'En fazla 1000 karakter girin.';
  return null;
}
