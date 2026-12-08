import 'package:flutter_test/flutter_test.dart';

import 'package:coffee_shypkin/main.dart';

void main() {
  testWidgets('Menu screen renders greeting and products', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CoffeeApp());

    expect(find.text('Кав\'ярня «Зерно»'), findsOneWidget);
    expect(find.text('Доброго дня!'), findsOneWidget);
    expect(find.text('Виконав: Шипкін Д. А., гр. ІПЗ-42'), findsOneWidget);
  });
}
