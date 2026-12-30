import '../../core/http/api_models.dart';

class Team {
  const Team(this.id, this.name, this.createdAt);
  final String id, name;
  final DateTime createdAt;
  factory Team.fromJson(Object? data) {
    final json = requiredValue<JsonObject>(data);
    return Team(
      requiredValue<String>(json['id']),
      requiredValue<String>(json['name']),
      DateTime.parse(requiredValue<String>(json['createdAt'])).toUtc(),
    );
  }
  JsonObject toJson() => {
    'id': id,
    'name': name,
    'createdAt': createdAt.toIso8601String(),
  };
}

class TeamInput {
  TeamInput(String value) : name = value.trim() {
    if (validate(value) != null) {
      throw const ApiError(ApiFailure.validation);
    }
  }
  final String name;
  static String? validate(String? value) {
    final length = value?.trim().length ?? 0;
    return length < 3 || length > 100
        ? 'Ekip adı 3–100 karakter olmalı.'
        : null;
  }

  JsonObject toJson() => {'name': name};
}

class TeamMemberInput {
  const TeamMemberInput(this.userId);
  final String userId;
  JsonObject toJson() => {'userId': userId};
}
