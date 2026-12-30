import '../../core/http/api_client.dart';
import '../../core/http/api_models.dart';
import 'models.dart';

class CustomerRepository {
  const CustomerRepository(this._client);
  final ApiClient _client;
  Future<T> _request<T>(
    ApiMethod method,
    String path,
    T Function(Object?) parse, {
    JsonObject? body,
    JsonObject? query,
  }) async {
    final data = await _client.request(method, path, body: body, query: query);
    try {
      return parse(data);
    } on FormatException {
      throw const ApiError(ApiFailure.invalidResponse);
    }
  }

  Future<PaginatedResponse<Customer>> list({
    String search = '',
    int page = 0,
    int size = 20,
  }) => _request(
    ApiMethod.get,
    'customers',
    (data) => PaginatedResponse.fromJson(
      requiredValue<JsonObject>(data),
      Customer.fromJson,
    ),
    query: {'search': search.trim(), 'page': page, 'size': size},
  );
  Future<Customer> get(String id) =>
      _request(ApiMethod.get, 'customers/$id', Customer.fromJson);
  Future<Customer> create(CustomerInput input) => _request(
    ApiMethod.post,
    'customers',
    Customer.fromJson,
    body: input.toJson(),
  );
  Future<Customer> update(String id, CustomerInput input) => _request(
    ApiMethod.put,
    'customers/$id',
    Customer.fromJson,
    body: input.toJson(),
  );
  Future<void> delete(String id) async {
    await _client.request(ApiMethod.delete, 'customers/$id');
  }

  Future<PaginatedResponse<CustomerNote>> notes(
    String id, {
    int page = 0,
    int size = 20,
  }) => _request(
    ApiMethod.get,
    'customers/$id/notes',
    (data) => PaginatedResponse.fromJson(
      requiredValue<JsonObject>(data),
      CustomerNote.fromJson,
    ),
    query: {'page': page, 'size': size},
  );
  Future<CustomerNote> addNote(String id, String text) {
    if (noteError(text) != null) throw const ApiError(ApiFailure.validation);
    return _request(
      ApiMethod.post,
      'customers/$id/notes',
      CustomerNote.fromJson,
      body: {'text': text.trim()},
    );
  }

  Future<void> deleteNote(String id, String noteId) async {
    await _client.request(ApiMethod.delete, 'customers/$id/notes/$noteId');
  }
}
