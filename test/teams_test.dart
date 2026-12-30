import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saasflow_mobile/core/http/api_models.dart';
import 'package:saasflow_mobile/features/teams/models.dart';
import 'package:saasflow_mobile/features/teams/providers.dart';
import 'package:saasflow_mobile/features/teams/repository.dart';
import 'package:saasflow_mobile/features/identity/providers.dart';

import 'identity_test.dart' show Fixture, member, account, first;
import 'customers_test.dart' show tap;

const team = {
  'id': 't',
  'name': 'Test Ekibi',
  'createdAt': '2026-01-01T00:00:00.000Z',
};
const key = (account: account, id: 't');
const permissions = [
  'teams.read',
  'teams.create',
  'teams.update',
  'teams.delete',
  manageMembers,
  'users.read',
];

class Teams extends Fixture {
  Teams([List<String> access = permissions]) : super(permissions: access);
  bool joined = false;
  @override
  ResponseBody reply(RequestOptions request) {
    final path = request.path;
    final page = request.queryParameters['page'] ?? 0;
    ResponseBody json(Object value, [int status = 200]) =>
        ResponseBody.fromString(jsonEncode(value), status);
    if (this.fail) return json({}, 500);
    if (conflict != null && request.method != 'GET') {
      return json({'code': conflict}, 409);
    }
    if (request.method == 'DELETE') {
      joined = false;
      return ResponseBody.fromString('', 204);
    }
    if (path.endsWith('/members')) {
      if (request.method == 'POST') {
        joined = true;
        return json(member, 201);
      }
      return json([if (joined) member]);
    }
    if (path == 'users' || (path == 'teams' && request.method == 'GET')) {
      return json({
        'items': empty
            ? []
            : path == 'users'
            ? page == 0
                  ? [
                      {...member, 'active': false, 'id': 'off'},
                    ]
                  : [member]
            : [
                {...team, if (page == 1) 'name': 'İkinci ekip'},
              ],
        'page': page,
        'size': 20,
        'totalPages': empty ? 0 : 2,
        'totalElements': empty ? 0 : 21,
      });
    }
    return json(team, request.method == 'POST' ? 201 : 200);
  }
}

