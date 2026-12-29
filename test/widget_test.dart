import 'package:flutter_test/flutter_test.dart';
import 'package:saasflow_mobile/app/app.dart';

void main() {
  testWidgets('Başlangıç ekranında SaaSFlow görünür', (tester) async {
    await tester.pumpWidget(const SaaSFlowApp());
    expect(find.text('SaaSFlow'), findsOneWidget);
  });
}
