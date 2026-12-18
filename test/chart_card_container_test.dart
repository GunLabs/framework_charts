import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:framework_charts/src/chart_card_container.dart';

void main() {
  testWidgets('默认仍是 Card', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ChartCardContainer(child: Text('图')),
      ),
    );
    expect(find.byType(Card), findsOneWidget);
    expect(find.text('图'), findsOneWidget);
  });

  testWidgets('showCard 为 false 时没有 Card', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ChartCardContainer(showCard: false, child: Text('图')),
      ),
    );
    expect(find.byType(Card), findsNothing);
    expect(find.text('图'), findsOneWidget);
  });
}
