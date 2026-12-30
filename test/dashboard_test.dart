import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saasflow_mobile/app/app.dart';
import 'package:saasflow_mobile/app/components.dart';
import 'package:saasflow_mobile/core/http/api_client.dart';
import 'package:saasflow_mobile/core/http/api_models.dart';
import 'package:saasflow_mobile/features/auth/models.dart';
import 'package:saasflow_mobile/features/auth/session.dart';
import 'package:saasflow_mobile/features/dashboard/cards.dart';
import 'package:saasflow_mobile/features/dashboard/dashboard.dart';
import 'package:saasflow_mobile/features/dashboard/providers.dart';
import 'package:saasflow_mobile/features/dashboard/repository.dart';
import 'package:saasflow_mobile/features/dashboard/screen.dart';

import 'api_layer_test.dart' show StubAdapter;

JsonObject response({bool empty = false}) => {
  'customers': empty ? 0 : 17,
  'activeUsers': 3,
  'teams': 2,
  'leadsByStatus': {
    'NEW': empty ? 0 : 5,
    'CONTACTED': empty ? 0 : 1,
    'QUALIFIED': empty ? 0 : 4,
    'PROPOSAL': empty ? 0 : 6,
    'WON': empty ? 0 : 7,
    'LOST': empty ? 0 : 8,
  },
  'quota': {
    'users': {'used': 3, 'max': 10},
    'customers': {'used': empty ? 0 : 17, 'max': 100},
    'leads': {'used': empty ? 0 : 31, 'max': 50},
    'teams': {'used': 2, 'max': 4},
  },
};

class TestSession extends SessionController {
  TestSession(this.permissions);
  final List<String> permissions;
  @override
  SessionState build() => SessionState(
    Phase.active,
    user: UserProfile.fromJson({
      'id': 'test',
      'companyId': 'company',
      'companyName': 'Örnek Şirket',
      'fullName': 'Deniz Test',
      'email': 'test@example.invalid',
      'role': 'OWNER',
      'permissions': permissions,
    }),
  );
  void updateProfile(JsonObject updates) {
    state = SessionState(
      Phase.active,
      user: UserProfile.fromJson({...state.user!.toJson(), ...updates}),
    );
  }

  void signOut() => state = const SessionState(Phase.signedOut);
}

class DashboardStub implements DashboardRepository {
  DashboardStub(this.load);
  final Future<Dashboard> Function() load;
  int calls = 0;
  @override
  Future<Dashboard> fetch() {
    calls++;
    return load();
  }
}

ProviderContainer setup(
  DashboardStub stub, {
  List<String> permissions = const [
    'dashboard.read',
    'profile.read',
    'notifications.read',
  ],
}) {
  final container = ProviderContainer(
    overrides: [
      sessionProvider.overrideWith(() => TestSession(permissions)),
      dashboardRepositoryProvider.overrideWithValue(stub),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> open(WidgetTester tester, ProviderContainer container) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const RouterApp()),
  );
}

