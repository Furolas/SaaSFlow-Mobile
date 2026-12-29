import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saasflow_mobile/core/config/api_config.dart';
import 'package:saasflow_mobile/core/http/api_client.dart';
import 'package:saasflow_mobile/core/http/api_models.dart';
import 'package:saasflow_mobile/features/health/health_repository.dart';

class StubAdapter implements HttpClientAdapter {
  StubAdapter(this.respond);
  final ResponseBody Function(RequestOptions) respond;
  final calls = <RequestOptions>[];
  final bodies = <String>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    if (stream != null) bodies.add(await utf8.decoder.bind(stream).join());
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late StubAdapter adapter;
  ApiClient client(ResponseBody Function(RequestOptions) respond) {
    adapter = StubAdapter(respond);
    final api = ApiClient(
      baseUrl: 'https://example.invalid/api/v1/',
      adapter: adapter,
      readToken: () => 'test-token',
    );
    addTearDown(api.close);
    return api;
  }

  test('Health repository herkese açık API yolundan JSON okur', () async {
    final api = client((_) => ResponseBody.fromString('{"status":"UP"}', 200));
    expect((await HealthRepository(api).check()).status, 'UP');
    final call = adapter.calls.single;
    expect(call.uri.toString(), 'https://example.invalid/api/v1/health');
    expect(call.headers.containsKey('Authorization'), isFalse);
    expect(call.followRedirects, isFalse);
  });
  test('HTTP metotları, Bearer, JSON gövdesi, sorgu ve boş 204', () async {
    final api = client((_) => ResponseBody.fromString('', 204));
    for (final method in ApiMethod.values) {
      final writesBody = [
        ApiMethod.post,
        ApiMethod.put,
        ApiMethod.patch,
      ].contains(method);
      expect(
        await api.request(
          method,
          '/customers',
          query: {'search': 'A & B'},
          body: writesBody ? {'fullName': 'Test'} : null,
        ),
        isNull,
      );
      final call = adapter.calls.last;
      expect(call.method, method.name.toUpperCase());
      expect(call.headers['Authorization'], 'Bearer test-token');
      expect(call.uri.queryParameters['search'], 'A & B');
      if (writesBody) {
        expect(jsonDecode(adapter.bodies.last), {'fullName': 'Test'});
      }
    }
  });
  test('Token harici hedefe gönderilemez', () async {
    expect(
      () => apiRoot('http://example.invalid/api/v1'),
      throwsFormatException,
    );
    final api = client((_) => throw StateError('unexpected request'));
    for (final path in [
      'https://example.org',
      '//example.org',
      '../health',
      '%2e%2e/health',
    ]) {
      await expectLater(api.request(ApiMethod.get, path), throwsArgumentError);
    }
    expect(adapter.calls, isEmpty);
  });
  test('Kota ve sayfa alanları sözleşmeye göre ayrıştırılır', () {
    final page = PaginatedResponse<Quota>.fromJson({
      'items': [
        {'used': 1, 'max': 5},
      ],
      'size': 20,
      'page': 0,
      'totalElements': 1,
      'totalPages': 1,
    }, (item) => Quota.fromJson(requiredValue<JsonObject>(item)));
    expect(
      [page.page, page.size, page.totalElements, page.totalPages],
      [0, 20, 1, 1],
    );
    expect([page.items.single.used, page.items.single.max], [1, 5]);
    expect(
      () => Quota.fromJson({'used': '1', 'max': 5}),
      throwsFormatException,
    );
    expect(
      () => PaginatedResponse.fromJson({}, (v) => v),
      throwsFormatException,
    );
  });
  for (final entry in {
    400: ApiFailure.validation,
    401: ApiFailure.unauthorized,
    403: ApiFailure.forbidden,
    404: ApiFailure.notFound,
    409: ApiFailure.conflict,
    500: ApiFailure.server,
  }.entries) {
    test('HTTP ${entry.key} tipi ve alan hataları korunur', () async {
      final api = client(
        (_) => ResponseBody.fromString(
          '{"code":"TEST","message":"test-token","fieldErrors":{"fullName":"Alan gerekli"}}',
          entry.key,
        ),
      );
      await expectLater(
        api.request(ApiMethod.post, 'customers'),
        throwsA(
          isA<ApiError>()
              .having((e) => e.kind, 'kind', entry.value)
              .having((e) => e.code, 'code', 'TEST')
              .having((e) => e.fieldErrors.single.field, 'field', 'fullName')
              .having(
                (e) => e.toString(),
                'safe message',
                isNot(contains('test-token')),
              ),
        ),
      );
      expect(adapter.calls, hasLength(1));
    });
  }
  for (final type in [
    DioExceptionType.connectionError,
    DioExceptionType.receiveTimeout,
  ]) {
    test('$type sonrası yazma tekrarlanmaz', () async {
      final api = client(
        (options) => throw DioException(requestOptions: options, type: type),
      );
      await expectLater(
        api.request(ApiMethod.patch, 'auth/me'),
        throwsA(
          isA<ApiError>().having(
            (e) => e.kind,
            'kind',
            type == DioExceptionType.connectionError
                ? ApiFailure.connection
                : ApiFailure.timeout,
          ),
        ),
      );
      expect(adapter.calls, hasLength(1));
    });
  }
  test('Bozuk JSON ve yanlış health alanı güvenli hataya dönüşür', () async {
    for (final data in ['{', '{"status":0}']) {
      final api = client((_) => ResponseBody.fromString(data, 200));
      await expectLater(
        HealthRepository(api).check(),
        throwsA(
          isA<ApiError>().having(
            (e) => e.kind,
            'kind',
            ApiFailure.invalidResponse,
          ),
        ),
      );
    }
  });
}
