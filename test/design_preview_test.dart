import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saasflow_mobile/app/preview.dart';
import 'package:saasflow_mobile/app/components.dart';

void main() {
  testWidgets('Arama sonucu ve ekran durumları etkileşimlidir', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: DesignPreview())),
    );
    expect(find.byType(StatCard), findsOneWidget);
    await tester.tap(find.byTooltip('Customers'));
    await tester.pumpAndSettle();
    expect(find.byType(StatusChip), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pump();
    expect(find.byType(EmptyState), findsOneWidget);
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yükleme'));
    await tester.pump();
    expect(find.byType(LoadingState), findsOneWidget);
    await tester.tap(find.text('Hata'));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorState), findsOneWidget);
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.byType(EmptyState), findsOneWidget);
  });

  testWidgets('Dar ekranda büyütülmüş yazı, klavye ve taslak onayı', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: DesignPreview())),
    );
    await tester.tap(find.byTooltip('Leads'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byType(AppTextField),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Taslak');
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNavigation), findsNothing);
    final clear = find.text('Taslağı temizle');
    await tester.drag(find.byType(ListView), const Offset(0, -480));
    await tester.pumpAndSettle();
    await tester.ensureVisible(clear);
    await tester.pumpAndSettle();
    await tester.tap(clear);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmationDialog), findsOneWidget);
    await tester.ensureVisible(find.text('Vazgeç'));
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(find.text('Taslak'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -480));
    await tester.pumpAndSettle();
    await tester.ensureVisible(clear);
    await tester.pumpAndSettle();
    await tester.tap(clear);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Temizle'));
    await tester.tap(find.text('Temizle'));
    await tester.pumpAndSettle();
    expect(find.text('Taslak'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
