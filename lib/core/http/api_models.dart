typedef JsonObject = Map<String, dynamic>;

T requiredValue<T>(Object? value) {
  if (value is T) return value;
  throw const FormatException('Beklenmeyen API yanıtı.');
}

class HealthResponse {
  const HealthResponse(this.status);
  final String status;
  factory HealthResponse.fromJson(Object? data) => HealthResponse(
    requiredValue<String>(requiredValue<JsonObject>(data)['status']),
  );
}

class Quota {
  const Quota(this.used, this.max);
  final int used, max;
  factory Quota.fromJson(JsonObject json) =>
      Quota(requiredValue<int>(json['used']), requiredValue<int>(json['max']));
}

class PaginatedResponse<T> {
  const PaginatedResponse._(
    this.items,
    this.page,
    this.size,
    this.totalElements,
    this.totalPages,
  );
  final List<T> items;
  final int page, size, totalElements, totalPages;
  factory PaginatedResponse.fromJson(
    JsonObject json,
    T Function(Object?) parse,
  ) => PaginatedResponse._(
    List<T>.unmodifiable(requiredValue<List>(json['items']).map(parse)),
    requiredValue<int>(json['page']),
    requiredValue<int>(json['size']),
    requiredValue<int>(json['totalElements']),
    requiredValue<int>(json['totalPages']),
  );
}

class FieldError {
  const FieldError(this.field, this.message);
  final String field, message;
}

enum ApiFailure {
  validation('Girdiğiniz alanları kontrol edin.'),
  unauthorized('Oturum geçersiz veya süresi dolmuş.'),
  forbidden('Bu işlem için yetkiniz yok.'),
  notFound('Kayıt bulunamadı.'),
  conflict('Kayıt çakışması veya kota sınırı nedeniyle işlem tamamlanamadı.'),
  server('Sunucu isteği tamamlayamadı.'),
  connection('Sunucuya ulaşılamadı. Bağlantınızı kontrol edin.'),
  timeout(
    'Sunucunun yanıtı gecikti. Hizmet ilk açılışta biraz zaman alabilir.',
  ),
  invalidResponse('Sunucudan beklenmeyen bir yanıt alındı.'),
  cancelled('İstek iptal edildi.');

  const ApiFailure(this.description);
  final String description;
}

class ApiError implements Exception {
  const ApiError(
    this.kind, {
    this.statusCode,
    this.code,
    this.message,
    this.fieldErrors = const [],
  });
  final ApiFailure kind;
  final int? statusCode;
  final String? code, message;
  final List<FieldError> fieldErrors;

  factory ApiError.fromResponse(int? status, Object? data) {
    final kind = switch (status) {
      400 => ApiFailure.validation,
      401 => ApiFailure.unauthorized,
      403 => ApiFailure.forbidden,
      404 => ApiFailure.notFound,
      409 => ApiFailure.conflict,
      int s when s >= 500 => ApiFailure.server,
      _ => ApiFailure.invalidResponse,
    };
    final json = data is JsonObject ? data : const <String, dynamic>{};
    final fields = json['fieldErrors'];
    return ApiError(
      kind,
      statusCode: status,
      code: json['code'] is String ? json['code'] : null,
      message: json['message'] is String ? json['message'] : null,
      fieldErrors: List.unmodifiable([
        if (fields is JsonObject)
          for (final entry in fields.entries)
            if (entry.value is String) FieldError(entry.key, entry.value),
      ]),
    );
  }

  @override
  String toString() => kind.description;
}
