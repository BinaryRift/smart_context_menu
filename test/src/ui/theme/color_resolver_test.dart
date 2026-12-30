// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_background.dart';

import '../../../helpers/appearance_tester.dart';
import '../../../helpers/menu_tester.dart';

void main() {
  const local = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFAABBCC),
    darkColor: Color(0xFF112233),
  );
  const menu = SmartContextMenuDynamicColor(
    color: Color(0xFF335577),
    darkColor: Color(0xFF88AACC),
  );
  const plain = Color(0xFFAAFFAA);
  const reader = SizedBox();

  testWidgets('without a resolver only menu colors follow brightness', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(platformBrightness: Brightness.dark),
        child: reader,
      ),
    );
    final context = tester.element(find.byWidget(reader));
    expect(
      SmartContextMenuTheme.resolveColor(context, menu),
      same(menu.darkColor),
    );
    expect(SmartContextMenuTheme.resolveColor(context, local), same(local));
    expect(SmartContextMenuTheme.resolveColor(context, plain), same(plain));
  });

  testWidgets('the resolver receives other colors and the caller context', (
    tester,
  ) async {
    final calls = <(Color, BuildContext)>[];
    await tester.pumpWidget(
      SmartContextMenuTheme(
        colorResolver: (color, context) {
          calls.add((color, context));
          return plain;
        },
        child: const SmartContextMenuTheme(
          brightness: Brightness.light,
          child: reader,
        ),
      ),
    );
    final context = tester.element(find.byWidget(reader));
    expect(SmartContextMenuTheme.resolveColor(context, menu), same(menu.color));
    expect(SmartContextMenuTheme.resolveColor(context, local), same(plain));
    expect(SmartContextMenuTheme.resolveColor(context, plain), same(plain));
    expect(calls, [(local, context), (plain, context)]);
  });

  testWidgets(
    'an open menu follows local Cupertino colors independently of menu brightness',
    (tester) async {
      final mode = ValueNotifier(Brightness.dark);
      addTearDown(mode.dispose);
      const style = SmartContextMenuStyle(
        surface: SmartContextMenuSurface.standard,
        standardStyle: SmartContextMenuStandardStyle(
          color: local,
          border: BorderSide(color: local),
        ),
        backgroundColor: local,
        defaultIconColor: local,
        titleStyle: TextStyle(color: local),
        separatorColor: local,
      );
      await tester.pumpWidget(
        CupertinoApp(
          theme: const CupertinoThemeData(brightness: Brightness.light),
          home: SmartContextMenuTheme(
            brightness: Brightness.light,
            colorResolver: CupertinoDynamicColor.resolve,
            style: style,
            child: ValueListenableBuilder(
              valueListenable: mode,
              builder: (_, brightness, child) => CupertinoTheme(
                data: CupertinoThemeData(brightness: brightness),
                child: child!,
              ),
              child: Center(
                child: SmartContextMenu(
                  items: [
                    ...submenuItems(),
                    SmartContextMenuItem.separator(),
                    SmartContextMenuItem.simple(
                      title: 'Fixed',
                      titleStyle: const TextStyle(color: menu),
                    ),
                  ],
                  child: const Text(menuTargetText),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.openMenu();

      void check(Color expected) {
        expect(tester.titleStyleOf('More').color, isSameColorAs(expected));
        expect(tester.titleStyleOf('Fixed').color, same(menu.color));
        final arrow = tester.widget<Icon>(
          find.byIcon(SmartContextMenuDefaults.submenuIcon),
        );
        expect(arrow.color, isSameColorAs(expected));
        final dim = tester.widget<ColoredBox>(
          find.descendant(
            of: find.byType(SmartContextMenuBackground),
            matching: find.byType(ColoredBox),
          ),
        );
        expect(dim.color, isSameColorAs(expected));
        final boxes = tester
            .widgetList<DecoratedBox>(
              find.ancestor(
                of: find.text('More'),
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((box) => box.decoration)
            .whereType<BoxDecoration>();
        expect(
          boxes.map((box) => box.color),
          contains(isSameColorAs(expected)),
        );
        expect(
          boxes.map((box) => box.border?.top.color),
          contains(isSameColorAs(expected)),
        );
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is ColoredBox &&
                widget != dim &&
                widget.color.toARGB32() == expected.toARGB32(),
          ),
          findsOneWidget,
        );
      }

      check(local.darkColor);
      mode.value = Brightness.light;
      await tester.settleMenu();
      check(local.color);
      mode.value = Brightness.dark;
      await tester.settleMenu();
      check(local.darkColor);
    },
  );
}
