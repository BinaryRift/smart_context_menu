// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
// ignore: implementation_imports
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_standard_surface.dart';
import 'package:smart_context_menu_example/main.dart';
import 'package:smart_context_menu_example/pages/files/ui/files_page.dart';
import 'package:smart_context_menu_example/pages/lab/ui/lab_page.dart';
import 'package:smart_context_menu_example/resources/app_theme/gradient_surface.dart';

import 'helpers/chat_tester.dart';
import 'helpers/menu_tester.dart';

void main() {
  /// Opens the settings sheet from the gear of the current tab.
  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byIcon(CupertinoIcons.gear));
    await tester.pumpAndSettle();
  }

  Finder switchOf(String title) => find.descendant(
    of: find.widgetWithText(CupertinoListTile, title),
    matching: find.byType(CupertinoSwitch),
  );

  testWidgets('opens on the Files tab', (tester) async {
    await tester.pumpWidget(const ExampleApp());

    expect(find.byType(FilesPage), findsOneWidget);
    expect(find.byType(LabPage), findsNothing);
  });

  testWidgets('switches tabs', (tester) async {
    await tester.pumpWidget(const ExampleApp());

    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();

    expect(find.byType(LabPage), findsOneWidget);
    expect(find.text('All submenu types'), findsOneWidget);
  });

  testWidgets('the gear opens the settings and Done closes them', (
    tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());

    await openSettings(tester);
    expect(find.text('Haptics'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Haptics'), findsNothing);
  });

  testWidgets('the settings change the theme of all menus', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    SmartContextMenuThemeData theme() =>
        SmartContextMenuTheme.of(tester.element(find.byType(FilesPage)));
    expect(theme().config.enableHaptics, isTrue);
    expect(theme().config.enableSwipeBack, isTrue);
    expect(theme().config.moveBackDown, isFalse);
    expect(theme().style.surface, SmartContextMenuSurface.glass);
    expect(theme().style.backgroundBlur, isNull);

    await openSettings(tester);
    await tester.tap(switchOf('Background blur'));
    await tester.tap(switchOf('Haptics'));
    await tester.tap(switchOf('Swipe back'));
    await tester.tap(switchOf('Move back down'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();

    expect(theme().config.enableHaptics, isFalse);
    expect(theme().config.enableSwipeBack, isFalse);
    expect(theme().config.moveBackDown, isTrue);
    expect(theme().style.surface, SmartContextMenuSurface.standard);
    expect(theme().style.backgroundBlur, SmartContextMenuBlur.medium);
    // The base theme of the app stays.
    expect(theme().style.standardStyle.blur, SmartContextMenuBlur.small);

    await tester.tap(switchOf('Background blur'));
    await tester.pumpAndSettle();
    expect(theme().style.backgroundBlur, isNull);
  });

  testWidgets('Custom switches both chat panels to Standard in high contrast', (
    tester,
  ) async {
    await tester.openChat();
    await openSettings(tester);
    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final theme = SmartContextMenuTheme.of(tester.element(myMessage));
    expect(theme.style.surface, gradientSurface);
    await tester.openMenu(myMessage);
    await tester.pumpAndSettle();
    final panels = find.byType(SmartContextMenuPanel);
    final gradients = find.descendant(
      of: panels,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).gradient is LinearGradient,
      ),
    );
    expect(panels, findsNWidgets(2));
    for (final content in [find.text('Reply'), find.text('👍')]) {
      expect(find.ancestor(of: content, matching: gradients), findsOneWidget);
    }

    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(highContrast: true);
    await tester.pumpAndSettle();
    expect(gradients, findsNothing);
    expect(find.byType(SmartContextMenuStandardSurface), findsNWidgets(2));
    expect(find.text('Reply').hitTestable(), findsOneWidget);
    expect(find.text('👍').hitTestable(), findsOneWidget);
  });

  testWidgets('Show touches draws a circle under the finger', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    final circle = find.byWidgetPredicate(
      (widget) => widget.runtimeType.toString() == '_TouchCircle',
    );

    await openSettings(tester);
    await tester.ensureVisible(switchOf('Show touches'));
    await tester.tap(switchOf('Show touches'));
    await tester.pumpAndSettle();
    // The app below is not rebuilt: the settings stay open.
    expect(find.text('Haptics'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(FilesPage)),
    );
    await tester.pump();
    expect(circle, findsOneWidget);

    // Fades out after the finger is lifted.
    await gesture.up();
    await tester.pump();
    expect(circle, findsOneWidget);
    await tester.pumpAndSettle();
    expect(circle, findsNothing);
  });

  testWidgets('the theme setting changes the brightness', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    Brightness brightness() =>
        CupertinoTheme.brightnessOf(tester.element(find.byType(FilesPage)));
    expect(brightness(), Brightness.light);

    await openSettings(tester);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(brightness(), Brightness.dark);
  });

  testWidgets('the RTL setting applies to the app and menu route', (
    tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());
    await openSettings(tester);

    await tester.tap(switchOf('RTL layout'));
    await tester.pumpAndSettle();
    expect(find.text('Swipe left in a submenu to go back'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(FilesPage))),
      TextDirection.rtl,
    );

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.openMenu(find.text('Contract.pdf').first);
    expect(
      Directionality.of(tester.element(find.text('Share'))),
      TextDirection.rtl,
    );
  });

  testWidgets('a Lab card opens its menu', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();

    await tester.openMenu(find.text('All submenu types'));

    expect(find.text('Recent files'), findsOneWidget);
  });
}
