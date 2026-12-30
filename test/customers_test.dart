import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saasflow_mobile/app/app.dart';
import 'package:saasflow_mobile/app/components.dart';
import 'package:saasflow_mobile/core/http/api_client.dart';
import 'package:saasflow_mobile/core/http/api_models.dart';
import 'package:saasflow_mobile/features/auth/session.dart';
import 'package:saasflow_mobile/features/customers/models.dart';
import 'package:saasflow_mobile/features/customers/providers.dart';
import 'package:saasflow_mobile/features/customers/repository.dart';
import 'package:saasflow_mobile/features/dashboard/providers.dart';

import 'api_layer_test.dart' show StubAdapter;
import 'dashboard_test.dart' show TestSession, response;

const date = '2026-01-10T11:00:00.000Z';
const customer = {
  'id': 'c1',
  'fullName': 'Ada Test',
  'email': null,
  'phone': null,
  'createdAt': date,
  'updatedAt': date,
};
const note = {
  'id': 'n1',
  'text': 'İlk not',
  'authorId': 'test',
  'createdAt': date,
};
const permissions = [
  'customers.read',
  'customers.create',
  'customers.update',
  'customers.delete',
  'notes.read',
  'notes.create',
  'notes.delete',
];
const account = (company: 'company', user: 'test');
const key = (account: account, id: 'c1');

class Fixture {
  Fixture({List<String> grants = permissions}) {
    adapter = StubAdapter(respond);
    client = ApiClient(
      baseUrl: 'https://example.invalid/api/v1',
      adapter: adapter,
      readToken: () => 'fixture',
    );
    container = ProviderContainer(
      overrides: [
        sessionProvider.overrideWith(() => TestSession(grants)),
        apiClientProvider.overrideWithValue(client),
      ],
    );
    addTearDown(client.close);
    addTearDown(container.dispose);
  }
  late final StubAdapter adapter;
  late final ApiClient client;
  late final ProviderContainer container;
  JsonObject? record = {...customer};
  JsonObject? entry = {...note};
  String? conflict;
  bool fail = false;
  bool multiple = false;
  TestSession get session =>
      container.read(sessionProvider.notifier) as TestSession;
  Iterable<RequestOptions> get writes =>
      adapter.calls.where((r) => r.method != 'GET');

  ResponseBody respond(RequestOptions request) {
    ResponseBody json(Object? body, [int status = 200]) =>
        ResponseBody.fromString(jsonEncode(body), status);
    if (fail) return json({}, 500);
    if (conflict != null && request.method != 'GET') {
      return json({'code': conflict}, 409);
    }
    final query = request.queryParameters;
    final page = query['page'] ?? 0;
    ResponseBody list(Object? item) => json({
      'items': [?item],
      'page': page,
      'size': 20,
      'totalPages': multiple
          ? 2
          : item == null
          ? 0
          : 1,
      'totalElements': multiple
          ? 21
          : item == null
          ? 0
          : 1,
    });
    switch ('${request.method} ${request.path}') {
      case 'GET dashboard':
        return json(response());
      case 'GET customers':
        return list(query['search'] == 'yok' ? null : record);
      case 'GET customers/c1':
        return json(record, record == null ? 404 : 200);
      case 'POST customers':
      case 'PUT customers/c1':
        record = {...customer, ...request.data as JsonObject};
        return json(record, request.method == 'POST' ? 201 : 200);
      case 'DELETE customers/c1':
        record = null;
        return ResponseBody.fromString('', 204);
      case 'GET customers/c1/notes':
        return list(entry);
      case 'POST customers/c1/notes':
        entry = {...note, ...request.data as JsonObject};
        return json(entry, 201);
      case 'DELETE customers/c1/notes/n1':
        entry = null;
        return ResponseBody.fromString('', 204);
      default:
        throw StateError('Unexpected path');
    }
  }

