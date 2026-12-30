import '../../core/http/api_models.dart';
import '../auth/models.dart';

String? _optional(String? raw) {
  final value = raw?.trim();
  return value == null || value.isEmpty ? null : value;
}

class CustomerInput {
  CustomerInput(String name, {String? email, String? phone})
    : fullName = name.trim(),
      email = _optional(email),
      phone = _optional(phone);
  final String fullName;
  final String? email, phone;
  JsonObject toJson() => {'fullName': fullName, 'email': email, 'phone': phone};
}

DateTime _instant(Object? value) =>
    DateTime.parse(requiredValue<String>(value)).toUtc();

class Customer {
  Customer._(
    this.id,
    this.fullName,
    this.email,
    this.phone,
    this.createdAt,
    this.updatedAt,
  );
  final String id, fullName;
  final String? email, phone;
  final DateTime createdAt, updatedAt;

  factory Customer.fromJson(Object? data) {
    final json = requiredValue<JsonObject>(data);
    return Customer._(
      requiredValue<String>(json['id']),
      requiredValue<String>(json['fullName']),
      requiredValue<String?>(json['email']),
      requiredValue<String?>(json['phone']),
      _instant(json['createdAt']),
      _instant(json['updatedAt']),
    );
  }
  JsonObject toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}

class CustomerNote {
  CustomerNote._(this.id, this.text, this.authorId, this.createdAt);
  final String id, text, authorId;
  final DateTime createdAt;
  factory CustomerNote.fromJson(Object? data) {
    final json = requiredValue<JsonObject>(data);
    return CustomerNote._(
      requiredValue<String>(json['id']),
      requiredValue<String>(json['text']),
      requiredValue<String>(json['authorId']),
      _instant(json['createdAt']),
    );
  }
  JsonObject toJson() => {
    'id': id,
    'text': text,
    'authorId': authorId,
    'createdAt': createdAt.toIso8601String(),
  };
  bool canDelete(UserProfile user) =>
      user.permissions.contains('notes.delete') &&
      (user.id == authorId || user.role == 'OWNER' || user.role == 'ADMIN');
}

String? noteError(String text) {
  if (text.trim().isEmpty) return 'Not boş olamaz.';
  if (text.length > 1000) return 'Not en fazla 1000 karakter olabilir.';
  return null;
}

String? customerFieldError(String key, String raw) {
  final value = raw.trim();
  switch (key) {
    case 'fullName':
      if (value.length < 3 || value.length > 150) {
        return 'Ad soyad 3–150 karakter olmalı.';
      }
    case 'email':
      if (value.isEmpty) return null;
      if (value.length > 254 ||
          !RegExp(r'^[^\s@.]+(?:\.[^\s@.]+)*@[^\s@.]+(?:\.[^\s@.]+)+$')
              .hasMatch(value)) {
        return 'Geçerli bir e-posta girin (en fazla 254 karakter).';
      }
    case 'phone':
      if (value.isNotEmpty && (value.length < 10 || value.length > 20)) {
        return 'Telefon 10–20 karakter olmalı.';
      }
  }
  return null;
}