void main() {
  test('Altı durum, dört kota ve toplam JSON ile eşleşir', () {
    final dashboard = Dashboard.fromJson(response());
    expect(dashboard.toJson(), response());
    expect(dashboard.totalLeads, 31);
    expect(dashboard.quota[Resource.leads]?.max, 50);
    expect(dashboard.emptyCrm, isFalse);
  });

  test('Eksik, negatif veya ondalıklı sayaçlar sıfıra dönüşmez', () {
    for (final bad in [
      {'teams': -1},
      {'activeUsers': 2.5},
      {'leadsByStatus': {}},
      {'quota': {}},
      {'customers': null},
    ]) {
      expect(
        () => Dashboard.fromJson({...response(), ...bad}),
        throwsFormatException,
      );
    }
  });

  test(
    'Repository yapılandırılmış API adresine yetkili GET gönderir',
    () async {
      final adapter = StubAdapter(
        (_) => ResponseBody.fromString(jsonEncode(response()), 200),
      );
      final client = ApiClient(
        baseUrl: 'https://example.invalid/api/v1',
        adapter: adapter,
        readToken: () => 'fixture',
      );
      addTearDown(client.close);
      expect((await DashboardRepository(client).fetch()).customers, 17);
      final request = adapter.calls.single;
      expect(request.method, 'GET');
      expect(
        request.uri.toString(),
        'https://example.invalid/api/v1/dashboard',
      );
      expect(request.headers['Authorization'], 'Bearer fixture');
      expect(request.data, isNull);
    },
  );

  test('Repository geçersiz yanıtı ve HTTP 403 hatasını ayırır', () async {
    for (final entry in {
      200: ApiFailure.invalidResponse,
      403: ApiFailure.forbidden,
    }.entries) {
      final client = ApiClient(
        baseUrl: 'https://example.invalid/api/v1',
        readToken: () => 'fixture',
        adapter: StubAdapter((_) => ResponseBody.fromString('{}', entry.key)),
      );
      addTearDown(client.close);
      await expectLater(
        DashboardRepository(client).fetch(),
        throwsA(isA<ApiError>().having((e) => e.kind, 'kind', entry.value)),
      );
    }
  });

  test(
    'Şirket değişince eski sayaçlar gizlenir, izin kaldırılınca veri bırakılır',
    () async {
      final next = Completer<Dashboard>();
      var switched = false;
      final stub = DashboardStub(
        () => switched
            ? next.future
            : Future.value(Dashboard.fromJson(response())),
      );
      final container = setup(stub);
      container.listen(dashboardProvider, (_, _) {});
      final session = container.read(sessionProvider.notifier) as TestSession;
      await container.pump();
      expect(container.read(dashboardProvider).requireValue.customers, 17);
      switched = true;
      session.updateProfile({'companyId': 'other', 'id': 'other-user'});
      expect(container.read(dashboardProvider).value, isNull);
      next.complete(Dashboard.fromJson(response(empty: true)));
      await container.pump();
      expect(container.read(dashboardProvider).requireValue.customers, 0);
      session.updateProfile({
        'permissions': ['profile.read'],
      });
      expect(container.read(dashboardProvider).value, isNull);
      expect(stub.calls, 2);
    },
  );

  test('Provider yüklenir ve çıkışta önceki şirket verisini bırakır', () async {
    final stub = DashboardStub(() async => Dashboard.fromJson(response()));
    final container = setup(stub);
    container.listen(dashboardProvider, (_, _) {});
    expect(container.read(dashboardProvider).isLoading, isTrue);
    await container.pump();
    expect(container.read(dashboardProvider).requireValue.totalLeads, 31);
    (container.read(sessionProvider.notifier) as TestSession).signOut();
    expect(container.read(dashboardProvider).error, isA<ApiError>());
    expect(container.read(dashboardProvider).value, isNull);
    expect(stub.calls, 1);
  });

  testWidgets(
    'OWNER bile dashboard.read olmadan rotayı açamaz ve GET gönderemez',
    (tester) async {
      final stub = DashboardStub(() async => Dashboard.fromJson(response()));
      final container = setup(stub, permissions: ['profile.read']);
      await open(tester, container);
      await tester.pumpAndSettle();
      container.read(routerProvider).go('/dashboard');
      await tester.pumpAndSettle();
      expect(find.byType(DashboardScreen), findsNothing);
      expect(find.text('Erişim izniniz yok'), findsOneWidget);
      expect(stub.calls, 0);
    },
  );

  testWidgets('İlk yükleme, hata, tekrar deneme ve gerçek sıfırlar', (
    tester,
  ) async {
    final pending = Completer<Dashboard>();
    var retry = false;
    final stub = DashboardStub(
      () => retry
          ? Future.value(Dashboard.fromJson(response(empty: true)))
          : pending.future,
    );
    await open(tester, setup(stub));
    await tester.pump();
    expect(find.byType(LoadingState), findsOneWidget);
    pending.completeError(const ApiError(ApiFailure.connection));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorState), findsOneWidget);
    expect(stub.calls, 1);
    retry = true;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(stub.calls, 2);
    expect(find.byType(EmptyState), findsOneWidget);
    expect(
      find.descendant(of: find.byType(Metrics), matching: find.text('0')),
      findsNWidgets(2),
    );
    expect(find.text('0 / 50'), findsOneWidget);
  });

  testWidgets('Sayaçlar, dağılım, kotalar, profil ve çekerek yenileme', (
    tester,
  ) async {
    final stub = DashboardStub(() async => Dashboard.fromJson(response()));
    await open(tester, setup(stub));
    await tester.pumpAndSettle();
    for (final text in [
      'Merhaba, Deniz',
      'Örnek Şirket',
      '17',
      '3',
      '2',
      '31',
      '3 / 10',
      '17 / 100',
      '31 / 50',
      '2 / 4',
      'Profilim',
    ]) {
      expect(find.text(text), findsWidgets);
    }
    for (final stage in LeadStage.values) {
      expect(find.text(stage.label), findsOneWidget);
    }
    expect(find.byTooltip('Bildirimler'), findsOneWidget);
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(stub.calls, 2);
    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Deniz Test'), findsOneWidget);
  });

  testWidgets('Dar ekran ve iki kat yazı ölçeğinde izinsiz işlemler gizli', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final stub = DashboardStub(() async => Dashboard.fromJson(response()));
    await open(tester, setup(stub, permissions: ['dashboard.read']));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Profil'), findsNothing);
    expect(find.byTooltip('Bildirimler'), findsNothing);
    expect(find.text('Profilim'), findsNothing);
    await tester.ensureVisible(find.text('2 / 4'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
