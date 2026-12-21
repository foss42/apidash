import 'package:apidash/widgets/tabbar_segmented.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestHarness extends StatefulWidget {
  const _TestHarness({
    required this.controller,
    this.tabWidth = 140,
    this.tabHeight = 32,
  });

  final TabController controller;
  final double tabWidth;
  final double tabHeight;

  @override
  State<_TestHarness> createState() => _TestHarnessState();
}

class _TestHarnessState extends State<_TestHarness> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: SegmentedTabbar(
          tabWidth: widget.tabWidth,
          tabHeight: widget.tabHeight,
          controller: widget.controller,
          tabs: const [
            Tab(text: 'Params'),
            Tab(text: 'Headers'),
            Tab(text: 'Body'),
          ],
        ),
      ),
    );
  }
}

void main() {
  testWidgets('SegmentedTabbar shows tabs and switches on tap', (tester) async {
    final controller = TabController(length: 3, vsync: const TestVSync());
    addTearDown(controller.dispose);

    await tester.pumpWidget(_TestHarness(controller: controller));

    expect(find.text('Params'), findsOneWidget);
    expect(find.text('Headers'), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);
    expect(controller.index, 0);

    await tester.tap(find.text('Headers'));
    await tester.pumpAndSettle();

    expect(controller.index, 1);
  });

  testWidgets('SegmentedTabbar sizes itself from tab count', (tester) async {
    final controller = TabController(length: 3, vsync: const TestVSync());
    addTearDown(controller.dispose);

    await tester.pumpWidget(_TestHarness(controller: controller));

    final size = tester.getSize(
      find
          .descendant(
            of: find.byType(SegmentedTabbar),
            matching: find.byType(Container),
          )
          .first,
    );

    expect(size.width, 140 * 3 + 8);
    expect(size.height, 32);
  });

  testWidgets('SegmentedTabbar respects custom tab size', (tester) async {
    final controller = TabController(length: 3, vsync: const TestVSync());
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _TestHarness(controller: controller, tabWidth: 100, tabHeight: 20),
    );

    final size = tester.getSize(
      find
          .descendant(
            of: find.byType(SegmentedTabbar),
            matching: find.byType(Container),
          )
          .first,
    );

    expect(size.width, 100 * 3 + 8);
    expect(size.height, 20);
  });
}
