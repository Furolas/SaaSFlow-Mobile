import '../../core/http/api_models.dart';

class User {
  const User._(
    this.id,
    this.fullName,
    this.email,
    this.role,
    this.active,
    this.createdAt,
  );
  final String id, fullName, email, role;
  final bool active;
  final DateTime createdAt;
  factory User.fromJson(Object? data) {
    final json = requiredValue<JsonObject>(data);
    String field(String name) => requiredValue<String>(json[name]);
    return User._(
      field('id'),
      field('fullName'),
      field('email'),
      field('role'),
      requiredValue<bool>(json['active']),
      DateTime.parse(field('createdAt')).toUtc(),
    );
  }
  JsonObject toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'role': role,
    'active': active,
    'createdAt': createdAt.toIso8601String(),
  };
}

class CreateUserRequest {
  const CreateUserRequest(
    this.fullName,
    this.email,
    this.password,
    this.roleCode,
  );
  final String fullName, email, password, roleCode;
  JsonObject toJson() => {
    'fullName': fullName.trim(),
    'email': email.trim(),
    'password': password,
    'roleCode': roleCode,
  };
}

class UpdateUserRequest {
  const UpdateUserRequest(this.fullName, this.roleCode, this.active);
  final String fullName, roleCode;
  final bool active;
  JsonObject toJson() => {
    'fullName': fullName.trim(),
    'roleCode': roleCode,
    'active': active,
  };
}

class Role {
  const Role._(this.id, this.code, this.name, this.permissionCodes);
  final String id, code, name;
  final Set<String> permissionCodes;
  factory Role.fromJson(Object? data) {
    final json = requiredValue<JsonObject>(data);
    return Role._(
      requiredValue<String>(json['id']),
      requiredValue<String>(json['code']),
      requiredValue<String>(json['name']),
      Set.unmodifiable(
        requiredValue<List>(json['permissionCodes']).map(requiredValue<String>),
      ),
    );
  }
  JsonObject toJson() => {
    'id': id,
    'code': code,
    'name': name,
    'permissionCodes': permissionCodes.toList(),
  };
}

class Permission {
  const Permission(this.code, this.description);
  final String code, description;
  factory Permission.fromJson(Object? data) {
    final json = requiredValue<JsonObject>(data);
    return Permission(
      requiredValue<String>(json['code']),
      requiredValue<String>(json['description']),
    );
  }
  JsonObject toJson() => {'code': code, 'description': description};
}

class UpdateRolePermissionsRequest {
  UpdateRolePermissionsRequest(Set<String> codes)
    : permissionCodes = Set.unmodifiable(codes);
  final Set<String> permissionCodes;
  JsonObject toJson() => {'permissionCodes': permissionCodes.toList()..sort()};
}
