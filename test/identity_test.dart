import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saasflow_mobile/app/app.dart';
import 'package:saasflow_mobile/app/components.dart';
import 'package:saasflow_mobile/core/http/api_client.dart';
import 'package:saasflow_mobile/core/http/api_models.dart';
import 'package:saasflow_mobile/features/auth/auth_screen.dart';
import 'package:saasflow_mobile/features/auth/session.dart';
import 'package:saasflow_mobile/features/dashboard/providers.dart';
import 'package:saasflow_mobile/features/identity/models.dart';
import 'package:saasflow_mobile/features/identity/policy.dart';
import 'package:saasflow_mobile/features/identity/providers.dart';
import 'package:saasflow_mobile/features/identity/repository.dart';
import 'package:saasflow_mobile/features/leads/providers.dart'
    show assigneesProvider;

import 'api_layer_test.dart' show StubAdapter;
import 'customers_test.dart' show tap;
import 'dashboard_test.dart' show TestSession, response;

const account = (company: 'company', user: 'test');
const first = (account: account, page: 0);
const grants = [
  'users.read',
  'users.create',
  'users.update',
  'users.delete',
  'roles.read',
  'permissions.read',
  'roles.update',
];
const member = {
  'id': 'u2',
  'fullName': 'Ada Test',
  'email': 'a@example.invalid',
  'role': 'VIEWER',
  'active': true,
  'createdAt': '2026-01-01T00:00:00.000Z',
};
const catalog = [
  'customers.read',
  'customers.create',
  'teams.read',
  'roles.update',
  'subscription.update',
  ...RolePolicy.mandatory,
];
JsonObject roleJson(String code) => {
  'id': 'r-$code',
  'code': code,
  'name': code,
  'permissionCodes': catalog.where((p) => RolePolicy.allows(code, p)).toList(),
};

class Fixture {
  Fixture({String role = 'OWNER', List<String> permissions = grants}) {
    adapter = StubAdapter(reply);
    client = ApiClient(
      baseUrl: 'https://example.invalid/api/v1',
      adapter: adapter,
      readToken: () => 'fixture',
    );
    container = ProviderContainer(
      overrides: [
        sessionProvider.overrideWith(() => TestSession(permissions)),
        apiClientProvider.overrideWithValue(client),
      ],
    );
    session.updateProfile({'role': role});
    addTearDown(container.dispose);
    addTearDown(client.close);
  }
  late final StubAdapter adapter;
  late final ApiClient client;
  late final ProviderContainer container;
  TestSession get session =>
      container.read(sessionProvider.notifier) as TestSession;
  IdentityActions get actions => container.read(identityActionsProvider);
  JsonObject user = {...member};
  final roles = RolePolicy.roles.map(roleJson).toList();
  bool empty = false, fail = false, paged = false;
  String? conflict;
  Iterable<RequestOptions> get writes =>
      adapter.calls.where((c) => c.method != 'GET');

  ResponseBody reply(RequestOptions request) {
    ResponseBody json(Object value, [int status = 200]) =>
        ResponseBody.fromString(jsonEncode(value), status);
    if (fail) return json({}, 500);
    if (conflict != null && request.method != 'GET') {
      return json({'code': conflict}, 409);
    }
    final body = request.data as JsonObject?;
    switch ('${request.method} ${request.path}') {
      case 'GET users':
        return json({
          'items': [if (!empty) user],
          'page': request.queryParameters['page'],
          'size': 20,
          'totalElements': empty
              ? 0
              : paged
              ? 21
              : 1,
          'totalPages': empty
              ? 0
              : paged
              ? 2
              : 1,
        });
      case 'GET users/u2':
        return json(user);
      case 'POST users':
      case 'PUT users/u2':
        user = {
          ...user,
          'fullName': body!['fullName'],
          'role': body['roleCode'],
          'active': body['active'] ?? true,
          'email': body['email'] ?? user['email'],
        };
        return json(user, request.method == 'POST' ? 201 : 200);
      case 'DELETE users/u2':
        user = {...user, 'active': false};
        return ResponseBody.fromString('', 204);
      case 'GET roles':
        return json(roles);
      case 'GET permissions':
        return json([
          for (final code in catalog)
            {'code': code, 'description': 'Açıklama $code'},
        ]);
      case 'PUT roles/r-VIEWER/permissions':
        final role = roles.last;
        role['permissionCodes'] = body!['permissionCodes'];
        return json(role);
      case 'GET auth/me':
        return json(container.read(sessionProvider).user!.toJson());
      case 'GET dashboard':
        return json(response());
      default:
        throw StateError('Unexpected request');
    }
  }

