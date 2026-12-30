// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/view/smart_context_menu_overlay.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_glass_surface.dart';

import '../../../helpers/menu_tester.dart';

void main() {
  const themeColor = Color(0xFFFF0000);
  const menuColor = Color(0xFF0000FF);
  const themeStyleDefault = SmartContextMenuStyle(
    titleStyle: TextStyle(color: themeColor),
  );
  const themeLabels = SmartContextMenuLabels(
    back: 'Return',
    empty: 'Nothing here',
  );
  const manualConfig = SmartContextMenuConfig(
    activationMode: SmartContextMenuActivationMode.manual,
  );

  Widget buildMenu({
    SmartContextMenuConfig? config,
    SmartContextMenuStyle? style,
    SmartContextMenuLabels? labels,
    SmartContextMenuController? controller,
  }) {
    return Center(
      child: SmartContextMenu(
        config: config,
        style: style,
        labels: labels,
        controller: controller,
        items: [
          SmartContextMenuItem.simple(title: 'Copy'),
          SmartContextMenuItem.submenu(
            title: 'More',
            children: [SmartContextMenuItem.empty()],
          ),
        ],
        child: const Text(menuTargetText),
      ),
    );
  }

  Widget buildApp({
    SmartContextMenuConfig? themeConfig,
    SmartContextMenuStyle themeStyle = themeStyleDefault,
    SmartContextMenuConfig? config,
    SmartContextMenuStyle? style,
    SmartContextMenuLabels? labels,
    SmartContextMenuController? controller,
  }) {
    return CupertinoApp(
      home: SmartContextMenuTheme(
        config: themeConfig,
        style: themeStyle,
        labels: themeLabels,
        child: buildMenu(
          config: config,
          style: style,
          labels: labels,
          controller: controller,
        ),
      ),
    );
  }

  Color? titleColor(WidgetTester tester) =>
      tester.widget<Text>(find.text('Copy')).style?.color;

  SmartContextMenuThemeData activeTheme(WidgetTester tester) => tester
      .widget<SmartContextMenuOverlay>(find.byType(SmartContextMenuOverlay))
      .theme;

  testWidgets('a menu config keeps the local theme style and labels', (
    tester,
  ) async {
    const config = SmartContextMenuConfig(menuWidth: 280);
    await tester.pumpWidget(
      buildApp(themeConfig: manualConfig, config: config),
    );
    await tester.openMenu();

    expect(activeTheme(tester).config, same(config));
    expect(titleColor(tester), isSameColorAs(themeColor));
    await tester.tap(find.text('More'));
    await tester.settleMenu();
    expect(find.text('Return'), findsWidgets);
    expect(find.text('Nothing here'), findsOneWidget);
    expect(find.text(const SmartContextMenuLabels().back), findsNothing);
  });

  testWidgets('uses the style of a theme in the app builder', (tester) async {
    await tester.pumpWidget(
      CupertinoApp(
        builder: (context, child) =>
            SmartContextMenuTheme(style: themeStyleDefault, child: child!),
        home: buildMenu(),
      ),
    );
    await tester.openMenu();

    expect(titleColor(tester), isSameColorAs(themeColor));
  });

  testWidgets('a menu style keeps the inherited config and labels', (
    tester,
  ) async {
    const config = SmartContextMenuConfig(menuWidth: 280);
    await tester.pumpWidget(
      buildApp(
        themeConfig: config,
        style: const SmartContextMenuStyle(
          titleStyle: TextStyle(color: menuColor),
        ),
      ),
    );
    await tester.openMenu();

    expect(titleColor(tester), isSameColorAs(menuColor));
    expect(activeTheme(tester).config, same(config));
    expect(activeTheme(tester).labels, same(themeLabels));
  });

  testWidgets('menu labels replace the whole group and keep config and style', (
    tester,
  ) async {
    const config = SmartContextMenuConfig(menuWidth: 280);
    await tester.pumpWidget(
      buildApp(
        themeConfig: config,
        labels: const SmartContextMenuLabels(back: 'Go back'),
      ),
    );
    await tester.openMenu();
    expect(activeTheme(tester).config, same(config));
    expect(titleColor(tester), isSameColorAs(themeColor));
    await tester.tap(find.text('More'));
    await tester.settleMenu();
    expect(find.text('Go back'), findsWidgets);
    expect(find.text(const SmartContextMenuLabels().empty), findsOneWidget);
    expect(find.text('Nothing here'), findsNothing);
  });

  testWidgets('inherits Standard and lets a menu explicitly select Glass', (
    tester,
  ) async {
    const standard = SmartContextMenuStyle(
      surface: SmartContextMenuSurface.standard,
    );
    const glass = SmartContextMenuStyle(
      surface: SmartContextMenuSurface.glass,
      glassStyle: SmartContextMenuGlassStyle(refraction: 2),
    );
    await tester.pumpWidget(buildApp(themeStyle: standard));
    await tester.openMenu();
    expect(activeTheme(tester).style, same(standard));

    Navigator.of(tester.element(find.byType(SmartContextMenuOverlay))).pop();
    await tester.settleMenu();
    await tester.pumpWidget(buildApp(themeStyle: standard, style: glass));
    await tester.openMenu();
    expect(activeTheme(tester).style, same(glass));
  });

  testWidgets('keeps the surface selected before capturing the preview', (
    tester,
  ) async {
    const standardDecoration = BoxDecoration(color: menuColor);
    const style = SmartContextMenuStyle(
      glassStyle: SmartContextMenuGlassStyle(refraction: 2),
      standardStyle: SmartContextMenuStandardStyle(
        decoration: standardDecoration,
      ),
    );
    final controller = SmartContextMenuController();
    addTearDown(controller.dispose);

    Widget app({SmartContextMenuStyle? menuStyle}) => CupertinoApp(
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(highContrast: true),
          child: SmartContextMenuTheme(
            style: style,
            child: buildMenu(style: menuStyle, controller: controller),
          ),
        ),
      ),
    );

    await tester.pumpWidget(app());
    final firstOpening = controller.open();
    await tester.pumpWidget(
      app(menuStyle: style.copyWith(surface: SmartContextMenuSurface.standard)),
    );
    await tester.settleMenu();
    expect(activeTheme(tester).style.surface, SmartContextMenuSurface.glass);
    expect(find.byType(SmartContextMenuGlassSurface), findsNothing);
    final customPanel = find.byWidgetPredicate(
      (widget) =>
          widget is Container && widget.decoration == standardDecoration,
    );
    expect(customPanel, findsOneWidget);

    final closing = controller.close();
    await tester.settleMenu();
    await closing;
    await firstOpening;
    await tester.openMenu();
    expect(activeTheme(tester).style.surface, SmartContextMenuSurface.standard);
    expect(find.byType(SmartContextMenuGlassSurface), findsNothing);
    expect(customPanel, findsOneWidget);
  });

  testWidgets('manual activation of the theme turns off the long press', (
    tester,
  ) async {
    final controller = SmartContextMenuController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      buildApp(themeConfig: manualConfig, controller: controller),
    );

    await tester.longPress(find.text(menuTargetText));
    await tester.settleMenu();
    expect(find.text('Copy'), findsNothing);

    controller.open();
    await tester.settleMenu();
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('a new theme switches the activation', (tester) async {
    final controller = SmartContextMenuController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      buildApp(themeConfig: manualConfig, controller: controller),
    );
    await tester.pumpWidget(
      buildApp(
        themeConfig: const SmartContextMenuConfig(),
        controller: controller,
      ),
    );

    await tester.openMenu();

    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('a menu style preserves manual activation without a controller', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(themeConfig: manualConfig, style: const SmartContextMenuStyle()),
    );

    await tester.openMenu();

    expect(find.text('Copy'), findsNothing);
  });

  group('with a CupertinoTheme', () {
    const darkTheme = CupertinoThemeData(brightness: Brightness.dark);
    final darkTitle = SmartContextMenuDefaults.foregroundColor.darkColor;
    final lightTitle = SmartContextMenuDefaults.foregroundColor.color;

    testWidgets('the app can pass its forced brightness above the navigator', (
      tester,
    ) async {
      await tester.pumpWidget(
        CupertinoApp(
          theme: darkTheme,
          builder: (context, child) => SmartContextMenuTheme(
            brightness: CupertinoTheme.brightnessOf(context),
            child: child!,
          ),
          home: buildMenu(),
        ),
      );
      await tester.openMenu();

      expect(titleColor(tester), isSameColorAs(darkTitle));
    });

    testWidgets('without an explicit brightness the menu follows the system', (
      tester,
    ) async {
      await tester.pumpWidget(
        CupertinoApp(
          home: CupertinoTheme(data: darkTheme, child: buildMenu()),
        ),
      );
      await tester.openMenu();

      expect(
        CupertinoTheme.brightnessOf(tester.element(find.text('Copy'))),
        Brightness.dark,
      );
      expect(titleColor(tester), isSameColorAs(lightTitle));
    });
  });
}
