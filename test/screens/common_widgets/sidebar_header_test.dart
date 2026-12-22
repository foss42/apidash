import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apidash/providers/ui_providers.dart';
import 'package:apidash/screens/common_widgets/sidebar_header.dart';
import 'package:apidash/widgets/menu_sidebar_top.dart';
import '../../test_consts.dart';

Widget buildHeader({VoidCallback? onImport}) {
  return ProviderScope(
    overrides: [
      saveDataStateProvider.overrideWith((ref) => false),
      hasUnsavedChangesProvider.overrideWith((ref) => false),
    ],
    child: MaterialApp(
      theme: kThemeDataLight,
      home: Scaffold(body: SidebarHeader(onImport: onImport)),
    ),
  );
}

void main() {
  group('Testing Sidebar Header', () {
    testWidgets('Import menu is hidden when onImport is not provided', (
      tester,
    ) async {
      await tester.pumpWidget(buildHeader());

      expect(find.byType(SidebarTopMenu), findsNothing);
    });
  });
  testWidgets('Import menu is shown and calls onImport when provided', (
    tester,
  ) async {
    var importCalled = false;

    await tester.pumpWidget(buildHeader(onImport: () => importCalled = true));

    expect(find.byType(SidebarTopMenu), findsOneWidget);

    await tester.tap(find.byType(SidebarTopMenu));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Import'));
    await tester.pumpAndSettle();

    expect(importCalled, true);
  });
}