  Future<void> open(WidgetTester t, {String? path}) async {
    await t.pumpWidget(
      UncontrolledProviderScope(container: container, child: const RouterApp()),
    );
    await t.pumpAndSettle();
    if (path != null) {
      container.read(routerProvider).go(path);
      await t.pumpAndSettle();
    }
  }
}

Future<void> tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

void main() {
  test('Müşteri, nullable alanlar, not ve UTC dönüşümü', () {
    expect(Customer.fromJson(customer).toJson(), customer);
    expect(CustomerNote.fromJson(note).toJson(), note);
    expect(CustomerInput('  Ada Test  ', email: ' ', phone: '').toJson(), {
      'fullName': 'Ada Test',
      'email': null,
      'phone': null,
    });
    expect(
      () => Customer.fromJson({...customer, 'createdAt': 'x'}),
      throwsFormatException,
    );
  });
  test('Form ve not sınırları', () {
    for (final raw in ['  ab ', 'a' * 151]) {
      expect(customerFieldError('fullName', raw), isNotNull);
    }
    for (final raw in ['Ada', 'a' * 150]) {
      expect(customerFieldError('fullName', raw), isNull);
    }
    for (final raw in ['abc', 'a..b@example.org', '${'x' * 250}@a.com']) {
      expect(customerFieldError('email', raw), isNotNull);
    }
    for (final n in [0, 9, 10, 20, 21]) {
      expect(
        customerFieldError('phone', '1' * n),
        n == 9 || n == 21 ? isNotNull : isNull,
      );
    }
    expect(noteError(' \n '), isNotNull);
    expect(noteError('x' * 1000), isNull);
    expect(noteError('x' * 1001), isNotNull);
  });
  test('Sekiz uç, tam PUT gövdesi, null alanlar ve sayfalama', () async {
    final f = Fixture();
    final repo = CustomerRepository(f.client);
    await repo.list(search: ' Ada + ', page: 1);
    expect(f.adapter.calls.single.queryParameters, {
      'search': 'Ada +',
      'page': 1,
      'size': 20,
    });
    final input = CustomerInput('Ada Test', phone: '0123456789');
    await repo.create(input);
    await repo.get('c1');
    await repo.update('c1', input);
    await repo.notes('c1', page: 2);
    expect(f.adapter.calls.last.queryParameters, {'page': 2, 'size': 20});
    await repo.addNote('c1', ' Not ');
    await repo.deleteNote('c1', 'n1');
    await repo.delete('c1');
    expect(f.adapter.calls.map((c) => c.method), [
      'GET',
      'POST',
      'GET',
      'PUT',
      'GET',
      'POST',
      'DELETE',
      'DELETE',
    ]);
    expect(f.adapter.bodies.map(jsonDecode), [
      input.toJson(),
      input.toJson(),
      {'text': 'Not'},
    ]);
  });
  test('Yazar ve yönetici için bile silme izni gerekir', () async {
    final f = Fixture();
    final other = CustomerNote.fromJson({...note, 'authorId': 'other'});
    final actions = f.container.read(customerActionsProvider);
    for (final role in ['OWNER', 'ADMIN', 'EMPLOYEE', 'VIEWER']) {
      f.session.updateProfile({
        'role': role,
        'permissions': role == 'VIEWER' ? ['notes.read'] : permissions,
      });
      final user = f.container.read(sessionProvider).user!;
      expect(other.canDelete(user), role == 'OWNER' || role == 'ADMIN');
      expect(CustomerNote.fromJson(note).canDelete(user), role != 'VIEWER');
      if (role == 'EMPLOYEE') {
        await expectLater(
          actions.deleteNote(key, other),
          throwsA(isA<ApiError>()),
        );
      }
    }
    f.session.updateProfile({
      'role': 'OWNER',
      'permissions': ['customers.read'],
    });
    await expectLater(actions.delete(key), throwsA(isA<ApiError>()));
    expect(f.writes, isEmpty);
  });
  test('Yazma sonrasında liste, detay ve Dashboard yeniden okunur', () async {
    final f = Fixture(grants: [...permissions, 'dashboard.read']);
    final container = f.container;
    container.listen(dashboardProvider, (_, _) {});
    container.listen(
      customersProvider((account: account, search: '', page: 0)),
      (_, _) {},
    );
    container.listen(customerProvider(key), (_, _) {});
    await container.pump();
    await container.read(customerProvider(key).future);
    await container.read(
      customersProvider((account: account, search: '', page: 0)).future,
    );
    await container
        .read(customerActionsProvider)
        .save(account, CustomerInput('Yeni Ad'), id: 'c1');
    await container.pump();
    await container.read(customerProvider(key).future);
    await container.read(
      customersProvider((account: account, search: '', page: 0)).future,
    );
    for (final path in ['dashboard', 'customers', 'customers/c1']) {
      expect(
        f.adapter.calls.where((r) => r.path == path && r.method == 'GET'),
        hasLength(2),
        reason: path,
      );
    }
    expect(
      container.read(customerProvider(key)).requireValue.fullName,
      'Yeni Ad',
    );
  });
  testWidgets('Arama gecikmesi, sayfa sıfırlama ve eşleşmeyen sonuç', (
    t,
  ) async {
    final f = Fixture()..multiple = true;
    await f.open(t);
    await tap(t, find.byTooltip('Sonraki sayfa'));
    expect(f.adapter.calls.last.queryParameters['page'], 1);
    await t.enterText(find.byType(TextField), 'yo');
    await t.pump(const Duration(milliseconds: 200));
    await t.enterText(find.byType(TextField), 'yok');
    await t.pump(const Duration(milliseconds: 330));
    expect(f.adapter.calls, hasLength(2));
    await t.pump(const Duration(milliseconds: 30));
    await t.pumpAndSettle();
    expect(f.adapter.calls.last.queryParameters, {
      'page': 0,
      'search': 'yok',
      'size': 20,
    });
    expect(find.byType(EmptyState), findsOneWidget);
  });
  testWidgets('İlk yükleme, sunucu hatası ve tekrar deneme', (t) async {
    final f = Fixture()..fail = true;
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: f.container,
        child: const RouterApp(),
      ),
    );
    expect(find.byType(LoadingState), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.byType(ErrorState), findsOneWidget);
    f.fail = false;
    await tap(t, find.text('Tekrar dene'));
    expect(find.text('Ada Test'), findsOneWidget);
  });
  testWidgets('Kota ve çakışmada taslak korunur, başarılı POST detayı açar', (
    t,
  ) async {
    final f = Fixture()..conflict = 'QUOTA_EXCEEDED';
    await f.open(t);
    await tap(t, find.byTooltip('Yeni müşteri'));
    await tap(t, find.text('Kaydet'));
    expect(find.textContaining('3–150'), findsOneWidget);
    expect(f.writes, isEmpty);
    await t.enterText(find.byType(TextFormField).first, 'Yeni Kişi');
    await tap(t, find.text('Kaydet'));
    expect(find.textContaining('kotanız doldu'), findsOneWidget);
    expect(f.writes, hasLength(1));
    f.conflict = 'CONFLICT';
    await tap(t, find.text('Kaydet'));
    expect(find.textContaining('Kayıt çakışması'), findsOneWidget);
    expect(find.text('Yeni Kişi'), findsOneWidget);
    f.conflict = null;
    await tap(t, find.text('Kaydet'));
    expect(find.text('Müşteri detayı'), findsOneWidget);
    expect(f.record?['fullName'], 'Yeni Kişi');
    expect(f.writes, hasLength(3));
  });
  testWidgets('Detaydan düzenleme ve PUT sonrası yeni ad', (t) async {
    final f = Fixture();
    await f.open(t);
    await tap(t, find.text('Ada Test'));
    await tap(t, find.text('Düzenle'));
    expect(find.text('Ada Test'), findsOneWidget);
    await t.enterText(find.byType(TextFormField).first, 'Yeni Ad');
    await tap(t, find.text('Kaydet'));
    expect(f.writes.single.method, 'PUT');
    expect(find.text('Müşteri detayı'), findsOneWidget);
    expect(find.text('Yeni Ad'), findsOneWidget);
  });
  testWidgets('Silme iptali, bağlı fırsat 409 ve onaylı silme', (t) async {
    final f = Fixture()..conflict = 'CONFLICT';
    await f.open(t, path: '/customers/c1');
    await tap(t, find.text('Sil'));
    await tap(t, find.text('Vazgeç'));
    expect(f.writes, isEmpty);
    await tap(t, find.text('Sil'));
    await tap(t, find.text('Sil').last);
    expect(find.textContaining('bağlı satış fırsatları'), findsOneWidget);
    expect(find.text('Ada Test'), findsOneWidget);
    f.conflict = null;
    await tap(t, find.text('Sil'));
    await tap(t, find.text('Sil').last);
    expect(find.byType(EmptyState), findsOneWidget);
  });
  testWidgets('Not doğrulama, sayfalama, oluşturma ve silme', (t) async {
    final f = Fixture()..multiple = true;
    await f.open(t, path: '/customers/c1');
    await tap(t, find.byTooltip('Sonraki sayfa'));
    expect(f.adapter.calls.last.queryParameters['page'], 1);
    await tap(t, find.text('Not ekle'));
    expect(find.text('Not boş olamaz.'), findsOneWidget);
    expect(f.writes, isEmpty);
    await t.enterText(find.byType(TextField), 'Yeni not metni');
    await tap(t, find.text('Not ekle'));
    expect(find.text('Yeni not metni'), findsOneWidget);
    expect(f.adapter.calls.last.queryParameters['page'], 0);
    await tap(t, find.byTooltip('Notu sil'));
    await tap(
      t,
      find.descendant(
        of: find.byType(ConfirmationDialog),
        matching: find.text('Sil'),
      ),
    );
    expect(find.text('Henüz not yok.'), findsOneWidget);
    expect(f.writes, hasLength(2));
  });
  testWidgets('Salt okunur profil form ve not yazma işlemlerini açamaz', (
    t,
  ) async {
    final f = Fixture(grants: ['customers.read', 'notes.read']);
    await f.open(t);
    expect(find.byTooltip('Yeni müşteri'), findsNothing);
    await tap(t, find.text('Ada Test'));
    for (final label in ['Düzenle', 'Sil', 'Not ekle']) {
      expect(find.text(label), findsNothing);
    }
    expect(find.byTooltip('Notu sil'), findsNothing);
    f.container.read(routerProvider).go('/customers/c1/edit');
    await t.pumpAndSettle();
    expect(find.text('Erişim izniniz yok'), findsOneWidget);
  });
  testWidgets('Hesap ve şirket değişiminde eski arama ve sonuç temizlenir', (
    t,
  ) async {
    final f = Fixture();
    await f.open(t);
    await t.enterText(find.byType(TextField), 'Ada');
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    for (final field in ['id', 'companyId']) {
      f.record = {...customer, 'fullName': field};
      f.session.updateProfile({field: 'other'});
      await t.pumpAndSettle();
      expect(find.text(field), findsOneWidget);
      expect(find.text('Ada Test'), findsNothing);
      expect(f.adapter.calls.last.queryParameters['search'], '');
    }
    await expectLater(
      f.container.read(customerActionsProvider).delete(key),
      throwsA(isA<ApiError>()),
    );
    expect(f.writes, isEmpty);
  });
  testWidgets('Dar ekran, büyük yazı ve açık klavye', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 640);
    t.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final f = Fixture();
    await f.open(t);
    await tap(t, find.byTooltip('Yeni müşteri'));
    t.view.viewInsets = const FakeViewPadding(bottom: 260);
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Kaydet'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(t.takeException(), isNull);
  });
}
