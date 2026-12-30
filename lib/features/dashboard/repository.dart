import '../../core/http/api_client.dart';
import '../../core/http/api_models.dart';
import 'dashboard.dart';

class DashboardRepository {
  const DashboardRepository(this._client);
  final ApiClient _client;

  Future<Dashboard> fetch() async {
    final response = await _client.request(ApiMethod.get, 'dashboard');
    try {
      return Dashboard.fromJson(response);
    } on FormatException {
      throw const ApiError(ApiFailure.invalidResponse);
    }
  }
}
