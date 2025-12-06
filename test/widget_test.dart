import 'package:flutter_test/flutter_test.dart';
import 'package:healthmate/main.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const HealthMateApp());
    await tester.pumpAndSettle();
    expect(find.text('HealthMate — Login'), findsOneWidget);
  });
}
