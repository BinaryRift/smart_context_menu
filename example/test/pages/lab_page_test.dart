import 'dart:ui' as ui show Brightness, ImageFilter;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart'
    show
        CupertinoIcons,
        CupertinoDynamicColor,
        CupertinoListSection,
        CupertinoListTile,
        CupertinoModalPopupRoute,
        CupertinoSlider,
        CupertinoSwitch,
        CupertinoTextField;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
// ignore: implementation_imports
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_glass_surface.dart';
// ignore: implementation_imports
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_highlight.dart';
import 'package:smart_context_menu_example/core/ui/reactions_bar.dart';
import 'package:smart_context_menu_example/pages/lab/ui/surface_settings_sheet.dart';
import 'package:smart_context_menu_example/pages/settings/ui/settings_sheet.dart';

import '../helpers/menu_tester.dart';

void main() {
  Finder slider(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.label == label,
    ),
    matching: find.byType(CupertinoSlider),
  );

  Future<void> resetSettings(WidgetTester tester) async {
    final reset = find.text('Reset');
    final scrollable = find
        .descendant(
          of: find.byType(SurfaceSettingsSheet),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(reset, 150, scrollable: scrollable);
    await tester.pumpAndSettle();
    await tester.tap(reset);
    await tester.pumpAndSettle();
  }

  final highlight = find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint &&
        widget.foregroundPainter is SmartContextMenuHighlightPainter,
  );

  testWidgets('Rendering links directly to the supported shader test', (
    tester,
  ) async {
    await tester.pumpPhoneApp();
    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();

    final rendering = find.widgetWithText(CupertinoListSection, 'Rendering');
    final tiles = find.descendant(
      of: rendering,
      matching: find.byType(CupertinoListTile),
    );
    final supported = kIsWeb || ui.ImageFilter.isShaderFilterSupported;
    expect(
      tester
          .widgetList<CupertinoListTile>(tiles)
          .map((tile) => (tile.title as Text).data),
      ['Liquid Glass', if (supported) 'Shader test'],
    );
    if (supported) {
      await tester.tap(find.text('Shader test'));
      // The Web sampler loads the shader and captures its image asynchronously.
      if (kIsWeb) await tester.settleMenu();
      await tester.pumpAndSettle();
      expect(find.text('Drag to move the glass'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(rendering, findsOneWidget);
    }

    await tester.tap(find.text('Liquid Glass'));
    await tester.pumpAndSettle();
    expect(find.text('Preview'), findsOneWidget);
    expect(find.text('Shader test'), findsNothing);
  });

  testWidgets('high contrast uses Standard for the menu and submenu', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(highContrast: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpPhoneApp();
    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    expect(find.text('Rendering'), findsOneWidget);

    await tester.tap(find.text('Liquid Glass'));
    await tester.pumpAndSettle();
    expect(find.text('Preview'), findsOneWidget);
    expect(find.text('Standard'), findsOneWidget);

    await tester.tap(find.byIcon(CupertinoIcons.gear));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(CupertinoListTile, 'Background blur'),
        matching: find.byType(CupertinoSwitch),
      ),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(SettingsSheet),
        matching: find.text('Standard'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    final preview = tester.element(find.text('Open menu'));
    final menu = preview.findAncestorWidgetOfExactType<SmartContextMenu>()!;
    final appStyle = SmartContextMenuTheme.of(preview).style;
    expect(appStyle.surface, SmartContextMenuSurface.standard);
    expect(appStyle.backgroundBlur, SmartContextMenuBlur.medium);
    expect(menu.config!.style.surface, SmartContextMenuSurface.glass);
    expect(menu.config!.style.backgroundBlur, isNull);
    expect(MediaQuery.highContrastOf(preview), isTrue);

    await tester.tap(find.text('Open menu'));
    await tester.settleMenu();
    final glass = find.byType(SmartContextMenuGlassSurface);
    expect(glass, findsNothing);
    final surface = tester.element(highlight);
    await tester.tap(find.text('Browse folders'));
    await tester.pumpAndSettle();
    expect(tester.element(highlight), same(surface));
    expect(find.text('Project 1'), findsOneWidget);
    expect(find.text('Project 18').hitTestable(), findsNothing);

    await tester.fling(find.text('Project 1'), const Offset(0, -420), 1300);
    await tester.pumpAndSettle();
    expect(find.text('Project 18').hitTestable(), findsOneWidget);

    Navigator.of(surface).pop();
    await tester.pumpAndSettle();
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open menu'));
    await tester.settleMenu();
    expect(find.text('Browse folders'), findsOneWidget);
    expect(glass, findsNothing);
    expect(highlight, findsOneWidget);
  });

  testWidgets('Animate stripes starts and stops the preview animation', (
    tester,
  ) async {
    await tester.pumpPhoneApp();
    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Liquid Glass'));
    await tester.pumpAndSettle();

    final stripes = find.descendant(
      of: find.widgetWithText(CupertinoListTile, 'Animate stripes'),
      matching: find.byType(CupertinoSwitch),
    );
    expect(tester.widget<CupertinoSwitch>(stripes).value, isFalse);
    await tester.tap(stripes);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.widget<CupertinoSwitch>(stripes).value, isTrue);
    expect(tester.binding.hasScheduledFrame, isTrue);

    await tester.tap(stripes);
    await tester.pumpAndSettle();
    expect(tester.widget<CupertinoSwitch>(stripes).value, isFalse);
  });

  testWidgets('Standard settings apply to the preview and both menu levels', (
    tester,
  ) async {
    await tester.pumpPhoneApp();
    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Liquid Glass'));
    await tester.pumpAndSettle();

    final toggle = find.descendant(
      of: find.widgetWithText(CupertinoListTile, 'Edge highlight'),
      matching: find.byType(CupertinoSwitch),
    );
    expect(toggle, findsNothing);
    expect(find.text('Glass settings'), findsOneWidget);
    expect(find.text('Standard settings'), findsNothing);
    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();
    expect(find.text('Standard settings'), findsOneWidget);
    expect(find.text('Glass settings'), findsNothing);
    expect(toggle, findsNothing);

    Future<void> openSettings() async {
      await tester.tap(
        find.widgetWithText(CupertinoListTile, 'Standard settings'),
      );
      await tester.pumpAndSettle();
    }

    SmartContextMenuStyle previewStyle() {
      final preview = tester.element(find.text('Open menu'));
      return preview
          .findAncestorWidgetOfExactType<SmartContextMenu>()!
          .config!
          .style;
    }

    final glassDefaults = previewStyle().glassStyle;
    await openSettings();
    expect(find.byType(SurfaceSettingsSheet), findsOneWidget);
    expect(tester.widget<CupertinoSwitch>(toggle).value, isTrue);
    final direction = slider('Light direction');
    expect(tester.widget<CupertinoSlider>(direction).value, -135);
    tester.widget<CupertinoSlider>(direction).onChanged!(90);
    final blur = slider('Local blur');
    expect(tester.widget<CupertinoSlider>(blur).value, 1);
    tester.widget<CupertinoSlider>(blur).onChanged!(8);
    final fill = find.byType(CupertinoTextField);
    await tester.ensureVisible(fill);
    await tester.enterText(fill, '334455');
    final opacity = slider('Fill opacity');
    await tester.ensureVisible(opacity);
    expect(tester.widget<CupertinoSlider>(opacity).value, 0.3);
    tester.widget<CupertinoSlider>(opacity).onChanged!(0.5);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(previewStyle().standardStyle.blur?.sigmaX, 8);
    expect(previewStyle().standardStyle.color.toARGB32() & 0xFFFFFF, 0x334455);
    expect(previewStyle().standardStyle.color.a, 0.5);
    expect(previewStyle().glassStyle, glassDefaults);

    await tester.tap(find.text('Open menu'));
    await tester.settleMenu();
    final painter = tester.element(highlight);
    final edge =
        (painter.widget as CustomPaint).foregroundPainter
            as SmartContextMenuHighlightPainter;
    expect(edge.lightDirection.dx, closeTo(0, 1e-9));
    expect(edge.lightDirection.dy, 1);
    await tester.tap(find.text('Browse folders'));
    await tester.pumpAndSettle();

    expect(tester.element(highlight), same(painter));
    expect(
      find.descendant(of: highlight, matching: find.text('Back').hitTestable()),
      findsOneWidget,
    );

    Navigator.of(painter).pop();
    await tester.pumpAndSettle();
    await openSettings();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(tester.widget<CupertinoSlider>(direction).onChanged, isNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(previewStyle().standardStyle.showEdgeHighlight, isTrue);

    await openSettings();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open menu'));
    await tester.settleMenu();
    expect(find.text('Browse folders'), findsOneWidget);
    expect(highlight, findsNothing);

    Navigator.of(tester.element(find.text('Browse folders'))).pop();
    await tester.pumpAndSettle();
    await openSettings();
    await resetSettings(tester);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    final standard = previewStyle().standardStyle;
    expect(standard.blur?.sigmaX, 1);
    final fillColor = standard.color as CupertinoDynamicColor;
    final defaultFill = SmartContextMenuDefaults.menuColor;
    expect(fillColor.color, defaultFill.color.withValues(alpha: 0.3));
    expect(fillColor.darkColor, defaultFill.darkColor.withValues(alpha: 0.3));
    expect(standard.showEdgeHighlight, isTrue);
    expect(standard.lightDirection, const Offset(-1, -1));
  });

  testWidgets('Glass settings apply to the preview and reset to defaults', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = ui.Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpPhoneApp();
    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Liquid Glass'));
    await tester.pumpAndSettle();

    SmartContextMenuGlassStyle previewStyle() {
      final button = tester.element(find.text('Open menu'));
      return button
          .findAncestorWidgetOfExactType<SmartContextMenu>()!
          .config!
          .style
          .glassStyle;
    }

    final defaults = previewStyle();
    expect(defaults.blur.sigmaX, 1);
    final tintColor = defaults.color as CupertinoDynamicColor;
    expect(tintColor.color.a, 0.3);
    expect(tintColor.darkColor.a, 0.3);
    Future<void> openSettings() async {
      await tester.tap(find.text('Glass settings'));
      await tester.pumpAndSettle();
      final route = ModalRoute.of(tester.element(find.text('Apply')));
      expect(route, isA<CupertinoModalPopupRoute<dynamic>>());
      expect(find.text('Open menu'), findsOneWidget);
      expect(find.text('Open menu').hitTestable(), findsNothing);
    }

    await openSettings();
    final blur = slider('Local blur');
    expect(tester.widget<CupertinoSlider>(blur).value, 1);
    tester.widget<CupertinoSlider>(blur).onChanged!(2.5);
    final refraction = slider('Refraction');
    expect(
      tester.widget<CupertinoSlider>(refraction).value,
      defaults.refraction,
    );
    final size = tester.getSize(refraction);
    await tester.dragFrom(
      tester.getTopLeft(refraction) + Offset(size.width / 3, size.height / 2),
      const Offset(75, 0),
    );
    await tester.pumpAndSettle();
    final editedRefraction = tester.widget<CupertinoSlider>(refraction).value;
    expect(editedRefraction, greaterThan(defaults.refraction));

    final tint = find.byType(CupertinoTextField);
    await tester.ensureVisible(tint);
    int tintRgb() => int.parse(
      tester.widget<CupertinoTextField>(tint).controller!.text,
      radix: 16,
    );
    final defaultTint = SmartContextMenuDefaults.glassTint;
    expect(tintRgb(), defaultTint.color.toARGB32() & 0xFFFFFF);
    tester.platformDispatcher.platformBrightnessTestValue = ui.Brightness.dark;
    await tester.pumpAndSettle();
    expect(tintRgb(), defaultTint.darkColor.toARGB32() & 0xFFFFFF);

    await tester.enterText(tint, '2299CC');
    tester.view.viewInsets = const FakeViewPadding(bottom: 780);
    await tester.pumpAndSettle();
    final apply = find.text('Apply').hitTestable();
    expect(apply, findsOneWidget);
    await tester.tap(apply);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(previewStyle().refraction, editedRefraction);
    expect(previewStyle().blur.sigmaX, 2.5);
    expect(previewStyle().color.toARGB32() & 0xFFFFFF, 0x2299CC);
    expect(
      previewStyle().copyWith(
        blur: defaults.blur,
        color: defaults.color,
        refraction: defaults.refraction,
      ),
      defaults,
    );

    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();
    expect(find.text('Glass settings'), findsNothing);
    await tester.tap(find.text('Glass'));
    await tester.pumpAndSettle();
    expect(previewStyle().refraction, editedRefraction);

    await openSettings();
    await resetSettings(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(previewStyle().refraction, editedRefraction);
    expect(previewStyle().color.toARGB32() & 0xFFFFFF, 0x2299CC);

    await openSettings();
    await resetSettings(tester);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(previewStyle(), defaults);
  });

  testWidgets('a reaction in the Lab shows feedback immediately', (
    tester,
  ) async {
    await tester.pumpPhoneApp();
    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bar'));
    await tester.pumpAndSettle();
    await tester.openMenu(find.text('All submenu types'));

    await tester.tap(find.text('❤️'));
    await tester.pump();

    expect(
      find.text('Reaction ❤️ on All submenu types (demo only)'),
      findsOneWidget,
    );
    await tester.settleMenu();
    expect(find.byType(ReactionsBar), findsNothing);
  });

  testWidgets('the striped tall header can use the active menu surface', (
    tester,
  ) async {
    await tester.pumpPhoneApp();
    tester.view.physicalSize = const Size(1170, 2070);
    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();

    Finder optionSwitch(String label) => find.descendant(
      of: find.widgetWithText(CupertinoListTile, label),
      matching: find.byType(CupertinoSwitch),
    );

    final surfaceSwitch = optionSwitch('Use menu surface');
    expect(surfaceSwitch, findsNothing);
    await tester.tap(find.text('Tall'));
    await tester.pumpAndSettle();
    expect(tester.widget<CupertinoSwitch>(surfaceSwitch).value, isFalse);
    await tester.tap(surfaceSwitch);
    await tester.tap(optionSwitch('Pinned header'));
    await tester.pumpAndSettle();

    final preview = find.text('Tall widget');
    await tester.scrollUntilVisible(preview, 240);
    await tester.pumpAndSettle();
    await tester.openMenu(preview);
    await tester.pumpAndSettle();

    final header = find.text('Tall header');
    final panel = find.ancestor(
      of: header,
      matching: find.byType(SmartContextMenuPanel),
    );
    expect(panel, findsOneWidget);
    // The panel inherits the surface resolved for the menu opening.
    expect(tester.widget<SmartContextMenuPanel>(panel).style, isNull);
    final stripes = find.descendant(
      of: panel,
      matching: find.byType(ColoredBox),
    );
    expect(stripes, findsNWidgets(5));

    final reactions = find.descendant(
      of: find.byType(PinnedHeaderSliver),
      matching: find.byType(ReactionsBar),
    );
    expect(reactions, findsOneWidget);
    final reactionsRect = tester.getRect(reactions);
    final stripeRects = List.generate(
      stripes.evaluate().length,
      (index) => tester.getRect(stripes.at(index)),
    );
    expect(
      stripeRects.any(reactionsRect.overlaps),
      isTrue,
      reason: 'Expected one of $stripeRects to overlap $reactionsRect.',
    );
  });

  testWidgets('a long press on the photo opens only its menu', (tester) async {
    await tester.pumpPhoneApp();
    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    final card = find.text('Menu inside a menu');
    await tester.scrollUntilVisible(card, 200);
    await tester.pumpAndSettle();

    await tester.openMenu(
      find.descendant(
        of: find.ancestor(of: card, matching: find.byType(Row)),
        matching: find.byType(Image),
      ),
    );

    expect(find.text('Save photo'), findsOneWidget);
    expect(find.text('Pin'), findsNothing);
  });
}
