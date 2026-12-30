import '../../core/http/api_client.dart';
import '../../core/http/api_models.dart';
import 'models.dart';

class AuthRepository {
  const AuthRepository(this.client);
  final ApiClient client;

  Future<AuthSession> login(LoginRequest request) =>
      _start('auth/login', request.toJson());
  Future<AuthSession> register(RegisterRequest request) =>
      _start('auth/register', request.toJson());

  Future<AuthSession> _start(String path, JsonObject body) async {
    try {
      return AuthSession.fromJson(
        await client.request(
          ApiMethod.post,
          path,
          body: body,
          authenticated: false,
        ),
      );
    } on FormatException {
      throw const ApiError(ApiFailure.invalidResponse);
    }
  }

  Future<UserProfile> me() async {
    try {
      return UserProfile.fromJson(
        await client.request(ApiMethod.get, 'auth/me'),
      );
    } on FormatException {
      throw const ApiError(ApiFailure.invalidResponse);
    }
  }

  Future<UserProfile> updateName(String name) async {
    try {
      return UserProfile.fromJson(
        await client.request(
          ApiMethod.patch,
          'auth/me',
          body: {'fullName': name},
        ),
      );
    } on FormatException {
      throw const ApiError(ApiFailure.invalidResponse);
    }
  }

  Future<void> logout() async {
    await client.request(ApiMethod.post, 'auth/logout');
  }
}
