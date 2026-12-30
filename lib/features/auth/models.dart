import '../../core/http/api_models.dart';

class LoginRequest {
  const LoginRequest(this.email, this.password);
  final String email, password;
  JsonObject toJson() => {'email': email, 'password': password};
}

class RegisterRequest extends LoginRequest {
  const RegisterRequest(
    this.companyName,
    this.fullName,
    super.email,
    super.password,
  );
  final String companyName, fullName;
  @override
  JsonObject toJson() => {
    'companyName': companyName,
    'fullName': fullName,
    ...super.toJson(),
  };
}

class UserProfile {
  UserProfile._(
    this.id,
    this.companyId,
    this.companyName,
    this.fullName,
    this.email,
    this.role,
    this.permissions,
  );
  final String id, companyId, companyName, fullName, email, role;
  final Set<String> permissions;

  factory UserProfile.fromJson(Object? data) {
    final json = requiredValue<JsonObject>(data);
    String field(String key) {
      final value = requiredValue<String>(json[key]);
      if (value.trim().isEmpty) throw const FormatException();
      return value;
    }

    final role = field('role');
    if (!const {'OWNER', 'ADMIN', 'EMPLOYEE', 'VIEWER'}.contains(role)) {
      throw const FormatException();
    }
    return UserProfile._(
      field('id'),
      field('companyId'),
      field('companyName'),
      field('fullName'),
      field('email'),
      role,
      Set.unmodifiable(
        requiredValue<List>(json['permissions']).map(requiredValue<String>),
      ),
    );
  }
  JsonObject toJson() => {
    'id': id,
    'companyId': companyId,
    'companyName': companyName,
    'fullName': fullName,
    'email': email,
    'role': role,
    'permissions': permissions.toList(),
  };
}

class AuthSession {
  const AuthSession(this.accessToken, this.expiresIn, this.user);
  final String accessToken;
  final int expiresIn;
  final UserProfile user;
  factory AuthSession.fromJson(Object? data) {
    final json = requiredValue<JsonObject>(data);
    return AuthSession(
      requiredValue<String>(json['accessToken']),
      requiredValue<int>(json['expiresIn']),
      UserProfile.fromJson(json['user']),
    );
  }
  JsonObject toJson() => {
    'accessToken': accessToken,
    'expiresIn': expiresIn,
    'user': user.toJson(),
  };
}
