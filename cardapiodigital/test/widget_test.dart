import 'package:flutter_test/flutter_test.dart';

import 'package:cardapiodigital/main.dart';

void main() {
  testWidgets('Cardápio abre e troca de categoria', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Cardápio Digital'), findsOneWidget);
    expect(find.text('Feijoada Completa'), findsOneWidget);

    await tester.tap(find.text('Bebidas'));
    await tester.pump();

    expect(find.text('Café Expresso'), findsOneWidget);
  });
}
