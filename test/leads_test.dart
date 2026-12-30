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
import 'package:saasflow_mobile/features/dashboard/providers.dart';
import 'package:saasflow_mobile/features/leads/models.dart';
import 'package:saasflow_mobile/features/leads/providers.dart';
import 'package:saasflow_mobile/features/leads/repository.dart';

import 'api_layer_test.dart' show StubAdapter;
import 'customers_test.dart' show tap;
import 'dashboard_test.dart' show TestSession, response;

const me = '00000000-0000-4000-8000-000000000001';
const other = '00000000-0000-4000-8000-000000000002';
const customerId = '00000000-0000-4000-8000-000000000003';
const account = (company: 'company', user: me);
const key = (account: account, id: 'l1');
const date = '2026-02-01T10:00:00.000Z';
const lead = {
  'id': 'l1',
  'title': 'Yeni teklif',
  'customerId': customerId,
  'customerName': 'Örnek müşteri',
  'assignedUserId': null,
  'estimatedValue': 123.45,
  'status': 'NEW',
  'createdAt': date,
  'updatedAt': date,
};
const activity = {
  'id': 'a1',
  'type': 'NOTE',
  'authorId': me,
  'text': 'Görüşme',
  'createdAt': date,
};
const grants = [
  'leads.read',
  'leads.create',
  'leads.update',
  'leads.delete',
  'activities.read',
  'activities.create',
  'customers.read',
  'users.read',
];

LeadInput input({
  String? assigned,
  String title = 'Yeni teklif',
  String customer = customerId,
}) => LeadInput(
  title: title,
  customerId: customer,
  estimatedValue: Amount.parse('123,45')!,
  status: LeadStatus.fresh,
  assignedUserId: assigned,
);

class Fixture {
  Fixture({List<String> permissions = grants}) {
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
    session.updateProfile({'id': me, 'role': 'EMPLOYEE'});
    addTearDown(client.close);
    addTearDown(container.dispose);
  }
  late final ProviderContainer container;
  late final ApiClient client;
  late final StubAdapter adapter;
  JsonObject? record = {...lead};
  JsonObject? item;
  bool fail = false;
  bool paged = false;
  String? conflict;
  TestSession get session =>
      container.read(sessionProvider.notifier) as TestSession;
  Iterable<RequestOptions> get writes =>
      adapter.calls.where((r) => r.method != 'GET');

  ResponseBody reply(RequestOptions request) {
    ResponseBody json(Object body, [int status = 200]) =>
        ResponseBody.fromString(jsonEncode(body), status);
    if (fail) return json({}, 500);
    if (conflict != null && request.method != 'GET') {
      return json({'code': conflict}, 409);
    }
    final query = request.queryParameters;
    ResponseBody list(List<Object> items) => json({
      'items': items,
      'page': query['page'] ?? 0,
      'size': 20,
      'totalElements': paged ? 21 : items.length,
      'totalPages': paged
          ? 2
          : items.isEmpty
          ? 0
          : 1,
    });
    switch ('${request.method} ${request.path}') {
      case 'GET dashboard':
        return json(response());
      case 'GET leads':
        if (query['status'] != null && query['status'] != record?['status']) {
          return list([]);
        }
        return list([?record]);
      case 'GET leads/l1':
        return record == null ? json({}, 404) : json(record!);
      case 'POST leads':
      case 'PUT leads/l1':
        record = {...lead, ...request.data as JsonObject};
        return json(record!, request.method == 'POST' ? 201 : 200);
      case 'PATCH leads/l1/status':
        record = {...record!, ...request.data as JsonObject};
        item = {...activity, 'type': 'STATUS_CHANGE', 'text': 'NEW -> LOST'};
        return json(record!);
      case 'DELETE leads/l1':
        record = null;
        return ResponseBody.fromString('', 204);
      case 'GET leads/l1/activities':
        return list([?item]);
      case 'POST leads/l1/activities':
        item = {...activity, ...request.data as JsonObject};
        return json(item!, 201);
      case 'GET customers':
        return list([
          {
            'id': customerId,
            'fullName': 'Örnek müşteri',
            'createdAt': date,
            'updatedAt': date,
          },
        ]);
      case 'GET users':
        return list([
          {
            'id': other,
            'fullName': 'Aktif üye',
            'role': 'EMPLOYEE',
            'email': 'active@example.invalid',
            'createdAt': date,
            'active': true,
          },
          {
            'id': me,
            'fullName': 'Pasif üye',
            'role': 'VIEWER',
            'email': 'inactive@example.invalid',
            'createdAt': date,
            'active': false,
          },
        ]);
      default:
        throw StateError('Unexpected request');
    }
  }

