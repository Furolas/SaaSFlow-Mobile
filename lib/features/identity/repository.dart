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

class UserRepository {
  const UserRepository(this._client);
  final ApiClient _client;
  Future<PaginatedResponse<User>> list(int page, {int size = 20}) => _decode(
    _client.request(
      ApiMethod.get,
      'users',
      query: {'page': page, 'size': size},
    ),
    (data) => PaginatedResponse.fromJson(
      requiredValue<JsonObject>(data),
      User.fromJson,
    ),
  );
  Future<User> get(String id) =>
      _decode(_client.request(ApiMethod.get, 'users/$id'), User.fromJson);
  Future<User> create(CreateUserRequest request) => _decode(
    _client.request(ApiMethod.post, 'users', body: request.toJson()),
    User.fromJson,
  );
  Future<User> update(String id, UpdateUserRequest request) => _decode(
    _client.request(ApiMethod.put, 'users/$id', body: request.toJson()),
    User.fromJson,
  );
  Future<void> deactivate(String id) async {
    await _client.request(ApiMethod.delete, 'users/$id');
  }
}

class RoleRepository {
  const RoleRepository(this._client);
  final ApiClient _client;
  Future<List<Role>> roles() => _decode(
    _client.request(ApiMethod.get, 'roles'),
    (data) => List.unmodifiable(requiredValue<List>(data).map(Role.fromJson)),
  );
  Future<List<Permission>> permissions() => _decode(
    _client.request(ApiMethod.get, 'permissions'),
    (data) =>
        List.unmodifiable(requiredValue<List>(data).map(Permission.fromJson)),
  );
  Future<Role> update(String id, UpdateRolePermissionsRequest request) =>
      _decode(
        _client.request(
          ApiMethod.put,
          'roles/$id/permissions',
          body: request.toJson(),
        ),
        Role.fromJson,
      );
}
