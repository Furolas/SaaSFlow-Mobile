import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'account_test.dart' show AccountFixture, grants;

void main() {
  for (final scale in [1.6, 2.0]) {
    Future<void> open(WidgetTester t, String path) async {
      await t.binding.setSurfaceSize(const Size(320, 640));
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(() => t.binding.setSurfaceSize(null));
      final f = AccountFixture(
        permissions: [
          ...grants,
          'customers.create',
          'customers.read',
          'users.create',
          'users.read',
        ],
      );
      await f.open(t, path: path);
    }

    for (final (path, label, index) in [
      ('/customers/new', 'E-posta (isteğe bağlı)', 1),
      ('/users/new', 'Parola tekrar', 3),
    ]) {
      testWidgets('$path $label 320×640 ×$scale', (t) async {
        await open(t, path);
        final input = find.byType(TextFormField).at(index);
        await t.ensureVisible(input);
        await t.pumpAndSettle();
        final caption = find.text(label);
        final paragraph = t.renderObject<RenderParagraph>(caption);
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(paragraph.textScaler.scale(14), closeTo(14 * scale, .01));
        expect(
          t.getBottomLeft(caption).dy,
          lessThanOrEqualTo(t.getTopLeft(input).dy),
        );
        expect(t.getSemantics(input).label, contains(label));
        if (index == 3) {
          expect(
            find.byTooltip('Parola tekrar alanındaki metni göster'),
            findsOneWidget,
          );
        }
        final fields = find.byType(TextFormField);
        final editable = find.byType(EditableText);
        final name = 'Uzun Örnek Ad Soyad ' * 5;
        final email = '${'uzun' * 14}@example.invalid';
        await t.enterText(fields.first, name);
        for (var i = 1; i < fields.evaluate().length; i++) {
          await t.testTextInput.receiveAction(TextInputAction.next);
          await t.pumpAndSettle();
          expect(
            t.widget<EditableText>(editable.at(i)).focusNode.hasFocus,
            isTrue,
            reason: 'alan $i',
          );
          if (i == 1) await t.enterText(fields.at(i), email);
        }
        expect(t.widget<EditableText>(editable.first).controller.text, name);
        expect(t.widget<EditableText>(editable.at(1)).controller.text, email);
        await t.ensureVisible(input);
        await t.pumpAndSettle();
        expect(t.getSemantics(input).label, contains(label));
        if (index == 3) {
          final toggle = find.byTooltip(
            'Parola tekrar alanındaki metni göster',
          );
          await t.tap(toggle);
          await t.pumpAndSettle();
          expect(
            find.byTooltip('Parola tekrar alanındaki metni gizle'),
            findsOneWidget,
          );
          expect(t.widget<EditableText>(editable.at(2)).obscureText, isTrue);
          expect(t.widget<EditableText>(editable.at(3)).obscureText, isFalse);
        }
        final save = find.text('Kaydet');
        await t.ensureVisible(save);
        await t.pumpAndSettle();
        expect(t.getSemantics(save).label, contains('Kaydet'));
        expect(t.takeException(), isNull);
      });
    }
    testWidgets('S16 kota başlığı tam satır 320×640 ×$scale', (t) async {
      await open(t, '/subscription');
      final label = find.text('Kullanıcılar').first;
      await t.ensureVisible(label);
      await t.pumpAndSettle();
      final value = find.text('3 / 10  ·  %30');
      expect(
        t.getTopLeft(value).dy,
        greaterThanOrEqualTo(t.getBottomLeft(label).dy),
      );
      expect(t.getSize(label).width, greaterThanOrEqualTo(220));
      expect(
        find.bySemanticsLabel('Kullanıcılar, 3 / 10  ·  %30'),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    });
  }
}
