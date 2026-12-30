import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saasflow_mobile/app/app.dart';
import 'package:saasflow_mobile/app/components.dart';
import 'package:saasflow_mobile/core/http/api_models.dart';
import 'package:saasflow_mobile/features/account/models.dart';
import 'package:saasflow_mobile/features/account/providers.dart';
import 'package:saasflow_mobile/features/account/repository.dart';
import 'package:saasflow_mobile/features/auth/session.dart';
import 'package:saasflow_mobile/features/dashboard/dashboard.dart';

import 'identity_test.dart' show Fixture, account, first;
import 'customers_test.dart' show tap;
import 'dashboard_test.dart' show response;

const grants = [
  'subscription.read',
  'subscription.update',
  'plans.read',
  'notifications.read',
  'notifications.update',
  'profile.read',
  'profile.update',
  'audit.read',
];
const now = '2026-01-01T00:00:00Z';
const pro = {
  'name': 'Profesyonel',
  'code': 'PRO',
  'maxUsers': 10,
  'maxCustomers': 100,
  'maxLeads': 50,
  'maxTeams': 4,
};
final free = {...pro, 'name': 'Ücretsiz', 'code': 'FREE', 'maxTeams': 2};
const note = {
  'id': 'n',
  'title': 'Atama',
  'message': 'Yeni fırsat',
  'createdAt': now,
  'readAt': null,
};
const log = {
  'id': 'a',
  'actorId': 'other',
  'action': 'CREATE',
  'entityType': 'Team',
  'entityId': null,
  'createdAt': now,
};

class AccountFixture extends Fixture {
  AccountFixture({super.role, super.permissions = grants});
  bool read = false, changed = false;
  @override
  ResponseBody reply(RequestOptions request) {
    ResponseBody json(Object data, [int status = 200]) =>
        ResponseBody.fromString(jsonEncode(data), status);
    if (this.fail) return json({}, 500);
    final page = request.queryParameters['page'] ?? 0;
    final path = request.path;
    if (path == 'dashboard') return json(response());
    if (path == 'plans') return json(empty ? [] : [pro, free]);
    if (path == 'subscription') {
      if (request.method == 'PUT') {
        if (conflict != null) return json({'code': conflict}, 409);
        changed = true;
      }
      return json({
        'plan': changed ? free : pro,
        'startedAt': now,
        'updatedAt': now,
        'quota': response()['quota'],
      });
    }
    if (path == 'auth/me') {
      return json({
        ...container.read(sessionProvider).user!.toJson(),
        ...?request.data as JsonObject?,
      });
    }
    if (request.method == 'PATCH') {
      read = true;
      if (path == 'notifications/read-all') {
        return ResponseBody.fromString('', 204);
      }
      return json({...note, 'readAt': now});
    }
    if (path == 'notifications' || path == 'audit-logs') {
      return json({
        'items': empty
            ? []
            : [
                path == 'notifications'
                    ? {...note, if (read) 'readAt': now}
                    : log,
              ],
        'page': page,
        'size': 20,
        'totalElements': empty ? 0 : 21,
        'totalPages': empty ? 0 : 2,
      });
    }
    throw StateError(path);
  }
}

