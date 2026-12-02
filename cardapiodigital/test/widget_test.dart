import 'package:flutter_test/flutter_test.dart';

import 'package:cardapiodigital/main.dart';

void main() {
  testWidgets('Cardápio abre no Início e troca de categoria',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Início'), findsOneWidget);

    await tester.tap(find.text('Bebidas'));
    await tester.pump();
    expect(find.text('Suco Natural'), findsOneWidget);
  });
}
