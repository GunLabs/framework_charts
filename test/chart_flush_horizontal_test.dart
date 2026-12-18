import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:framework_charts/framework_charts.dart';

void main() {
  testWidgets('默认饼图仍有全屏按钮和左右内边距', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CustomSyncfusionPieChart(data: [], title: '占比'),
        ),
      ),
    );
    expect(find.byIcon(Icons.fullscreen), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Padding &&
            widget.padding == const EdgeInsets.fromLTRB(20, 16, 16, 8),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Padding &&
            widget.padding == const EdgeInsets.all(20),
      ),
      findsOneWidget,
    );
  });

  testWidgets('贴边饼图没有全屏按钮，左右内边距为 0', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CustomSyncfusionPieChart(
            data: [],
            title: '占比',
            flushHorizontal: true,
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.fullscreen), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Padding &&
            widget.padding == const EdgeInsets.fromLTRB(0, 16, 0, 8),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Padding &&
            widget.padding == const EdgeInsets.fromLTRB(0, 20, 0, 20),
      ),
      findsOneWidget,
    );
  });

  testWidgets('贴边折线上下仍是 16', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CustomSyncfusionLineChart(
            series: [],
            title: '趋势',
            flushHorizontal: true,
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.fullscreen), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Padding &&
            widget.padding == const EdgeInsets.fromLTRB(0, 16, 0, 16),
      ),
      findsOneWidget,
    );
  });
}
