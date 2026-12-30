import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saasflow_mobile/app/app.dart';
import 'package:saasflow_mobile/app/components.dart';
import 'package:saasflow_mobile/core/http/api_client.dart';
import 'package:saasflow_mobile/core/http/api_models.dart';
import 'package:saasflow_mobile/core/token_store.dart';
import 'package:saasflow_mobile/features/auth/auth_screen.dart';
import 'package:saasflow_mobile/features/auth/models.dart';
import 'package:saasflow_mobile/features/auth/session.dart';

import 'api_layer_test.dart' show StubAdapter;

String jwt(int seconds) {
  final exp = DateTime.now().millisecondsSinceEpoch ~/ 1000 + seconds;
  return 'header.${base64Url.encode(utf8.encode(jsonEncode({'exp': exp})))}.signature';
}

final profile = {
  'id': 'u',
  'companyId': 'c',
  'companyName': 'Firma',
  'fullName': 'Test Ad',
  'email': 'a@b.co',
  'role': 'OWNER',
  'permissions': ['profile.read', 'customers.read'],
};
final session = {'accessToken': jwt(1800), 'expiresIn': 1800, 'user': profile};
const login = LoginRequest('a@b.co', '12345678');
const store = TokenStore();

class Harness {
  Harness() {
    adapter = StubAdapter((options) {
      if (offline) {
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'offline',
        );
      }
      if (status != null) return ResponseBody.fromString('{}', status!);
      if (options.path == 'auth/logout') {
        return ResponseBody.fromString('', 204);
      }
      if (options.path == 'auth/me') {
        return ResponseBody.fromString(jsonEncode(profile), 200);
      }
      if (options.path == 'teams') return ResponseBody.fromString('{}', 403);
      return ResponseBody.fromString(
        jsonEncode(session),
        options.path == 'auth/register' ? 201 : 200,
      );
    });
    container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWith((ref) {
          final client = ApiClient(
            baseUrl: 'https://example.invalid/api/v1',
            adapter: adapter,
            readToken: ref.watch(tokenReaderProvider),
            onSessionError: controller.handleError,
          );
          ref.onDispose(client.close);
          return client;
        }),
      ],
    );
    addTearDown(container.dispose);
  }
  late final ProviderContainer container;
  late final StubAdapter adapter;
  int? status;
  bool offline = false;
  SessionController get controller => container.read(sessionProvider.notifier);
  SessionState get state => container.read(sessionProvider);
  Future<void> start() async {
    expect(state.phase, Phase.checking);

    while (state.phase == Phase.checking) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const RouterApp()),
    );
    await tester.pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  testWidgets(
    'Geri yükleme sürerken içerik gizli, yetkisiz derin bağlantı kapalı',
    (tester) async {
      await store.write(jwt(600));
      final h = Harness();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: h.container,
          child: const RouterApp(),
        ),
      );
      expect(find.byType(AppBottomNavigation), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Customers'), findsOneWidget);
      h.container.read(routerProvider).go('/teams');
      await tester.pumpAndSettle();
      expect(find.text('Erişim izniniz yok'), findsOneWidget);
      final logout = h.controller.logout();
      await tester.pumpAndSettle();
      await logout;
      expect(find.text('Giriş yap'), findsOneWidget);
    },
  );

  testWidgets('Süre dolunca açık ekran ve yerel oturum temizlenir', (
    tester,
  ) async {
    await store.write(jwt(10));
    final h = Harness();
    await h.open(tester);
    expect(h.state.phase, Phase.active);
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    expect(find.text('Giriş yap'), findsOneWidget);
    expect(await store.read(), isNull);
  });

  test('DTO alanları ve Session JSON dönüşümü', () {
    expect(AuthSession.fromJson(session).toJson(), session);
    expect(login.toJson(), {'email': 'a@b.co', 'password': '12345678'});
    expect(
      () => UserProfile.fromJson({
        ...profile,
        'permissions': [1],
      }),
      throwsFormatException,
    );
  });
  test('UTF-8 parola sınırları', () {
    expect(validatePassword('1234567'), isNotNull);
    expect(validatePassword('ş' * 4), isNull);
    expect(validatePassword('ş' * 36), isNull);
    expect(validatePassword('${'ş' * 36}a'), isNotNull);
  });
  test(
    'Çıkıştan sonra korumalı yazma ağa gitmez, eski 401 yeni oturumu kapatmaz',
    () async {
      final old = jwt(600);
      await store.write(old);
      final h = Harness();
      await h.start();
      await h.controller.logout();
      final count = h.adapter.calls.length;
      await expectLater(
        h.container
            .read(apiClientProvider)
            .request(ApiMethod.delete, 'customers/c1'),
        throwsA(
          isA<ApiError>().having(
            (e) => e.kind,
            'kind',
            ApiFailure.unauthorized,
          ),
        ),
      );
      expect(h.adapter.calls.length, count);
      await h.controller.submit(login);
      await h.controller.handleError(old, ApiFailure.unauthorized);
      expect(h.state.phase, Phase.active);
      expect(await store.read(), session['accessToken']);
    },
  );
  test('Giriş, güvenli depo ve çıkış', () async {
    final h = Harness();
    await h.start();
    await h.controller.submit(login);
    expect(h.state.user?.id, 'u');
    expect(await store.read(), session['accessToken']);
    expect(
      h.adapter.calls.single.headers.containsKey('Authorization'),
      isFalse,
    );
    await h.controller.logout();
    expect(h.adapter.calls.last.path, 'auth/logout');
    expect(
      h.adapter.calls.last.headers['Authorization'],
      'Bearer ${session['accessToken']}',
    );
    expect(h.controller.token, isNull);
    expect(await store.read(), isNull);
    expect(h.state.phase, Phase.signedOut);
  });
  test('Kayıt yanıtı ile oturum açılır, tekrar gönderilmez', () async {
    final h = Harness();
    await h.start();
    await h.controller.submit(
      const RegisterRequest('Firma', 'Test Ad', 'a@b.co', '12345678'),
    );
    expect(h.adapter.calls.single.path, 'auth/register');
    expect(jsonDecode(h.adapter.bodies.single), {
      ...login.toJson(),
      'companyName': 'Firma',
      'fullName': 'Test Ad',
    });
    expect(h.state.user?.role, 'OWNER');
  });
  test('Açılışta ağ hatası tokenı korur, tekrar /me çağırır', () async {
    await store.write(jwt(600));
    final h = Harness()..offline = true;
    await h.start();
    expect(h.state.phase, Phase.retry);
    expect(await store.read(), isNotNull);
    h.offline = false;
    await h.controller.restore();
    expect(h.adapter.calls.last.path, 'auth/me');
    expect(h.state.user?.permissions, contains('customers.read'));
  });
  test('Süresi dolmuş veya bozuk token API çağrılmadan silinir', () async {
    for (final token in [jwt(-1), 'broken']) {
      await store.write(token);
      final h = Harness();
      await h.start();
      expect(h.adapter.calls, isEmpty);
      expect(await store.read(), isNull);
    }
  });
  test('Korumalı 401 belleği ve depoyu temizler', () async {
    await store.write(jwt(600));
    final h = Harness();
    await h.start();
    h.status = 401;
    await expectLater(
      h.container.read(apiClientProvider).request(ApiMethod.get, 'customers'),
      throwsA(isA<ApiError>()),
    );
    expect(h.state.user, isNull);
    expect(await store.read(), isNull);
  });
  test('403 profili yeniler, ikinci 403 döngü oluşturmaz', () async {
    await store.write(jwt(600));
    final h = Harness();
    await h.start();
    for (final code in [null, 403]) {
      h.status = code;
      await expectLater(
        h.container.read(apiClientProvider).request(ApiMethod.get, 'teams'),
        throwsA(isA<ApiError>()),
      );
      expect(h.state.phase, Phase.active);
      expect(h.state.message, contains('yetkiniz'));
      expect(h.adapter.calls.last.path, 'auth/me');
    }
    expect(h.adapter.calls.length, 5);
    expect(await store.read(), isNotNull);
  });
  test('Çevrimdışı çıkış yerel veriyi siler ve uyarır', () async {
    await store.write(jwt(600));
    final h = Harness();
    await h.start();
    h.offline = true;
    await h.controller.logout();
    expect(await store.read(), isNull);
    expect(h.state.message, contains('doğrulanamadı'));
  });
  test('Dört rol için rota ve menü gerçek izinleri izler', () {
    for (final role in ['OWNER', 'ADMIN', 'EMPLOYEE', 'VIEWER']) {
      final user = UserProfile.fromJson({...profile, 'role': role});
      final active = SessionState(Phase.active, user: user);
      expect(redirect(active, Uri.parse('/teams')), '/denied');
      expect(redirect(active, Uri.parse('/')), '/customers');
      expect(destinations(user), [
        AppDestination.customers,
        AppDestination.more,
      ]);
    }
    expect(
      redirect(const SessionState(Phase.signedOut), Uri.parse('/more')),
      '/login',
    );
  });
  testWidgets('Giriş doğrulama, yükleme ve yanlış parola', (tester) async {
    final h = Harness()..status = 401;
    await h.open(tester);
    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();
    expect(find.text('E-posta adresinizi girin.'), findsOneWidget);
    expect(h.adapter.calls, isEmpty);
    await tester.enterText(find.byType(TextFormField).first, login.email);
    await tester.enterText(find.byType(TextFormField).last, login.password);
    final pending = h.controller.submit(login);
    expect(h.state.phase, Phase.submitting);
    await tester.pumpAndSettle();
    await pending;
    expect(find.text('E-posta veya parola hatalı.'), findsOneWidget);
    expect(await store.read(), isNull);
  });
  testWidgets('Kayıt alanları, parola tekrarı ve 409 taslağı', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final h = Harness()..status = 409;
    await h.open(tester);
    await tester.tap(find.text('Kayıt ol'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    for (final (i, text) in ['AB', 'Ad', 'bad', 'şş', 'xx'].indexed) {
      await tester.enterText(fields.at(i), text);
    }
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('Parolalar eşleşmiyor.'), findsOneWidget);
    expect(find.text('3–100 karakter girin.'), findsOneWidget);
    expect(find.text('Geçerli bir e-posta adresi girin.'), findsOneWidget);
    expect(h.adapter.calls, isEmpty);
    for (final (i, text) in [
      'Firma',
      'Test Ad',
      login.email,
      login.password,
      login.password,
    ].indexed) {
      await tester.enterText(fields.at(i), text);
    }
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('Bu e-posta adresi zaten kayıtlı.'), findsOneWidget);
    expect(find.text('Firma'), findsOneWidget);
  });
  testWidgets('Girişten sonra izinli liste, More ve onaylı çıkış', (
    tester,
  ) async {
    final h = Harness();
    await h.open(tester);
    await tester.enterText(find.byType(TextFormField).first, login.email);
    await tester.enterText(find.byType(TextFormField).last, login.password);
    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Dashboard'), findsNothing);
    expect(find.byTooltip('Customers'), findsOneWidget);
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Takımlar'), findsNothing);
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    expect(find.textContaining('diğer cihazlardaki'), findsOneWidget);
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('Giriş yap'), findsOneWidget);
  });
}
