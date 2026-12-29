// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_highlight.dart';

import '../../../helpers/menu_tester.dart';

void main() {
  const left = Offset(-1, 0);
  const right = Offset(1, 0);
  const themeStyle = SmartContextMenuStyle(
    surface: SmartContextMenuSurface.standard,
    standardStyle: SmartContextMenuStandardStyle(lightDirection: left),
  );

  Finder highlightWithin(Finder panel) => find.descendant(
    of: panel,
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is CustomPaint &&
          widget.foregroundPainter is SmartContextMenuHighlightPainter,
    ),
  );

  SmartContextMenuHighlightPainter painter(WidgetTester tester, Finder panel) =>
      tester.widget<CustomPaint>(highlightWithin(panel)).foregroundPainter!
          as SmartContextMenuHighlightPainter;

  testWidgets('uses the theme or an explicit style and keeps the child state', (
    tester,
  ) async {
    Widget app({SmartContextMenuStyle? style}) => CupertinoApp(
      home: SmartContextMenuTheme(
        config: const SmartContextMenuConfig(style: themeStyle),
        child: Center(
          child: SmartContextMenuPanel(
            style: style,
            width: 180,
            borderRadius: const BorderRadius.all(Radius.circular(24)),
            child: const CupertinoTextField(),
          ),
        ),
      ),
    );

    final editor = find.byType(EditableText);
    final panel = find.byType(SmartContextMenuPanel);
    await tester.pumpWidget(app());
    await tester.enterText(editor, 'Draft');
    final editorState = tester.state(editor);
    final previousPainter = painter(tester, panel);
    expect(previousPainter.lightDirection, left);
    expect(tester.getSize(panel).width, 180);
    expect(tester.widget<SmartContextMenuPanel>(panel).animation.value, 1);

    // Request Glass so the standalone loader and fallback path are exercised.
    await tester.pumpWidget(
      app(
        style: const SmartContextMenuStyle(
          standardStyle: SmartContextMenuStandardStyle(lightDirection: right),
        ),
      ),
    );

    final nextPainter = painter(tester, panel);
    expect(nextPainter.lightDirection, right);
    expect(nextPainter.borderRadius, BorderRadius.circular(24));
    expect(nextPainter.shouldRepaint(previousPainter), isTrue);
    expect(tester.state(editor), same(editorState));
    expect(tester.widget<EditableText>(editor).controller.text, 'Draft');
  });

  testWidgets('a themed custom panel keeps its draft across fallback', (
    tester,
  ) async {
    const surfaceKey = ValueKey('custom surface');
    final style = SmartContextMenuStyle(
      surface: SmartContextMenuSurface.custom(
        builder: (context, details, child) {
          expect(details.animation.value, 1);
          if (MediaQuery.highContrastOf(context)) return null;
          return ClipRRect(
            key: surfaceKey,
            borderRadius: details.borderRadius,
            child: child,
          );
        },
      ),
    );
    Widget app({required bool highContrast}) => CupertinoApp(
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(highContrast: highContrast),
          child: SmartContextMenuTheme(
            config: SmartContextMenuConfig(style: style),
            child: const Center(
              child: SmartContextMenuPanel(child: CupertinoTextField()),
            ),
          ),
        ),
      ),
    );

    final editor = find.byType(EditableText);
    final panel = find.byType(SmartContextMenuPanel);
    await tester.pumpWidget(app(highContrast: false));
    expect(find.byKey(surfaceKey), findsOneWidget);
    await tester.enterText(editor, 'Draft');
    final state = tester.state(editor);

    for (final highContrast in [true, false]) {
      await tester.pumpWidget(app(highContrast: highContrast));
      expect(
        find.byKey(surfaceKey),
        highContrast ? findsNothing : findsOneWidget,
      );
      expect(
        highlightWithin(panel),
        highContrast ? findsOneWidget : findsNothing,
      );
      expect(tester.state(editor), same(state));
      expect(tester.widget<EditableText>(editor).controller.text, 'Draft');
    }
  });

  testWidgets('Standard clips the child to the custom decoration', (
    tester,
  ) async {
    const content = ColoredBox(
      color: CupertinoColors.black,
      child: SizedBox(height: 80),
    );
    await tester.pumpWidget(
      const CupertinoApp(
        home: Center(
          child: SmartContextMenuPanel(
            style: SmartContextMenuStyle(
              surface: SmartContextMenuSurface.standard,
              standardStyle: SmartContextMenuStandardStyle(
                decoration: BoxDecoration(shape: BoxShape.circle),
              ),
            ),
            width: 80,
            borderRadius: BorderRadius.zero,
            child: content,
          ),
        ),
      ),
    );

    final child = find.byWidget(content);
    expect(tester.getSize(child), const Size.square(80));
    expect(child.hitTestable(), findsOneWidget);
    expect(child.hitTestable(at: const Alignment(0.9, 0.9)), findsNothing);
  });

  testWidgets('header and menu panels share a style but animate separately', (
    tester,
  ) async {
    const headerKey = ValueKey('header panel');
    await tester.pumpWidget(
      CupertinoApp(
        home: Center(
          child: SmartContextMenu(
            config: const SmartContextMenuConfig(style: themeStyle),
            items: [SmartContextMenuItem.simple(title: 'Copy')],
            fadeHeaderSlivers: false,
            headerSliversBuilder: (context, header) => [
              SliverToBoxAdapter(
                child: Center(
                  child: SmartContextMenuPanel(
                    key: headerKey,
                    animation: header.animation,
                    child: const Text('Header'),
                  ),
                ),
              ),
            ],
            child: const Text(menuTargetText),
          ),
        ),
      ),
    );
    await tester.openMenu();

    final panels = find.byType(SmartContextMenuPanel);
    expect(panels, findsNWidgets(2));
    final painters = tester.widgetList<CustomPaint>(highlightWithin(panels));
    expect(
      painters.map(
        (paint) =>
            (paint.foregroundPainter! as SmartContextMenuHighlightPainter)
                .lightDirection,
      ),
      [left, left],
    );
    final header = find.byKey(headerKey);
    final menu = find.ancestor(of: find.text('Copy'), matching: panels);
    final routeAnimation = ModalRoute.of(tester.element(menu))!.animation!;
    final headerAnimation = tester
        .widget<SmartContextMenuPanel>(header)
        .animation;
    expect(
      tester.widget<SmartContextMenuPanel>(menu).animation,
      same(routeAnimation),
    );
    expect(headerAnimation, isNot(same(routeAnimation)));
    final headerFade = find.descendant(
      of: header,
      matching: find.byType(FadeTransition),
    );
    expect(
      tester.widget<FadeTransition>(headerFade).opacity,
      same(headerAnimation),
    );
  });
}