void main() {
  testWidgets('Gerçek Diğer menüsünde örnek durumlar ve sağlık çağrısı yok', (
    t,
  ) async {
    final f = AccountFixture();
    await f.open(t, path: '/more');
    await t.drag(find.byType(ListView), const Offset(0, -900));
    await t.pumpAndSettle();
    expect(find.text('Çıkış yap'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.byType(EmptyState), findsNothing);
    expect(f.adapter.calls, isEmpty);
  });
  testWidgets('Aynı karede çift dokunma yalnız bir PATCH gönderir', (t) async {
    final f = AccountFixture();
    await f.open(t, path: '/notifications');
    final button = find.text('Okundu işaretle');
    await t.tap(button);
    await t.tap(button);
    await t.pumpAndSettle();
    expect(f.writes.length, 1);
    expect(find.text('Okundu'), findsOneWidget);
  });
  test('nullable values, DTO validation and plan choice', () {
    expect(Notification.fromJson(note).readAt, isNull);
    expect(AuditLog.fromJson(log).entityId, isNull);
    expect(Plan.fromJson(pro).limits[Resource.teams], 4);
    expect(const PlanChoice('FREE').toJson(), {'planCode': 'FREE'});
    expect(
      () => Notification.fromJson({...note, 'createdAt': 42}),
      throwsFormatException,
    );
  });
  test('catalog, quota, pagination and raw patch paths', () async {
    final f = AccountFixture();
    final sub = SubscriptionRepository(f.client);
    expect((await sub.plans()).length, 2);
    expect((await sub.current()).quota[Resource.users]!.used, 3);
    final notifications = NotificationRepository(f.client);
    expect((await notifications.list(1)).page, 1);
    expect(f.adapter.calls.last.queryParameters, {'page': 1, 'size': 20});
    expect((await notifications.read('n')).readAt, isNotNull);
    await notifications.readAll();
    expect(
      (await AuditRepository(f.client).list(0)).items.single.actorId,
      'other',
    );
    expect(f.writes.map((r) => '${r.method} ${r.path}'), [
      'PATCH notifications/n/read',
      'PATCH notifications/read-all',
    ]);
  });
  for (final conflict in [false, true]) {
    testWidgets('plan confirmation conflict=$conflict', (t) async {
      final f = AccountFixture();
      if (conflict) f.conflict = 'QUOTA_EXCEEDED';
      await f.open(t, path: '/subscription');
      expect(find.textContaining('%30'), findsOneWidget);
      await t.scrollUntilVisible(find.text('FREE planına geç'), 250);
      await tap(t, find.text('FREE planına geç'));
      expect(f.writes, isEmpty);
      await tap(t, find.text('Planı değiştir'));
      expect(f.writes.single.data, {'planCode': 'FREE'});
      expect(f.writes.single.method, 'PUT');
      if (conflict) {
        expect(find.textContaining('Plan değiştirilmedi'), findsOneWidget);
      } else {
        await t.scrollUntilVisible(find.text('Ücretsiz'), -250);
        expect(find.text('Ücretsiz'), findsOneWidget);
      }
    });
  }
  for (final all in [false, true]) {
    testWidgets('mark read all=$all', (t) async {
      final f = AccountFixture();
      await f.open(t, path: '/notifications');
      expect(find.text('Yeni'), findsOneWidget);
      await tap(
        t,
        find.text(all ? 'Tümünü okundu işaretle' : 'Okundu işaretle'),
      );
      expect(
        f.writes.single.path,
        all ? 'notifications/read-all' : 'notifications/n/read',
      );
      expect(find.text('Okundu'), findsOneWidget);
    });
  }
  testWidgets('profile validation, central state and dashboard', (t) async {
    final f = AccountFixture(permissions: [...grants, 'dashboard.read']);
    await f.open(t, path: '/profile');
    await tap(t, find.text('Adı düzenle'));
    for (final invalid in [' x ', 'a' * 151]) {
      await t.enterText(find.byType(TextFormField), invalid);
      await tap(t, find.text('Kaydet'));
      expect(f.writes, isEmpty);
    }
    await t.enterText(find.byType(TextFormField), '  Ece Test  ');
    await tap(t, find.text('Kaydet'));
    expect(f.writes.single.data, {'fullName': 'Ece Test'});
    expect(f.writes.single.method, 'PATCH');
    expect(f.container.read(sessionProvider).user!.fullName, 'Ece Test');
    f.container.read(routerProvider).go('/dashboard');
    await t.pumpAndSettle();
    expect(find.text('Merhaba, Ece'), findsOneWidget);
  });
  testWidgets('logout confirmation explains sessions and allows cancel', (
    t,
  ) async {
    final f = AccountFixture();
    await f.open(t, path: '/profile');
    await tap(t, find.text('Çıkış yap'));
    expect(find.textContaining('diğer cihazlardaki'), findsOneWidget);
    await tap(t, find.text('Vazgeç'));
    expect(f.writes, isEmpty);
  });
  testWidgets('timeline no actor lookup, next page', (t) async {
    final f = AccountFixture();
    await f.open(t, path: '/audit');
    expect(find.text('CREATE'), findsOneWidget);
    expect(find.textContaining('other'), findsOneWidget);
    await tap(t, find.byTooltip('Sonraki sayfa'));
    expect(f.adapter.calls.map((r) => r.path), ['audit-logs', 'audit-logs']);
    expect(f.adapter.calls.last.queryParameters['page'], 1);
  });

  testWidgets('admin cannot change plan', (t) async {
    final f = AccountFixture(role: 'ADMIN');
    await f.open(t, path: '/subscription');
    expect(find.text('FREE planına geç'), findsNothing);
    await expectLater(
      f.container.read(accountActionsProvider).change(account, 'FREE'),
      throwsA(isA<ApiError>()),
    );
    expect(f.writes, isEmpty);
  });
  testWidgets('read only profile and notifications', (t) async {
    final f = AccountFixture(
      permissions: ['notifications.read', 'profile.read'],
    );
    await f.open(t, path: '/profile');
    expect(find.text('Adı düzenle'), findsNothing);
    await f.open(t, path: '/notifications');
    expect(find.textContaining('okundu işaretle'), findsNothing);
    await expectLater(
      f.container.read(accountActionsProvider).mark(account),
      throwsA(isA<ApiError>()),
    );
    expect(f.writes, isEmpty);
  });
  testWidgets('direct protected routes denied', (t) async {
    final f = AccountFixture(role: 'EMPLOYEE');
    for (final path in ['/audit', '/subscription']) {
      await f.open(t, path: path);
      expect(find.text('Erişim izniniz yok'), findsOneWidget);
    }
    expect(f.adapter.calls, isEmpty);
  });
  for (final path in [
    '/subscription',
    '/audit',
    '/notifications',
    '/profile',
  ]) {
    testWidgets('responsive $path', (t) async {
      await t.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final f = AccountFixture();
      await f.open(t, path: path);
      expect(t.takeException(), isNull);
      expect(find.byType(ErrorState), findsNothing);
    });
  }
  testWidgets('loading retry empty', (t) async {
    final f = AccountFixture()..fail = true;
    expect(f.container.read(notificationsProvider(first)).isLoading, isTrue);
    await f.open(t, path: '/notifications');
    f.fail = false;
    f.empty = true;
    await tap(t, find.text('Tekrar dene'));
    expect(find.byType(EmptyState), findsOneWidget);
  });
  for (final change in [
    {'id': 'other'},
    {'companyId': 'other'},
  ]) {
    test('isolate ${change.keys.first}', () async {
      final f = AccountFixture();
      final source = notificationsProvider(first);
      final sub = f.container.listen(source, (_, _) {});
      addTearDown(sub.close);
      await f.container.read(source.future);
      f.session.updateProfile(change);
      await expectLater(
        f.container.read(source.future),
        throwsA(isA<ApiError>()),
      );
      expect(f.adapter.calls.length, 1);
    });
  }
  test('19 screen entry points and shared edit modes', () {
    final f = AccountFixture(
      permissions: [
        ...grants,
        'dashboard.read',
        'customers.read',
        'customers.create',
        'customers.update',
        'leads.read',
        'leads.create',
        'leads.update',
        'users.read',
        'users.create',
        'users.update',
        'roles.read',
        'permissions.read',
        'teams.read',
        'teams.create',
        'teams.update',
      ],
    );
    final session = f.container.read(sessionProvider);
    const paths = [
      '/login',
      '/register',
      '/dashboard',
      '/customers',
      '/customers/c',
      '/customers/new',
      '/leads',
      '/leads/l',
      '/leads/new',
      '/users',
      '/users/new',
      '/roles',
      '/teams',
      '/teams/t',
      '/teams/new',
      '/subscription',
      '/notifications',
      '/profile',
      '/audit',
    ];
    expect(paths.toSet().length, 19);
    for (final path in [
      ...paths,
      '/customers/c/edit',
      '/leads/l/edit',
      '/users/u/edit',
      '/teams/t/edit',
    ]) {
      expect(
        f.container
            .read(routerProvider)
            .configuration
            .findMatch(Uri.parse(path))
            .isError,
        isFalse,
        reason: path,
      );
      final public = path == '/login' || path == '/register';
      expect(
        redirect(const SessionState(Phase.signedOut), Uri.parse(path)),
        public ? null : '/login',
      );
      expect(
        redirect(session, Uri.parse(path)),
        public ? '/dashboard' : null,
        reason: path,
      );
    }
  });
}