  Future<void> open(WidgetTester t, {String path = '/leads'}) async {
    await t.pumpWidget(
      UncontrolledProviderScope(container: container, child: const RouterApp()),
    );
    await t.pumpAndSettle();
    container.read(routerProvider).go(path);
    await t.pumpAndSettle();
  }
}

void main() {
  test('DTO dönüşümleri, durum kodları ve geçersiz durum', () {
    expect(Lead.fromJson(lead).toJson(), lead);
    expect(LeadActivity.fromJson(activity).toJson(), activity);
    for (final stage in LeadStatus.values) {
      expect(parseStatus(stage.code), stage);
      expect(LeadStatusUpdate(stage).toJson(), {'status': stage.code});
    }
    expect(
      () => Lead.fromJson({...lead, 'status': 'x'}),
      throwsFormatException,
    );
    expect(
      () => Lead.fromJson({...lead, 'estimatedValue': '123.45'}),
      throwsFormatException,
    );
  });
  test('12+2 sınırı ve JSON sayısı kayıpsız döner', () {
    for (final raw in [
      '0',
      '0.01',
      '0,10',
      '100000000000.01',
      '999999999999.99',
    ]) {
      final amount = Amount.parse(raw)!;
      final wire = jsonDecode(jsonEncode(amount.number));
      expect(wire, isA<num>());
      expect(Amount.parse(wire.toString())?.units, amount.units);
    }
    for (final raw in [
      '',
      '-1',
      'NaN',
      '1e2',
      '1000000000000',
      '1.111',
      '1,2.3',
    ]) {
      expect(Amount.parse(raw), isNull);
    }
  });
  test('Başlık, müşteri, sorumlu UUID ve aktivite sınırları', () {
    expect(input(title: ' ab ').valid, isFalse);
    expect(input(title: 'x' * 150).valid, isTrue);
    expect(input(title: 'x' * 151).valid, isFalse);
    expect(input(customer: 'bad').valid, isFalse);
    expect(input(assigned: 'bad').valid, isFalse);
    expect(activityError('  '), isNotNull);
    expect(activityError('x' * 1000), isNull);
    expect(activityError('x' * 1001), isNotNull);
  });
  test('Sekiz uç, filtre, sayfalar ve gövde sözleşmeleri', () async {
    final f = Fixture();
    final repo = LeadRepository(f.client);
    await repo.list(status: LeadStatus.won, page: 2);
    expect(f.adapter.calls.single.queryParameters, {
      'status': 'WON',
      'page': 2,
      'size': 20,
    });
    await repo.get('l1');
    await repo.save(input());
    await repo.save(input(assigned: me), id: 'l1');
    await repo.status('l1', const LeadStatusUpdate(LeadStatus.lost));
    await repo.activities('l1', page: 1);
    expect(f.adapter.calls.last.queryParameters['page'], 1);
    await repo.addActivity('l1', 'Görüşme');
    await repo.delete('l1');
    expect(f.adapter.bodies.map(jsonDecode), [
      input().toJson(),
      input(assigned: me).toJson(),
      {'status': 'LOST'},
      {'text': 'Görüşme'},
    ]);
    expect(f.adapter.calls.map((r) => r.method), [
      'GET',
      'GET',
      'POST',
      'PUT',
      'PATCH',
      'GET',
      'POST',
      'DELETE',
    ]);
  });
  test('users.read olmadan kendine ve boş atama mümkün, dizin ve diğer atama engelli', () async {
    final f = Fixture(permissions: ['leads.create', 'customers.read']);
    final actions = f.container.read(leadActionsProvider);
    await actions.save(account, input());
    await actions.save(account, input(assigned: me));
    await expectLater(
      actions.save(account, input(assigned: other)),
      throwsA(isA<ApiError>()),
    );
    await expectLater(
      f.container.read(assigneesProvider((account: account, page: 0)).future),
      throwsA(isA<ApiError>()),
    );
    await expectLater(
      actions.changeStatus(key, LeadStatus.won),
      throwsA(isA<ApiError>()),
    );
    await expectLater(
      actions.addActivity(key, 'Not'),
      throwsA(isA<ApiError>()),
    );
    expect(f.adapter.calls, hasLength(2));
  });
  test('PATCH liste, detay, geçmiş ve Dashboard verisini yeniler', () async {
    final f = Fixture(permissions: [...grants, 'dashboard.read']);
    final c = f.container;
    final list = leadsProvider((account: account, status: null, page: 0));
    final history = activitiesProvider((lead: key, page: 0));
    c.listen(list, (_, _) {});
    c.listen(leadProvider(key), (_, _) {});
    c.listen(history, (_, _) {});
    c.listen(dashboardProvider, (_, _) {});
    await c.read(history.future);
    await c.read(leadActionsProvider).changeStatus(key, LeadStatus.lost);
    await c.pump();
    expect((await c.read(list.future)).items.single.status, LeadStatus.lost);
    expect((await c.read(leadProvider(key).future)).status, LeadStatus.lost);
    expect((await c.read(history.future)).items.single.type, 'STATUS_CHANGE');
    expect(f.adapter.calls.where((r) => r.path == 'dashboard'), hasLength(2));
    expect(f.writes.single.method, 'PATCH');
  });
  testWidgets('Yükleme, hata, tekrar, sayfa ve durum filtresi', (t) async {
    final f = Fixture(permissions: ['leads.read'])
      ..fail = true
      ..paged = true;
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
    await tap(t, find.byTooltip('Sonraki sayfa'));
    expect(f.adapter.calls.last.queryParameters['page'], 1);
    await tap(t, find.text('Teklif'));
    expect(f.adapter.calls.last.queryParameters, {
      'page': 0,
      'size': 20,
      'status': 'PROPOSAL',
    });
    expect(find.byType(EmptyState), findsOneWidget);
    await tap(t, find.text('Tümü'));
    expect(f.adapter.calls.last.queryParameters.containsKey('status'), isFalse);
    expect(find.text('123,45'), findsOneWidget);
  });
  testWidgets('Yeni fırsat, aktif seçim, doğrulama, kota ve çakışmada taslak', (
    t,
  ) async {
    final f = Fixture()..conflict = 'QUOTA_EXCEEDED';
    await f.open(t);
    await tap(t, find.byTooltip('Yeni fırsat'));
    await tap(t, find.text('Müşteri seç'));
    await tap(t, find.text('Örnek müşteri'));
    await tap(t, find.text('Kaydet'));
    expect(find.textContaining('3–150'), findsOneWidget);
    expect(f.writes, isEmpty);
    await t.enterText(find.byType(TextFormField).first, 'Mobil satış');
    await t.enterText(find.byType(TextFormField).last, '123,45');
    await tap(t, find.text('Kullanıcı seç'));
    expect(find.text('Pasif üye'), findsNothing);
    await tap(t, find.text('Aktif üye'));
    await tap(t, find.text('Kaydet'));
    expect(find.textContaining('kotanız doldu'), findsOneWidget);
    expect(f.writes, hasLength(1));
    f.conflict = 'CONFLICT';
    await tap(t, find.text('Kaydet'));
    expect(find.textContaining('çakışması'), findsOneWidget);
    expect(find.text('Mobil satış'), findsOneWidget);
    f.conflict = null;
    await tap(t, find.text('Kaydet'));
    expect(find.text('Fırsat detayı'), findsOneWidget);
    expect(f.record?['assignedUserId'], other);
    expect(f.record?['estimatedValue'], 123.45);
    expect(f.writes, hasLength(3));
  });
  testWidgets('Düzenlemede başka sorumlu sessizce kaldırılmaz', (t) async {
    final f = Fixture(permissions: ['leads.read', 'leads.update'])
      ..record = {...lead, 'assignedUserId': other};
    await f.open(t);
    await tap(t, find.text('Yeni teklif'));
    await tap(t, find.text('Düzenle'));
    expect(find.text(other), findsOneWidget);
    expect(find.text('Kullanıcı seç'), findsNothing);
    expect(
      t.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
      isNull,
    );
    await tap(t, find.text('Bana ata'));
    await t.enterText(find.byType(TextFormField).first, 'Düzenlenmiş');
    await tap(t, find.text('Kaydet'));
    expect(f.writes.single.method, 'PUT');
    expect(f.record?['assignedUserId'], me);
    expect(find.text('Düzenlenmiş'), findsOneWidget);
    expect(f.adapter.calls.any((r) => r.path == 'users'), isFalse);
  });
  testWidgets('Kayıp aşaması ve sunucu durum aktivitesi tek PATCH ile gelir', (
    t,
  ) async {
    final f = Fixture();
    await f.open(t, path: '/leads/l1');
    await tap(t, find.byTooltip('Durumu değiştir'));
    await tap(t, find.text('Kaybedildi'));
    expect(find.text('Satış kaybedildi'), findsOneWidget);
    expect(find.text('NEW -> LOST'), findsOneWidget);
    expect(f.writes.single.method, 'PATCH');
  });
  testWidgets('Aktivite ekleme, boş metin engeli ve sayfanın sıfırlanması', (
    t,
  ) async {
    final f = Fixture()
      ..paged = true
      ..item = {...activity};
    await f.open(t, path: '/leads/l1');
    await tap(t, find.byTooltip('Sonraki sayfa'));
    expect(f.adapter.calls.last.queryParameters['page'], 1);
    await tap(t, find.text('Aktivite ekle'));
    expect(f.writes, isEmpty);
    await t.enterText(find.byType(TextField), 'Müşteri arandı');
    await tap(t, find.text('Aktivite ekle'));
    expect(find.text('Müşteri arandı'), findsOneWidget);
    expect(f.adapter.calls.last.queryParameters['page'], 0);
    expect(f.writes.single.path, 'leads/l1/activities');
  });
  testWidgets('Silme onayı iptal ve kabul', (t) async {
    final f = Fixture();
    await f.open(t, path: '/leads/l1');
    await tap(t, find.text('Sil'));
    await tap(t, find.text('Vazgeç'));
    expect(f.writes, isEmpty);
    await tap(t, find.text('Sil'));
    await tap(t, find.text('Sil').last);
    expect(f.writes.single.method, 'DELETE');
    expect(find.byType(EmptyState), findsOneWidget);
  });
  testWidgets('Salt okunur profil ve doğrudan form rotası', (t) async {
    final f = Fixture(permissions: ['leads.read']);
    await f.open(t);
    expect(find.byTooltip('Yeni fırsat'), findsNothing);
    await tap(t, find.text('Yeni teklif'));
    expect(find.byTooltip('Durumu değiştir'), findsNothing);
    expect(find.text('Aktivite geçmişi'), findsNothing);
    expect(find.text('Düzenle'), findsNothing);
    expect(find.text('Sil'), findsNothing);
    f.container.read(routerProvider).go('/leads/new');
    await t.pumpAndSettle();
    expect(find.text('Erişim izniniz yok'), findsOneWidget);
    expect(f.adapter.calls.any((r) => r.path.endsWith('activities')), isFalse);
  });
  testWidgets('Şirket ve kullanıcı değişince önceki fırsat bırakılır', (
    t,
  ) async {
    final f = Fixture();
    await f.open(t);
    for (final field in ['companyId', 'id']) {
      f.record = {...lead, 'title': field};
      f.session.updateProfile({field: 'other'});
      await t.pumpAndSettle();
      expect(find.text(field), findsOneWidget);
      expect(find.text('Yeni teklif'), findsNothing);
    }
    await expectLater(
      f.container.read(leadActionsProvider).delete(key),
      throwsA(isA<ApiError>()),
    );
    expect(f.writes, isEmpty);
  });
  testWidgets('Dar ekran ve büyük metinle liste, detay ve form', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 640);
    t.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final f = Fixture()..record = {...lead, 'estimatedValue': 999999999999.99};
    await f.open(t);
    await tap(t, find.text('Yeni teklif'));
    await tap(t, find.text('Düzenle'));
    t.view.viewInsets = const FakeViewPadding(bottom: 240);
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Kaydet'));
    expect(t.takeException(), isNull);
  });
}