  Future<void> open(WidgetTester t, {String path = '/users'}) async {
    await t.pumpWidget(
      UncontrolledProviderScope(container: container, child: const RouterApp()),
    );
    await t.pumpAndSettle();
    container.read(routerProvider).go(path);
    await t.pumpAndSettle();
  }
}

const create = CreateUserRequest(
  'Yeni Üye',
  'u@example.invalid',
  '12345678',
  'EMPLOYEE',
);
const update = UpdateUserRequest('Yeni Üye', 'EMPLOYEE', true);

void main() {
  test('Java kullanıcı, rol, katalog ve yazma alanları', () {
    expect(User.fromJson(member).toJson(), member);
    expect(Role.fromJson(roleJson('VIEWER')).toJson(), roleJson('VIEWER'));
    const p = {'code': 'profile.read', 'description': 'Profil'};
    expect(Permission.fromJson(p).toJson(), p);
    expect(
      create.toJson().keys,
      unorderedEquals(['fullName', 'email', 'password', 'roleCode']),
    );
    expect(update.toJson(), {
      'fullName': 'Yeni Üye',
      'roleCode': 'EMPLOYEE',
      'active': true,
    });
    expect(
      () => User.fromJson({...member, 'active': 1}),
      throwsFormatException,
    );
  });
  test('Sekiz uç, sayfalama, DELETE 204 ve tam PUT alanları', () async {
    final f = Fixture();
    final users = UserRepository(f.client);
    final roles = RoleRepository(f.client);
    await users.list(2);
    expect(f.adapter.calls.single.queryParameters, {'page': 2, 'size': 20});
    await users.get('u2');
    await users.create(create);
    await users.update('u2', update);
    await users.deactivate('u2');
    expect((await roles.roles()).length, 4);
    expect((await roles.permissions()).length, catalog.length);
    final request = UpdateRolePermissionsRequest(RolePolicy.mandatory);
    await roles.update('r-VIEWER', request);
    expect(f.adapter.calls.map((r) => r.method), [
      'GET',
      'GET',
      'POST',
      'PUT',
      'DELETE',
      'GET',
      'GET',
      'PUT',
    ]);
    expect(f.adapter.bodies.map(jsonDecode), [
      create.toJson(),
      update.toJson(),
      request.toJson(),
    ]);
  });
  test('UTF-8 sınırları ve çok baytlı parola', () {
    expect(validatePassword('a' * 7), isNotNull);
    expect(validatePassword('ş' * 4), isNull);
    expect(validatePassword('🌱' * 18), isNull);
    expect(validatePassword('${'🌱' * 18}a'), isNotNull);
  });
  test(
    'OWNER ve ADMIN hedef hiyerarşisi, kendi hesabı ve rol ataması',
    () async {
      final f = Fixture();
      for (final role in RolePolicy.roles) {
        f.session.updateProfile({'role': role});
        final actor = f.container.read(sessionProvider).user!;
        final allowed = switch (role) {
          'OWNER' => ['ADMIN', 'EMPLOYEE', 'VIEWER'],
          'ADMIN' => ['EMPLOYEE', 'VIEWER'],
          _ => <String>[],
        };
        expect(RolePolicy.assignable(role), allowed);
        for (final target in RolePolicy.roles) {
          final user = User.fromJson({...member, 'role': target});
          expect(
            RolePolicy.canManage(actor, user, 'users.update'),
            allowed.contains(target),
          );
          if (!allowed.contains(target)) {
            await expectLater(
              f.actions.deactivate(account, user),
              throwsA(isA<ApiError>()),
            );
            await expectLater(
              f.actions.create(
                account,
                CreateUserRequest('Ada', 'a@b.co', '12345678', target),
              ),
              throwsA(isA<ApiError>()),
            );
          }
        }
        expect(
          RolePolicy.canManage(
            actor,
            User.fromJson({...member, 'id': 'test'}),
            'users.delete',
          ),
          isFalse,
        );
      }
      expect(f.writes, isEmpty);
    },
  );
  test('Rol tavanları ve değiştirilemez kişisel izinler', () {
    expect(RolePolicy.mandatory, {
      'notifications.read',
      'notifications.update',
      'profile.read',
      'profile.update',
    });
    for (final code in ['teams.read', 'plans.read', 'subscription.read']) {
      expect(RolePolicy.allows('EMPLOYEE', code), isFalse);
      expect(RolePolicy.allows('VIEWER', code), isFalse);
      expect(RolePolicy.allows('ADMIN', code), isTrue);
    }
    expect(RolePolicy.allows('EMPLOYEE', 'notes.delete'), isTrue);
    expect(RolePolicy.allows('EMPLOYEE', 'customers.delete'), isFalse);
    expect(RolePolicy.allows('VIEWER', 'notes.delete'), isFalse);
    expect(RolePolicy.allows('ADMIN', 'roles.update'), isFalse);
    expect(RolePolicy.allows('ADMIN', 'subscription.update'), isFalse);
  });
  test(
    'Sağlayıcı OWNER, eksik, bilinmeyen ve tavan üstü izinleri reddeder',
    () async {
      final f = Fixture();
      final provider = catalogProvider(account);
      f.container.listen(provider, (_, _) {});
      await f.container.read(provider.future);
      for (final (id, codes) in [
        ('r-OWNER', RolePolicy.mandatory),
        ('r-VIEWER', {'profile.read'}),
        ('r-VIEWER', {...RolePolicy.mandatory, 'teams.read'}),
        ('r-ADMIN', {...RolePolicy.mandatory, 'unknown'}),
        ('r-ADMIN', {...RolePolicy.mandatory, 'roles.update'}),
      ]) {
        await expectLater(
          f.actions.saveRole(account, id, codes),
          throwsA(isA<ApiError>()),
        );
      }
      f.session.updateProfile({'role': 'ADMIN'});
      await expectLater(
        f.actions.saveRole(account, 'r-VIEWER', RolePolicy.mandatory),
        throwsA(isA<ApiError>()),
      );
      expect(f.writes, isEmpty);
    },
  );
  test(
    'Aktiflik değişince sorumlu dizini ve Dashboard yeniden okunur',
    () async {
      final f = Fixture(permissions: [...grants, 'dashboard.read']);
      final c = f.container;
      c.listen(assigneesProvider(first), (_, _) {});
      c.listen(dashboardProvider, (_, _) {});
      final target = (await c.read(usersProvider(first).future)).items.single;
      await f.actions.deactivate(account, target);
      await c.pump();
      expect(
        (await c.read(assigneesProvider(first).future)).items.single.active,
        isFalse,
      );
      expect(f.adapter.calls.where((r) => r.path == 'dashboard'), hasLength(2));
      expect(f.adapter.calls.where((r) => r.path == 'users'), hasLength(2));
    },
  );
  testWidgets('More izinleri ve korumalı yollar', (t) async {
    final f = Fixture(permissions: ['roles.read']);
    await f.open(t, path: '/more');
    expect(find.text('Kullanıcılar'), findsNothing);
    expect(find.text('Roller'), findsNothing);
    for (final path in ['/users', '/users/new', '/users/u2/edit', '/roles']) {
      f.container.read(routerProvider).go(path);
      await t.pumpAndSettle();
      expect(find.text('Erişim izniniz yok'), findsOneWidget);
    }
    expect(f.adapter.calls, isEmpty);
  });
  testWidgets('Yükleme, hata, tekrar deneme, boş durum ve sayfalama', (
    t,
  ) async {
    final f = Fixture()..fail = true;
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: f.container,
        child: const RouterApp(),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Kullanıcılar'));
    await t.pump();
    expect(find.byType(LoadingState), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.byType(ErrorState), findsOneWidget);
    f.fail = false;
    f.empty = true;
    await tap(t, find.text('Tekrar dene'));
    expect(find.byType(EmptyState), findsOneWidget);
    f.empty = false;
    f.paged = true;
    await t.drag(find.byType(ListView).last, const Offset(0, 400));
    await t.pumpAndSettle();
    await tap(t, find.byTooltip('Sonraki sayfa'));
    expect(f.adapter.calls.last.queryParameters['page'], 1);
  });
  testWidgets('Oluşturma, alan hataları, e-posta çakışması, kota ve taslak', (
    t,
  ) async {
    final f = Fixture()..conflict = 'CONFLICT';
    await f.open(t);
    await tap(t, find.byTooltip('Kullanıcı ekle'));
    final fields = find.byType(TextFormField);
    await t.enterText(fields.at(0), 'Ab');
    await t.enterText(fields.at(1), 'bad');
    await t.enterText(fields.at(2), 'şş');
    await t.enterText(fields.at(3), 'xx');
    await tap(t, find.text('Kaydet'));
    expect(find.text('Parolalar eşleşmiyor.'), findsOneWidget);
    expect(find.textContaining('3–150'), findsOneWidget);
    expect(find.textContaining('8–72'), findsOneWidget);
    expect(f.writes, isEmpty);
    for (final (i, value) in [
      'Yeni Üye',
      'u@example.invalid',
      'ş' * 4,
      'ş' * 4,
    ].indexed) {
      await t.enterText(fields.at(i), value);
    }
    await tap(t, find.text('Kaydet'));
    expect(find.textContaining('çakışması'), findsOneWidget);
    expect(f.writes, hasLength(1));
    f.conflict = 'QUOTA_EXCEEDED';
    await tap(t, find.text('Kaydet'));
    expect(find.textContaining('kotası doldu'), findsOneWidget);
    expect(find.text('Yeni Üye'), findsOneWidget);
    f.conflict = null;
    await tap(t, find.text('Kaydet'));
    expect(find.text('Yeni Üye'), findsOneWidget);
    expect(
      f.writes.last.data.keys,
      unorderedEquals(['fullName', 'email', 'password', 'roleCode']),
    );
    expect(f.writes.last.data['roleCode'], 'VIEWER');
  });
  testWidgets('Pasifleştirme onayı ve yeniden etkinleştirme kotası', (t) async {
    final f = Fixture(role: 'ADMIN');
    await f.open(t);
    await tap(t, find.text('Pasifleştir'));
    await tap(t, find.text('Vazgeç'));
    expect(f.writes, isEmpty);
    await tap(t, find.text('Pasifleştir'));
    await tap(t, find.text('Pasifleştir').last);
    expect(f.writes.single.method, 'DELETE');
    expect(find.text('Pasif'), findsOneWidget);
    expect(find.text('Ada Test'), findsOneWidget);
    await tap(t, find.text('Düzenle'));
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.text('Parola'), findsNothing);
    await t.enterText(find.byType(TextFormField), 'Ada Yeni');
    await tap(t, find.byType(SwitchListTile));
    f.conflict = 'QUOTA_EXCEEDED';
    await tap(t, find.text('Kaydet'));
    expect(find.textContaining('kotası doldu'), findsOneWidget);
    f.conflict = null;
    await tap(t, find.text('Kaydet'));
    expect(f.writes.last.data, {
      'fullName': 'Ada Yeni',
      'roleCode': 'VIEWER',
      'active': true,
    });
    expect(find.text('Aktif'), findsOneWidget);
  });
  testWidgets('ADMIN, OWNER ve ADMIN hedefini düzenleyemez', (t) async {
    for (final role in ['OWNER', 'ADMIN']) {
      final f = Fixture(role: 'ADMIN')..user = {...member, 'role': role};
      await t.pumpWidget(const SizedBox.shrink());
      await f.open(t);
      expect(find.text('Pasifleştir'), findsNothing);
      expect(find.text('Düzenle'), findsNothing);
      f.container.read(routerProvider).go('/users/u2/edit');
      await t.pumpAndSettle();
      expect(find.textContaining('yönetme yetkiniz yok'), findsOneWidget);
      expect(f.writes, isEmpty);
    }
  });
  testWidgets('Rol düzenleme, sabit izinler, uyarı, iptal ve tam küme kaydı', (
    t,
  ) async {
    final f = Fixture();
    await f.open(t, path: '/roles');
    Finder row(String code) => find.byKey(ValueKey(code));
    expect(t.widget<CheckboxListTile>(row('customers.read')).onChanged, isNull);
    await tap(t, find.text('VIEWER'));
    expect(
      t.widget<CheckboxListTile>(row('customers.create')).onChanged,
      isNull,
    );
    await t.tap(row('customers.read'));
    await t.pumpAndSettle();
    await tap(t, find.text('ADMIN'));
    expect(find.text('Kaydedilmemiş değişiklikler'), findsOneWidget);
    await tap(t, find.text('Vazgeç'));
    await tap(t, find.text('İptal'));
    expect(t.widget<CheckboxListTile>(row('customers.read')).value, isTrue);
    await t.tap(row('customers.read'));
    await t.pumpAndSettle();
    await tap(t, find.text('Kaydet'));
    expect(find.textContaining('VIEWER rolündeki'), findsOneWidget);
    await tap(t, find.text('Vazgeç'));
    expect(f.writes, isEmpty);
    await tap(t, find.text('Kaydet'));
    await tap(t, find.text('Onayla'));
    expect(f.writes.single.data, {
      'permissionCodes': RolePolicy.mandatory.toList()..sort(),
    });
    expect(f.adapter.calls.where((c) => c.path == 'roles'), hasLength(2));
    expect(f.adapter.calls.where((c) => c.path == 'permissions'), hasLength(2));
    expect(f.adapter.calls.where((c) => c.path == 'auth/me'), hasLength(1));
    expect(find.text('İzinler kaydedildi.'), findsOneWidget);
  });
  testWidgets('ADMIN rol izinleri salt okunur', (t) async {
    final f = Fixture(role: 'ADMIN');
    await f.open(t, path: '/roles');
    await tap(t, find.text('EMPLOYEE'));
    expect(find.textContaining('Salt okunur'), findsOneWidget);
    expect(
      t
          .widget<CheckboxListTile>(
            find.byKey(const ValueKey('customers.read')),
          )
          .onChanged,
      isNull,
    );
  });
  testWidgets('Hesap ve şirket değişimi eski kullanıcı ve yetkileri bırakır', (
    t,
  ) async {
    final f = Fixture();
    await f.open(t);
    for (final field in ['id', 'companyId']) {
      f.user = {...member, 'fullName': field};
      f.session.updateProfile({field: 'other'});
      await t.pumpAndSettle();
      expect(find.text(field), findsOneWidget);
      expect(find.text('Ada Test'), findsNothing);
    }
    await expectLater(
      f.actions.create(account, create),
      throwsA(isA<ApiError>()),
    );
    f.session.updateProfile({'permissions': <String>[]});
    await t.pumpAndSettle();
    expect(find.text('companyId'), findsNothing);
    expect(f.writes, isEmpty);
  });
  testWidgets('320 pikselde büyütülmüş metinle liste, form ve rol ekranı', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 640);
    t.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final f = Fixture();
    await f.open(t);
    await tap(t, find.byTooltip('Kullanıcı ekle'));
    await t.scrollUntilVisible(
      find.text('Kaydet'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    f.container.read(routerProvider).go('/roles');
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
