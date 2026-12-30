import '../../core/http/api_client.dart';
import '../../core/http/api_models.dart';
import 'models.dart';

class LeadRepository {
  const LeadRepository(this._client);
  final ApiClient _client;

  Future<T> _request<T>(
    ApiMethod method,
    String path,
    T Function(Object?) parse, {
    JsonObject? body,
    JsonObject? query,
  }) async {
    final response = await _client.request(
      method,
      path,
      body: body,
      query: query,
    );
    try {
      return parse(response);
    } on FormatException {
      throw const ApiError(ApiFailure.invalidResponse);
    }
  }

  Future<PaginatedResponse<T>> _page<T>(
    String path,
    T Function(Object?) parse,
    int page,
    int size, {
    LeadStatus? status,
  }) => _request(
    ApiMethod.get,
    path,
    (raw) => PaginatedResponse.fromJson(requiredValue<JsonObject>(raw), parse),
    query: {
      if (status != null) 'status': status.code,
      'page': page,
      'size': size,
    },
  );

  Future<PaginatedResponse<Lead>> list({
    LeadStatus? status,
    int page = 0,
    int size = 20,
  }) => _page('leads', Lead.fromJson, page, size, status: status);
  Future<Lead> get(String id) =>
      _request(ApiMethod.get, 'leads/$id', Lead.fromJson);
  Future<Lead> save(LeadInput input, {String? id}) {
    if (!input.valid) throw const ApiError(ApiFailure.validation);
    return _request(
      id == null ? ApiMethod.post : ApiMethod.put,
      id == null ? 'leads' : 'leads/$id',
      Lead.fromJson,
      body: input.toJson(),
    );
  }

  Future<Lead> status(String id, LeadStatusUpdate update) => _request(
    ApiMethod.patch,
    'leads/$id/status',
    Lead.fromJson,
    body: update.toJson(),
  );
  Future<void> delete(String id) async {
    await _client.request(ApiMethod.delete, 'leads/$id');
  }

  Future<PaginatedResponse<LeadActivity>> activities(
    String id, {
    int page = 0,
    int size = 20,
  }) => _page('leads/$id/activities', LeadActivity.fromJson, page, size);
  Future<LeadActivity> addActivity(String id, String text) {
    if (activityError(text) != null) {
      throw const ApiError(ApiFailure.validation);
    }
    return _request(
      ApiMethod.post,
      'leads/$id/activities',
      LeadActivity.fromJson,
      body: {'text': text.trim()},
    );
  }

  Future<PaginatedResponse<Assignee>> users(int page) =>
      _page('users', Assignee.fromJson, page, 20);
}
