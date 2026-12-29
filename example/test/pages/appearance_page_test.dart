import 'dart:ui' show PointerDeviceKind;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
// ignore: implementation_imports
import 'package:smart_context_menu/src/ui/view/smart_context_menu_overlay.dart';
// ignore: implementation_imports
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_divider.dart';
import 'package:smart_context_menu_example/core/data/demo_loader.dart';
import 'package:smart_context_menu_example/pages/appearance/ui/appearance_styles.dart';
import 'package:smart_context_menu_example/pages/appearance/ui/theme_styles.dart';
import 'package:smart_context_menu_example/resources/app_theme/gradient_surface.dart';

import '../helpers/menu_tester.dart';

void main() {
  Future<void> openAppearance(WidgetTester tester) async {
    await tester.pumpPhoneApp();
    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
  }

  Future<void> selectSurface(WidgetTester tester, String label) async {
    await tester.tap(find.byIcon(CupertinoIcons.gear));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
  }

  /// Scrolls the card of [preset] to the middle of the screen, clear of
  /// the tab bar, and opens its menu.
  Future<void> openPreset(WidgetTester tester, String preset) async {
    await tester.scrollUntilVisible(find.text(preset), 200);
    await Scrollable.ensureVisible(
      tester.element(find.text(preset)),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.openMenu(find.text(preset));
  }

  for (final (preset, item) in [
    ('Default', find.text('Copy')),
    ('Compact', find.text('Duplicate')),
    ('Colorful', find.text('Favorite')),
    ('Brand', find.text('Copy')),
    ('Terminal', find.text('rm -rf')),
    ('Glow', find.text('Duplicate')),
    ('Quick actions', find.text('Copy')),
    ('Only rows', find.text('Cut')),
    // Small cells show only their icons.
    ('Wide row', find.byIcon(CupertinoIcons.lasso)),
    ('Editing rows', find.text('Cut')),
    ('Drawing toolbar', find.byIcon(CupertinoIcons.lasso)),
    ('Custom content', find.text('Organize')),
    ('Styled rows', find.text('Inbox')),
    ('Paper', find.text('Rename')),
    ('Localized', find.text('Копировать')),
    ('Status items', find.text('Syncing')),
  ]) {
    testWidgets('$preset opens its menu', (tester) async {
      await openAppearance(tester);

      await openPreset(tester, preset);

      expect(item, findsOneWidget);
      // Lets the items that load finish.
      await tester.pump(demoLoadDelay);
      await tester.settleMenu();
    });
  }

  testWidgets('Dividers & separators shows inset lines and group separators', (
    tester,
  ) async {
    await openAppearance(tester);
    await openPreset(tester, 'Dividers & separators');

    expect(find.text('Danger zone'), findsOneWidget);
    final dividers = find.byType(SmartContextMenuDivider);
    expect(dividers, findsNWidgets(2));
    for (final divider in tester.widgetList<SmartContextMenuDivider>(
      dividers,
    )) {
      expect(divider.style.dividerIndent, 16);
      expect(divider.style.dividerEndIndent, 16);
    }
  });

  for (final (name, style) in [
    ('Colorful', colorfulStyle),
    ('Brand', brandStyle),
    ('Terminal', terminalStyle),
    ('Glow', glowStyle),
    ('Editing rows', editingRowsStyle),
    ('Drawing toolbar', drawingToolbarStyle),
  ]) {
    testWidgets('$name switches surfaces and keeps its preset styles', (
      tester,
    ) async {
      await openAppearance(tester);
      final overlay = find.byType(SmartContextMenuOverlay);

      for (final (surface, label) in [
        (SmartContextMenuSurface.standard, 'Standard'),
        (gradientSurface, 'Custom'),
        (SmartContextMenuSurface.glass, 'Glass'),
      ]) {
        await selectSurface(tester, label);
        await openPreset(tester, name);
        final menuStyle = tester
            .widget<SmartContextMenuOverlay>(overlay)
            .config
            .style;
        expect(menuStyle.surface, surface);
        expect(menuStyle.glassStyle, same(style.glassStyle));
        expect(menuStyle.standardStyle, same(style.standardStyle));
        Navigator.of(tester.element(overlay)).pop();
        await tester.pumpAndSettle();
      }
    });
  }

  for (final surface in ['Glass', 'Custom']) {
    testWidgets('Paper uses Standard when the app requests $surface', (
      tester,
    ) async {
      await openAppearance(tester);
      await selectSurface(tester, surface);
      await openPreset(tester, 'Paper');

      final overlay = tester.widget<SmartContextMenuOverlay>(
        find.byType(SmartContextMenuOverlay),
      );
      expect(overlay.config.style.surface, SmartContextMenuSurface.standard);
      expect(
        overlay.config.style.standardStyle,
        same(paperStyle.standardStyle),
      );
    });
  }

  testWidgets('Background blur applies to Glass and Standard presets', (
    tester,
  ) async {
    await openAppearance(tester);
    await tester.tap(find.byIcon(CupertinoIcons.gear));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(CupertinoListTile, 'Background blur'),
        matching: find.byType(CupertinoSwitch),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final overlay = find.byType(SmartContextMenuOverlay);
    for (final (name, style) in [
      ('Brand', brandStyle),
      ('Paper', paperStyle),
    ]) {
      await openPreset(tester, name);
      final menuStyle = tester
          .widget<SmartContextMenuOverlay>(overlay)
          .config
          .style;
      expect(menuStyle.backgroundBlur, SmartContextMenuBlur.medium);
      expect(menuStyle.backgroundColor, style.backgroundColor);
      expect(menuStyle.surface, style.surface);
      Navigator.of(tester.element(overlay)).pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Localized shows the strings of the menu in Russian', (
    tester,
  ) async {
    await openAppearance(tester);
    await openPreset(tester, 'Localized');
    expect(find.text('Загрузка…'), findsOneWidget);

    // The first load fails.
    await tester.pump(demoLoadDelay);
    await tester.settleMenu();
    expect(find.text('Повторить'), findsOneWidget);

    await tester.tap(find.text('Архив'));
    await tester.pump(demoLoadDelay);
    await tester.settleMenu();
    expect(find.text('Назад'), findsWidgets);
    expect(find.text('Пусто'), findsOneWidget);
  });

  testWidgets('a color in Custom content is picked without closing the menu', (
    tester,
  ) async {
    await openAppearance(tester);
    await openPreset(tester, 'Custom content');

    await tester.tap(find.byKey(const ValueKey(CupertinoColors.systemRed)));
    await tester.pump();

    expect(find.text('Version history'), findsOneWidget);
    final red = tester.widget<Container>(
      find.byKey(const ValueKey(CupertinoColors.systemRed)),
    );
    expect((red.decoration! as BoxDecoration).border, isNotNull);
  });

  testWidgets('a color in Styled rows is picked without closing the menu', (
    tester,
  ) async {
    await openAppearance(tester);
    await openPreset(tester, 'Styled rows');
    final colors = find.byWidgetPredicate(
      (widget) =>
          widget is Icon &&
          (widget.icon == CupertinoIcons.circle_fill ||
              widget.icon == CupertinoIcons.checkmark_circle_fill),
    );
    IconData? iconAt(int index) => tester.widget<Icon>(colors.at(index)).icon;
    // Blue, the fourth color, is picked at the start.
    expect(iconAt(3), CupertinoIcons.checkmark_circle_fill);

    await tester.tap(colors.first);
    await tester.pump();

    expect(find.text('Inbox'), findsOneWidget);
    expect(iconAt(0), CupertinoIcons.checkmark_circle_fill);
    expect(iconAt(3), CupertinoIcons.circle_fill);
  });

  testWidgets('Vertical toolbar stacks icon-only actions', (tester) async {
    await openAppearance(tester);
    await openPreset(tester, 'Vertical toolbar');

    final bold = tester.getCenter(find.byIcon(CupertinoIcons.bold));
    final italic = tester.getCenter(find.byIcon(CupertinoIcons.italic));
    final copy = find.byIcon(CupertinoIcons.doc_on_doc);
    expect(find.text('Bold'), findsNothing);
    expect(find.text('Copy'), findsNothing);
    expect(italic.dx, bold.dx);
    expect(italic.dy - bold.dy, greaterThanOrEqualTo(44));
    expect(tester.getCenter(copy).dx, bold.dx);
    expect(tester.getCenter(copy).dy, greaterThan(italic.dy));

    await tester.tap(copy);
    await tester.settleMenu();
    expect(find.text('Copy (demo only)'), findsOneWidget);
  });

  testWidgets('Wide row keeps its cells wider than 44 on a narrow phone', (
    tester,
  ) async {
    await tester.pumpPhoneApp();
    tester.view.physicalSize = const Size(1080, 2340);
    await tester.pump();
    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    await openPreset(tester, 'Wide row');

    final scribble = tester.getCenter(find.byIcon(CupertinoIcons.scribble));
    final lasso = tester.getCenter(find.byIcon(CupertinoIcons.lasso));
    expect(lasso.dx - scribble.dx, greaterThanOrEqualTo(44));
  });

  testWidgets('Shapes in Wide row opens colored medium cells', (tester) async {
    await openAppearance(tester);
    await openPreset(tester, 'Wide row');

    await tester.tap(find.byIcon(CupertinoIcons.square_on_circle));
    await tester.settleMenu();

    expect(find.text('Back'), findsWidgets);
    expect(find.text('Hexagon'), findsOneWidget);
    final menu = find.byType(SmartContextMenuOverlay);
    final colors = {
      for (final icon in [
        CupertinoIcons.square,
        CupertinoIcons.circle,
        CupertinoIcons.triangle,
        CupertinoIcons.hexagon,
        CupertinoIcons.star,
      ])
        tester
            .widget<Icon>(
              find.descendant(of: menu, matching: find.byIcon(icon)),
            )
            .color,
    };
    expect(colors, hasLength(5));
    expect(colors, isNot(contains(null)));
  });

  testWidgets('editing rows keep independent formatting selections', (
    tester,
  ) async {
    await openAppearance(tester);
    await openPreset(tester, 'Editing rows');

    final bold = find.text('B');
    final italic = find.text('I');
    final accent = editingRowsAccent.resolveFrom(tester.element(bold));
    Color? colorOf(Finder label) => tester.widget<Text>(label).style?.color;
    expect(colorOf(bold), accent);
    expect(colorOf(italic), isNot(accent));

    await tester.tap(italic);
    await tester.pumpAndSettle();

    expect(colorOf(bold), accent);
    expect(colorOf(italic), accent);
  });

  testWidgets('Drawing toolbar highlights the capsule and Back separately', (
    tester,
  ) async {
    await openAppearance(tester);
    await openPreset(tester, 'Drawing toolbar');
    final pen = find.byIcon(CupertinoIcons.pencil);
    final capsule = find.ancestor(
      of: pen,
      matching: find.byWidgetPredicate(
        (widget) => switch (widget) {
          Container(decoration: BoxDecoration(shape: BoxShape.circle)) => true,
          _ => false,
        },
      ),
    );
    BoxDecoration capsuleDecoration() =>
        tester.widget<Container>(capsule).decoration! as BoxDecoration;
    final resting = capsuleDecoration().color;

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(pen));
    addTearDown(mouse.removePointer);
    await tester.pump();

    expect(capsuleDecoration().color, isNot(resting));
    final cell = tester.widget<AnimatedContainer>(
      find.ancestor(of: pen, matching: find.byType(AnimatedContainer)).first,
    );
    expect((cell.decoration as BoxDecoration).color, const Color(0x00000000));

    await tester.tap(find.byIcon(CupertinoIcons.square_on_circle));
    await tester.settleMenu();
    final back = find.text('Back').last;
    await mouse.moveTo(tester.getCenter(back));
    await tester.pump();

    final backRow = tester.widget<AnimatedContainer>(
      find.ancestor(of: back, matching: find.byType(AnimatedContainer)).first,
    );
    expect(
      (backRow.decoration as BoxDecoration).color,
      CupertinoDynamicColor.resolve(
        drawingToolbarStyle.backButtonStyle.highlightColor!,
        tester.element(back),
      ),
    );
  });

  for (final (preset, icon, light, dark) in [
    (
      'Editing rows',
      CupertinoIcons.scissors,
      const Color(0xFFDC2858),
      const Color(0xFFFF718F),
    ),
    (
      'Drawing toolbar',
      CupertinoIcons.pencil,
      drawingToolbarAccent.color,
      drawingToolbarAccent.darkColor,
    ),
    (
      'Wide row',
      CupertinoIcons.paintbrush,
      const Color(0xFF225BA9),
      const Color(0xFF8ABEFF),
    ),
  ]) {
    testWidgets('$preset follows brightness changes while open', (
      tester,
    ) async {
      final dispatcher = tester.binding.platformDispatcher;
      dispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(dispatcher.clearPlatformBrightnessTestValue);
      await openAppearance(tester);
      await openPreset(tester, preset);

      final menuIcon = find.descendant(
        of: find.byType(SmartContextMenuOverlay),
        matching: find.byIcon(icon),
      );
      int iconColor() => tester.widget<Icon>(menuIcon).color!.toARGB32();
      expect(iconColor(), light.toARGB32());

      dispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(iconColor(), dark.toARGB32());

      dispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(iconColor(), light.toARGB32());
    });
  }

  for (final (preset, label, accent, openShapes) in [
    ('Editing rows', 'Cut', editingRowsAccent, false),
    ('Drawing toolbar', 'Hexagon', drawingToolbarAccent, true),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '$preset changes the color of $label on hover in ${brightness.name}',
        (tester) async {
          final dispatcher = tester.binding.platformDispatcher;
          dispatcher.platformBrightnessTestValue = brightness;
          addTearDown(dispatcher.clearPlatformBrightnessTestValue);
          await openAppearance(tester);
          await openPreset(tester, preset);
          if (openShapes) {
            await tester.tap(find.byIcon(CupertinoIcons.square_on_circle));
            await tester.settleMenu();
          }

          final text = find.text(label);
          final hoverColor = accent.resolveFrom(tester.element(text));
          Color? colorOfLabel() => tester.widget<Text>(text).style?.color;
          final resting = colorOfLabel();
          expect(resting, isNot(hoverColor));

          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: tester.getCenter(text));
          addTearDown(mouse.removePointer);
          await tester.pump();
          expect(colorOfLabel(), hoverColor);

          await mouse.moveTo(Offset.zero);
          await tester.pump();
          expect(colorOfLabel(), resting);
        },
      );
    }
  }
}
