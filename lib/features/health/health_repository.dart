import '../../core/http/api_client.dart';
import '../../core/http/api_models.dart';

class HealthRepository {
  const HealthRepository(this.client);
  final ApiClient client;

  Future<HealthResponse> check() async {
    final data = await client.request(
      ApiMethod.get,
      'health',
      authenticated: false,
    );
    try {
      return HealthResponse.fromJson(data);
    } on FormatException {
      throw const ApiError(ApiFailure.invalidResponse);
    }
  }
}