void main() {
  testWidgets('existing members excluded on later pages', (t) async {
    final f = Teams()..joined = true;
    await f.open(t, path: '/teams/t');
    await tap(t, find.text('Üye ekle'));
    await tap(t, find.byTooltip('Sonraki sayfa'));
    expect(find.text('Ekle'), findsNothing);
    expect(find.text('Ada Test'), findsOneWidget);
  });
  testWidgets('members manageable without directory read but picker hidden', (
    t,
  ) async {
    final f = Teams(['teams.read', manageMembers])..joined = true;
    await f.open(t, path: '/teams/t');
    expect(find.text('Üye ekle'), findsNothing);
    expect(find.text('Üyeyi çıkar'), findsOneWidget);
    expect(f.adapter.calls.any((r) => r.path == 'users'), isFalse);
  });
  testWidgets('viewer cannot enter detail even with inconsistent grants', (
    t,
  ) async {
    final f = Teams();
    f.session.updateProfile({'role': 'VIEWER'});
    await f.open(t, path: '/teams/t');
    expect(find.text('Erişim izniniz yok'), findsOneWidget);
    expect(f.adapter.calls, isEmpty);
  });

  test('DTO and trimmed boundaries', () {
    expect(Team.fromJson(team).toJson(), team);
    expect(TeamInput('  abc ').toJson(), {'name': 'abc'});
    expect(const TeamMemberInput('x').toJson(), {'userId': 'x'});
    for (final name in ['   ', ' ab ', 'z' * 101]) {
      expect(() => TeamInput(name), throwsA(isA<ApiError>()));
    }
    expect(TeamInput('z' * 100).name.length, 100);
  });
  test('HTTP contract including raw member array and 204', () async {
    final f = Teams();
    final repo = TeamRepository(f.client);
    expect((await repo.list(1)).page, 1);
    expect(f.adapter.calls.first.queryParameters, {'page': 1, 'size': 20});
    await repo.get('t');
    await repo.create(TeamInput('abc'));
    await repo.update('t', TeamInput('def'));
    await repo.add('t', const TeamMemberInput('u2'));
    expect((await repo.members('t')).single.id, 'u2');
    await repo.remove('t', 'u2');
    await repo.delete('t');
    expect(f.adapter.calls.map((r) => '${r.method} ${r.path}'), [
      'GET teams',
      'GET teams/t',
      'POST teams',
      'PUT teams/t',
      'POST teams/t/members',
      'GET teams/t/members',
      'DELETE teams/t/members/u2',
      'DELETE teams/t',
    ]);
    expect(f.adapter.bodies.map(jsonDecode), [
      {'name': 'abc'},
      {'name': 'def'},
      {'userId': 'u2'},
    ]);
  });
  test('inactive candidate and missing permissions never write', () async {
    final f = Teams();
    final actions = f.container.read(teamActionsProvider);
    await Future.wait<Object>([
      f.container.read(usersProvider(first).future),
      f.container.read(membersProvider(key).future),
    ]);
    await expectLater(actions.add(key, 0, 'off'), throwsA(isA<ApiError>()));
    f.session.updateProfile({
      'permissions': ['teams.read'],
    });
    for (final op in [
      actions.delete(key),
      actions.remove(key, 'u2'),
      actions.save(account, null, TeamInput('abc')),
    ]) {
      await expectLater(op, throwsA(isA<ApiError>()));
    }
    expect(f.writes, isEmpty);
  });
  for (final change in [
    {'id': 'other'},
    {'companyId': 'other'},
  ]) {
    test('isolate ${change.keys.first}', () async {
      final f = Teams();
      final source = teamsProvider(first);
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
  testWidgets('narrow paged list without N+1', (t) async {
    await t.binding.setSurfaceSize(const Size(320, 580));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final f = Teams();
    await f.open(t, path: '/teams');
    await tap(t, find.byTooltip('Sonraki sayfa'));
    expect(find.text('İkinci ekip'), findsOneWidget);
    expect(f.adapter.calls.map((r) => r.path), ['teams', 'teams']);
    expect(t.takeException(), isNull);
  });
  testWidgets('loading, retry, empty', (t) async {
    final f = Teams()..fail = true;
    expect(f.container.read(teamsProvider(first)).isLoading, isTrue);
    await f.open(t, path: '/teams');
    f.fail = false;
    f.empty = true;
    await tap(t, find.text('Tekrar dene'));
    expect(find.text('Henüz ekip yok.'), findsOneWidget);
  });

  for (final path in ['/teams/new', '/teams/t/edit']) {
    testWidgets('save $path', (t) async {
      final f = Teams();
      await f.open(t, path: path);
      await t.enterText(find.byType(TextFormField), '  Yeni isim ');
      await tap(t, find.text('Kaydet'));
      expect(f.writes.single.method, path.endsWith('new') ? 'POST' : 'PUT');
      expect(f.writes.single.data, {'name': 'Yeni isim'});
    });
  }
  for (final code in ['QUOTA_EXCEEDED', 'CONFLICT']) {
    testWidgets('preserve draft $code', (t) async {
      final f = Teams()..conflict = code;
      await f.open(t, path: '/teams/new');
      await t.enterText(find.byType(TextFormField), 'Yeni isim');
      await tap(t, find.text('Kaydet'));
      expect(
        find.textContaining(code == 'CONFLICT' ? 'zaten' : 'kota'),
        findsOneWidget,
      );
      expect(find.text('Yeni isim'), findsOneWidget);
      expect(f.writes.length, 1);
    });
  }
  testWidgets('confirm delete', (t) async {
    final f = Teams();
    await f.open(t, path: '/teams/t');
    await tap(t, find.text('Ekibi sil'));
    expect(f.writes, isEmpty);
    await tap(t, find.text('Sil'));
    expect(f.writes.single.path, 'teams/t');
  });
  for (final conflict in [false, true]) {
    testWidgets('member second page conflict=$conflict', (t) async {
      final f = Teams();
      if (conflict) {
        f.conflict = 'CONFLICT';
      }
      await f.open(t, path: '/teams/t');
      await tap(t, find.text('Üye ekle'));
      expect(find.text('Ekle'), findsNothing);
      await tap(t, find.byTooltip('Sonraki sayfa'));
      await tap(t, find.text('Ekle'));
      expect(f.writes.single.data, {'userId': 'u2'});
      if (conflict) {
        expect(find.textContaining('zaten ekip'), findsOneWidget);
        return;
      }
      expect(find.text('Ada Test'), findsOneWidget);
      await tap(t, find.text('Üyeyi çıkar'));
      expect(f.writes.length, 1);
      await tap(t, find.text('Çıkar'));
      expect(f.writes.last.path, 'teams/t/members/u2');
      expect(find.text('Henüz üye yok.'), findsOneWidget);
    });
  }
  testWidgets('read only direct edit denied', (t) async {
    final f = Teams(['teams.read']);
    await f.open(t, path: '/teams/t/edit');
    expect(find.text('Erişim izniniz yok'), findsOneWidget);
    expect(f.adapter.calls, isEmpty);
    await f.open(t, path: '/teams/t');
    expect(find.text('Üye ekle'), findsNothing);
    expect(find.text('Ekibi sil'), findsNothing);
    expect(find.text('Düzenle'), findsNothing);
  });
}
