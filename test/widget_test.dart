import 'package:flutter_test/flutter_test.dart';
import 'package:donapp_access/main.dart';

void main() {
  testWidgets('App loads welcome screen', (tester) async {
    await tester.pumpWidget(const DonappAccessApp());
    await tester.pumpAndSettle();
    expect(find.text('Crear Cuenta'), findsOneWidget);
  });
}
