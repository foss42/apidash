import 'package:apidash/consts.dart';
import 'package:apidash/models/models.dart';
import 'package:apidash/providers/providers.dart';
import 'package:apidash/screens/settings_page.dart';
import 'package:apidash/widgets/popup_menu_uri.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpSettingsPage(
  WidgetTester tester, {
  required SettingsModel initialSettings,
}) async {
  tester.view.physicalSize = const Size(1200, 1000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsProvider.overrideWith(
          (ref) => ThemeStateNotifier(settingsModel: initialSettings),
        ),
      ],
      child: const MaterialApp(home: Scaffold(body: SettingsPage())),
    ),
  );
  // Flush any asynchronous system-font load notification queued during the
  // first build so no frame callback remains scheduled at test teardown.
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Default URI Scheme preview omits enum type name for HTTPS', (
    tester,
  ) async {
    await _pumpSettingsPage(
      tester,
      initialSettings: const SettingsModel(
        defaultUriScheme: SupportedUriSchemes.https,
      ),
    );

    expect(find.text('$kDefaultUri → https://$kDefaultUri'), findsOneWidget);
    expect(find.textContaining('SupportedUriSchemes'), findsNothing);
  });

  testWidgets('Default URI Scheme preview omits enum type name for HTTP', (
    tester,
  ) async {
    await _pumpSettingsPage(
      tester,
      initialSettings: const SettingsModel(
        defaultUriScheme: SupportedUriSchemes.http,
      ),
    );

    expect(find.text('$kDefaultUri → http://$kDefaultUri'), findsOneWidget);
    expect(find.textContaining('SupportedUriSchemes'), findsNothing);
  });

  testWidgets(
    'switching Default URI Scheme updates URL preview without enum prefix',
    (tester) async {
      await _pumpSettingsPage(
        tester,
        initialSettings: const SettingsModel(
          defaultUriScheme: SupportedUriSchemes.https,
        ),
      );

      expect(find.text('$kDefaultUri → https://$kDefaultUri'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(DefaultUriSchemePopupMenu),
          matching: find.byType(PopupMenuButton<SupportedUriSchemes>),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(PopupMenuItem<SupportedUriSchemes>),
          matching: find.text('http'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('$kDefaultUri → http://$kDefaultUri'), findsOneWidget);
      expect(find.textContaining('SupportedUriSchemes'), findsNothing);
    },
  );
}
