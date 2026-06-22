import 'package:flutter_test/flutter_test.dart';
import 'package:esev_app/main.dart';

void main() {
  testWidgets('ESEV app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const EsevApp());
    await tester.pumpAndSettle();

    expect(find.text('Esenler Belediyesi\nSanat Evi'), findsOneWidget);
  });
}
