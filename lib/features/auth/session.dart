import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http/api_client.dart';
import '../../core/http/api_models.dart';
import '../../core/token_store.dart';
import 'models.dart';
import 'repository.dart';

final tokenStoreProvider = Provider((ref) => const TokenStore());
final tokenReaderProvider = Provider<TokenReader>(
  (ref) =>
      () => ref.read(sessionProvider.notifier).token,
);
final apiClientProvider = Provider((ref) {
  final client = ApiClient(
    readToken: ref.watch(tokenReaderProvider),
    onSessionError: (token, failure) =>
        ref.read(sessionProvider.notifier).handleError(token, failure),
  );
  ref.onDispose(client.close);
  return client;
});
final authRepositoryProvider = Provider(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);
final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);

enum Phase { checking, retry, signedOut, submitting, active, closing }

class SessionState {
  const SessionState(
    this.phase, {
    this.user,
    this.message,
    this.fields = const [],
  });
  final Phase phase;
  final UserProfile? user;
  final String? message;
  final List<FieldError> fields;
}

class SessionController extends Notifier<SessionState> {
  String? _token;
  String? get token => _token;
  Timer? _timer;
  bool _refreshing = false;
  TokenStore get _store => ref.read(tokenStoreProvider);
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  SessionState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _token = null;
    });
    scheduleMicrotask(() {
      if (ref.mounted) restore();
    });
    return const SessionState(Phase.checking);
  }

  void _activate(String value, DateTime expiry) {
    final remaining = expiry.difference(DateTime.now());
    if (remaining <= Duration.zero) throw const FormatException();
    _token = value;
    _timer?.cancel();
    _timer = Timer(
      remaining,
      () => _clear(ApiFailure.unauthorized.description),
    );
  }

  Future<void> restore() async {
    if (state.phase != Phase.checking && state.phase != Phase.retry) return;
    state = const SessionState(Phase.checking);
    try {
      final saved = await _store.read();
      if (!ref.mounted) return;
      if (saved == null) {
        state = const SessionState(Phase.signedOut);
        return;
      }
      _activate(saved, tokenExpiry(saved));
      final profile = await _repo.me();
      if (_token == saved) state = SessionState(Phase.active, user: profile);
    } on FormatException {
      await _clear(ApiFailure.unauthorized.description);
    } on ApiError catch (e) {
      if (_token == null) return;
      if (e.kind == ApiFailure.unauthorized) {
        await _clear(e.kind.description);
      } else {
        state = SessionState(Phase.retry, message: e.kind.description);
      }
    } on Exception {
      state = const SessionState(
        Phase.retry,
        message: 'Güvenli depoya erişilemedi.',
      );
    }
  }

  Future<void> submit(LoginRequest request) async {
    if (state.phase != Phase.signedOut) return;
    state = const SessionState(Phase.submitting);
    try {
      final session = request is RegisterRequest
          ? await _repo.register(request)
          : await _repo.login(request);
      final expiry = tokenExpiry(session.accessToken);
      if (session.expiresIn <= 0 || !expiry.isAfter(DateTime.now())) {
        throw const FormatException();
      }
      await _store.write(session.accessToken);
      if (!ref.mounted) return;
      _activate(session.accessToken, expiry);
      state = SessionState(Phase.active, user: session.user);
    } on ApiError catch (e) {
      state = SessionState(
        Phase.signedOut,
        fields: e.fieldErrors,
        message: switch (e.kind) {
          ApiFailure.unauthorized => 'E-posta veya parola hatalı.',
          ApiFailure.conflict => 'Bu e-posta adresi zaten kayıtlı.',
          _ => e.kind.description,
        },
      );
    } on FormatException {
      await _clear(ApiFailure.invalidResponse.description);
    } on Exception {
      await _clear('Oturum güvenli depoya kaydedilemedi.');
    }
  }

  void resetForm() {
    if (state.phase == Phase.signedOut) {
      state = const SessionState(Phase.signedOut);
    }
  }

  Future<void> handleError(String value, ApiFailure failure) async {
    if (value != _token || state.phase == Phase.closing) return;
    if (failure == ApiFailure.unauthorized) {
      await _clear(failure.description);
      return;
    }
    await revalidate(message: failure.description);
  }

  Future<void> revalidate({String? message}) async {
    if (_refreshing || state.phase != Phase.active) return;
    final prior = state.user;
    final value = _token;
    _refreshing = true;
    try {
      final profile = await _repo.me();
      if (_token == value &&
          state.phase == Phase.active &&
          state.user == prior) {
        state = SessionState(Phase.active, user: profile, message: message);
      }
    } on ApiError {
      if (_token == value &&
          state.phase == Phase.active &&
          state.user == prior) {
        state = SessionState(
          Phase.active,
          user: state.user,
          message: [?message, 'İzinler yenilenemedi.'].join(' '),
        );
      }
    } finally {
      _refreshing = false;
    }
  }

  Future<void> rename(UserProfile expected, String value) async {
    final name = value.trim();
    if (state.phase != Phase.active ||
        state.user != expected ||
        !expected.permissions.containsAll(['profile.read', 'profile.update'])) {
      throw const ApiError(ApiFailure.forbidden);
    }
    if (name.length < 3 || name.length > 150) {
      throw const ApiError(ApiFailure.validation);
    }
    final token = _token;
    final updated = await _repo.updateName(name);
    if (!ref.mounted ||
        state.phase != Phase.active ||
        token != _token ||
        state.user?.id != expected.id ||
        state.user?.companyId != expected.companyId) {
      return;
    }
    if (updated.id != expected.id || updated.companyId != expected.companyId) {
      throw const ApiError(ApiFailure.invalidResponse);
    }
    state = SessionState(Phase.active, user: updated);
  }

  Future<void> logout() async {
    if (state.phase != Phase.active && state.phase != Phase.retry) return;
    _timer?.cancel();
    state = const SessionState(Phase.closing);
    String? warning;
    try {
      if (_token != null) {
        await _repo.logout();
      } else {
        warning = 'Sunucuda çıkış doğrulanamadı.';
      }
    } on ApiError {
      warning = 'Bu cihazdan çıkış yapıldı. Sunucuda çıkış doğrulanamadı. Diğer cihazlarda oturum açık kalmış olabilir.';
    } finally {
      await _clear(warning);
    }
  }

  Future<void> _clear(String? message) async {
    _timer?.cancel();
    _token = null;
    state = const SessionState(Phase.checking);
    try {
      await _store.delete();
    } on Exception {
      message = '${message ?? ""} Güvenli depodaki oturum silinemedi.';
    }
    if (ref.mounted) state = SessionState(Phase.signedOut, message: message);
  }
}
