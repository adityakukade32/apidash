import 'package:apidash/consts.dart';
import 'package:apidash/models/models.dart';
import 'package:apidash/providers/providers.dart';
import 'package:apidash/screens/settings_page.dart';
import 'package:apidash/widgets/widgets.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpSettingsPage(
    WidgetTester tester, {
    required SupportedUriSchemes defaultUriScheme,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            (ref) => ThemeStateNotifier(
              settingsModel: SettingsModel(defaultUriScheme: defaultUriScheme),
            ),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: SettingsPage())),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Default URI Scheme preview omits enum type name for HTTPS', (
    WidgetTester tester,
  ) async {
    await pumpSettingsPage(
      tester,
      defaultUriScheme: SupportedUriSchemes.https,
    );

    expect(find.text('$kDefaultUri → https://$kDefaultUri'), findsOneWidget);
    expect(find.textContaining('SupportedUriSchemes.'), findsNothing);
  });

  testWidgets('Default URI Scheme preview omits enum type name for HTTP', (
    WidgetTester tester,
  ) async {
    await pumpSettingsPage(tester, defaultUriScheme: SupportedUriSchemes.http);

    expect(find.text('$kDefaultUri → http://$kDefaultUri'), findsOneWidget);
    expect(find.textContaining('SupportedUriSchemes.'), findsNothing);
  });

  testWidgets('Default URI Scheme preview updates when selection changes', (
    WidgetTester tester,
  ) async {
    await pumpSettingsPage(
      tester,
      defaultUriScheme: SupportedUriSchemes.https,
    );

    expect(find.text('$kDefaultUri → https://$kDefaultUri'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(DefaultUriSchemePopupMenu),
        matching: find.byIcon(Icons.unfold_more),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(SupportedUriSchemes.http.name).last);
    await tester.pumpAndSettle();

    expect(find.text('$kDefaultUri → http://$kDefaultUri'), findsOneWidget);
    expect(find.textContaining('SupportedUriSchemes.'), findsNothing);
  });
}
