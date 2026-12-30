import 'dart:convert';
import 'dart:async';

import 'package:dio/dio.dart';

import '../config/api_config.dart';
import 'api_models.dart';

typedef TokenReader = FutureOr<String?> Function();

enum ApiMethod { get, post, put, patch, delete }

class ApiClient {
  ApiClient({
    String baseUrl = apiBaseUrl,
    this.readToken,
    this.onSessionError,
    HttpClientAdapter? adapter,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: apiRoot(baseUrl).toString(),
           connectTimeout: const Duration(seconds: 20),
           receiveTimeout: const Duration(seconds: 90),
           sendTimeout: const Duration(seconds: 30),
           followRedirects: false,
           responseType: ResponseType.plain,
           contentType: Headers.jsonContentType,
           headers: {'Accept': Headers.jsonContentType},
         ),
       ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }
  final Dio _dio;
  final TokenReader? readToken;
  final Future<void> Function(String token, ApiFailure failure)? onSessionError;

  Future<Object?> request(
    ApiMethod method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool authenticated = true,
    CancelToken? cancelToken,
  }) async {
    // Endpoint segments are static names or API identifiers. Query values use Dio encoding.
    if (!RegExp(r'^/?[a-zA-Z0-9_-]+(?:/[a-zA-Z0-9_-]+)*$').hasMatch(path)) {
      throw ArgumentError('Geçersiz API yolu.');
    }
    final token = authenticated ? await readToken?.call() : null;
    if (authenticated && (token == null || token.trim().isEmpty)) {
      throw const ApiError(ApiFailure.unauthorized);
    }
    try {
      final result = await _dio.request<String>(
        path.replaceFirst(RegExp('^/'), ''),
        data: body,
        queryParameters: query,
        cancelToken: cancelToken,
        options: Options(
          method: method.name.toUpperCase(),
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      if (result.statusCode == 204) return null;
      return jsonDecode(result.data ?? '');
    } on FormatException {
      throw const ApiError(ApiFailure.invalidResponse);
    } on DioException catch (e) {
      if (e.response case final response?) {
        Object? data;
        try {
          data = jsonDecode(response.data is String ? response.data : '');
        } on FormatException {
          /* HTML or empty gateway response */
        }
        final error = ApiError.fromResponse(response.statusCode, data);
        if (token != null &&
            (error.kind == ApiFailure.unauthorized ||
                error.kind == ApiFailure.forbidden)) {
          await onSessionError?.call(token, error.kind);
        }
        throw error;
      }
      throw ApiError(switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => ApiFailure.timeout,
        DioExceptionType.cancel => ApiFailure.cancelled,
        _ => ApiFailure.connection,
      });
    }
  }

  void close() => _dio.close(force: true);
}
