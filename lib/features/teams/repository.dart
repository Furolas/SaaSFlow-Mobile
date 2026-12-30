import '../../core/http/api_client.dart';
import '../../core/http/api_models.dart';
import '../identity/models.dart';
import 'models.dart';

class TeamRepository {
  const TeamRepository(this.client);
  final ApiClient client;
  Future<T> _read<T>(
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

  Future<PaginatedResponse<Team>> list(int page, {int size = 20}) => _read(
    client.request(ApiMethod.get, 'teams', query: {'page': page, 'size': size}),
    (data) => PaginatedResponse.fromJson(
      requiredValue<JsonObject>(data),
      Team.fromJson,
    ),
  );
  Future<Team> get(String id) =>
      _read(client.request(ApiMethod.get, 'teams/$id'), Team.fromJson);
  Future<Team> create(TeamInput input) => _read(
    client.request(ApiMethod.post, 'teams', body: input.toJson()),
    Team.fromJson,
  );
  Future<Team> update(String id, TeamInput input) => _read(
    client.request(ApiMethod.put, 'teams/$id', body: input.toJson()),
    Team.fromJson,
  );
  Future<void> delete(String id) async {
    await client.request(ApiMethod.delete, 'teams/$id');
  }

  Future<List<User>> members(String id) => _read(
    client.request(ApiMethod.get, 'teams/$id/members'),
    (data) =>
        List<User>.unmodifiable(requiredValue<List>(data).map(User.fromJson)),
  );
  Future<User> add(String id, TeamMemberInput input) => _read(
    client.request(ApiMethod.post, 'teams/$id/members', body: input.toJson()),
    User.fromJson,
  );
  Future<void> remove(String id, String userId) async {
    await client.request(ApiMethod.delete, 'teams/$id/members/$userId');
  }
}
