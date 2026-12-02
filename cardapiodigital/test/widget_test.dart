import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cardapiodigital/main.dart';

void main() {
  testWidgets('Abre um prato e mostra os ingredientes',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    expect(find.text('Início'), findsOneWidget);

    await tester.tap(find.text('Prato Principal'));
    await tester.pump();
    expect(find.text('Filé Mignon ao Molho Madeira'), findsOneWidget);

    await tester.tap(find.text('Filé Mignon ao Molho Madeira'));
    await tester.pump();
    expect(find.text('Ingredientes'), findsOneWidget);
  });
}
