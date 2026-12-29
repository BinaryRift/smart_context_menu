// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/routes/smart_context_menu_route.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_level_switcher.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_standard_surface.dart';

import '../../helpers/appearance_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  const headerRadius = BorderRadius.all(Radius.circular(28));
  const surfaceKey = ValueKey('custom surface');
  final surface = find.byKey(surfaceKey);
  final levels = find.byType(SmartContextMenuLevelSwitcher);
  final header = find.text('Header');

  Widget withHeader(
    SmartContextMenuStyle style, {
    SmartContextMenuStyle? headerStyle,
    bool highContrast = false,
  }) => CupertinoApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(highContrast: highContrast),
      child: child!,
    ),
    home: Center(
      child: SmartContextMenu(
        config: SmartContextMenuConfig(style: style),
        items: [SmartContextMenuItem.simple(title: 'Copy')],
        fadeHeaderSlivers: false,
        headerSliversBuilder: (context, header) => [
          SliverToBoxAdapter(
            child: Center(
              child: SmartContextMenuPanel(
                style: headerStyle,
                borderRadius: headerRadius,
                animation: header.animation,
                child: const Text('Header'),
              ),
            ),
          ),
        ],
        child: const Text(menuTargetText),
      ),
    ),
  );

  testWidgets('menu and header share the builder but animate independently', (
    tester,
  ) async {
    final settings = <BorderRadiusGeometry, SmartContextMenuSurfaceDetails>{};
    final style = SmartContextMenuStyle(
      surface: SmartContextMenuSurface.custom(
        builder: (context, details, child) {
          settings[details.borderRadius] = details;
          return FadeTransition(opacity: details.animation, child: child);
        },
      ),
    );
    await tester.pumpWidget(withHeader(style));
    await tester.openMenu();

    final route =
        ModalRoute.of(tester.element(levels))! as SmartContextMenuRoute;
    expect(route.glass, isNull);
    expect(route.webPage, isNull);
    final headerPanel = find.ancestor(
      of: header,
      matching: find.byType(SmartContextMenuPanel),
    );
    final headerAnimation = tester
        .widget<SmartContextMenuPanel>(headerPanel)
        .animation;
    expect(headerAnimation, isNot(same(route.animation)));
    expect(settings[style.borderRadius]!.style, same(style));
    expect(settings[headerRadius]!.style, same(style));
    expect(settings[style.borderRadius]!.animation, same(route.animation));
    expect(settings[headerRadius]!.animation, same(headerAnimation));

    // Level transitions have their own fades inside the switcher.
    for (final content in [levels, header]) {
      expect(
        find.ancestor(of: content, matching: find.byType(FadeTransition)),
        findsOneWidget,
      );
    }
    expect(find.byType(SliverFadeTransition), findsNothing);
    Navigator.of(tester.element(levels)).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      settings[style.borderRadius]!.animation.value,
      inExclusiveRange(0, 1),
    );
    expect(settings[headerRadius]!.animation.value, lessThan(1));
    await tester.pumpAndSettle();
  });

  Widget wrapSurface(
    BuildContext context,
    SmartContextMenuSurfaceDetails details,
    Widget child,
  ) => ClipRRect(
    key: surfaceKey,
    borderRadius: details.borderRadius,
    child: child,
  );

  final wrappedStyle = SmartContextMenuStyle(
    surface: SmartContextMenuSurface.custom(builder: wrapSurface),
  );

  for (final fallbackInHeader in [true, false]) {
    final location = fallbackInHeader ? 'header' : 'menu';
    testWidgets('high contrast falls back only in the $location by request', (
      tester,
    ) async {
      const decoration = BoxDecoration(color: Color(0xFF123456));
      final fallbackRadius = fallbackInHeader
          ? headerRadius
          : wrappedStyle.borderRadius;
      final fallbackStyle = SmartContextMenuStyle(
        standardStyle: const SmartContextMenuStandardStyle(
          decoration: decoration,
        ),
        surface: SmartContextMenuSurface.custom(
          builder: (context, details, child) {
            if (MediaQuery.highContrastOf(context) &&
                details.borderRadius == fallbackRadius) {
              return null;
            }
            return wrapSurface(context, details, child);
          },
        ),
      );
      // An explicit header style replaces the menu's builder. An inherited
      // builder can still wrap the header after returning null for the menu.
      await tester.pumpWidget(
        withHeader(
          fallbackInHeader ? wrappedStyle : fallbackStyle,
          headerStyle: fallbackInHeader ? fallbackStyle : null,
          highContrast: true,
        ),
      );
      await tester.openMenu();

      final standard = find.byType(SmartContextMenuStandardSurface);
      final fallback = tester.widget<SmartContextMenuStandardSurface>(standard);
      expect(fallback.style.decoration, decoration);
      expect(
        find.ancestor(
          of: fallbackInHeader ? header : levels,
          matching: standard,
        ),
        findsOneWidget,
      );
      final customContent = fallbackInHeader ? levels : header;
      expect(
        find.ancestor(of: customContent, matching: surface),
        findsOneWidget,
      );
      expect(
        find.ancestor(of: customContent, matching: find.byType(FadeTransition)),
        findsNothing,
      );
      expect(header.hitTestable(), findsOneWidget);
      expect(find.text('Copy').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('one custom surface resizes through a submenu and Back', (
    tester,
  ) async {
    final config = SmartContextMenuConfig(style: wrappedStyle, menuWidth: 220);
    await tester.pumpMenu(config: config, items: submenuItems());
    await tester.openMenu();
    final wrapper = tester.element(surface);
    final rootSize = tester.getSize(surface);
    expect(rootSize.width, config.menuWidth);

    await tester.tap(find.text('More'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    for (final title in ['More', 'Child']) {
      expect(
        find.descendant(of: surface, matching: find.text(title)),
        findsOneWidget,
      );
    }
    expect(tester.element(surface), same(wrapper));
    final transitionHeight = tester.getSize(surface).height;
    await tester.pumpAndSettle();
    final submenuSize = tester.getSize(surface);
    expect(submenuSize.width, rootSize.width);
    expect(
      transitionHeight,
      inExclusiveRange(rootSize.height, submenuSize.height),
    );

    await tester.tap(find.text(config.labels.back).hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('More').hitTestable(), findsOneWidget);
    expect(find.text('Child'), findsNothing);
    expect(tester.element(surface), same(wrapper));
    expect(tester.getSize(surface), rootSize);
  });

  testWidgets('the custom wrapper stretches and resets during drag-to-select', (
    tester,
  ) async {
    final taps = <String>[];
    await tester.pumpMenu(
      config: SmartContextMenuConfig(style: wrappedStyle),
      items: [
        for (final title in ['First', 'Second'])
          SmartContextMenuItem.simple(
            title: title,
            closeOnTap: false,
            onTap: () => taps.add(title),
          ),
      ],
    );
    await tester.openMenu();
    final original = tester.getRect(surface);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('First')),
    );
    await tester.pumpAndSettle();
    final pressed = tester.getRect(surface);
    expect(pressed.width, greaterThan(original.width));

    await gesture.moveTo(tester.getCenter(find.text('Second')));
    await tester.pumpAndSettle();
    final dragged = tester.getRect(surface);
    expect(dragged.height, greaterThan(pressed.height));
    expect(dragged.width, lessThan(pressed.width));
    expect(taps, isEmpty);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(taps, ['Second']);
    expect(tester.getRect(surface), original);
  });
}
