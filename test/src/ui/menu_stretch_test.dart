import 'dart:ui' show FragmentProgram;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/view/smart_context_menu_view.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_blur_box.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_panel.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_shadow_box.dart';

import '../../helpers/menu_tester.dart';

void main() {
  testWidgets('a glass menu stays expanded while dragged and resets', (
    tester,
  ) async {
    final program = await tester.runAsync(
      () => FragmentProgram.fromAsset(
        'lib/src/ui/shaders/smart_context_menu_glass.frag',
      ),
    );
    const config = SmartContextMenuConfig();
    final glass = (program: program!, style: config.style.glassStyle);
    final height = ValueNotifier<double>(0);
    final previewMotion = ValueNotifier(Offset.zero);
    addTearDown(height.dispose);
    addTearDown(previewMotion.dispose);
    var taps = 0;
    await tester.pumpWidget(
      CupertinoApp(
        home: Center(
          child: SmartContextMenuPanelScope(
            style: config.style,
            glass: glass,
            child: SmartContextMenuView(
              initialItems: [
                SmartContextMenuItem.simple(
                  title: 'Item',
                  closeOnTap: false,
                  onTap: () => taps++,
                ),
              ],
              config: config,
              heightNotifier: height,
              previewMotionNotifier: previewMotion,
              glass: glass,
              animation: const AlwaysStoppedAnimation(1),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final panel = find.byType(SmartContextMenuPanel);
    final original = tester.getRect(panel);
    final itemCenter = tester.getCenter(find.text('Item'));
    final gesture = await tester.startGesture(itemCenter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.getRect(panel).width, lessThan(original.width * 1.01));
    await tester.pump(const Duration(milliseconds: 80));
    final pressed = tester.getRect(panel);
    expect(pressed.width, closeTo(original.width * 1.01, 0.01));
    expect(pressed.height, closeTo(original.height * 1.01, 0.01));
    expect(pressed.center.dx, closeTo(original.center.dx, 0.01));
    expect(pressed.center.dy, closeTo(original.center.dy, 0.01));
    expect(previewMotion.value, Offset.zero);

    await gesture.moveBy(const Offset(10, 0));
    await tester.pumpAndSettle();
    final dragged = tester.getRect(panel);
    expect(dragged.width, greaterThan(pressed.width));
    expect(dragged.height, lessThan(pressed.height));

    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(tester.getRect(panel), original);
    expect(taps, 0);

    final secondPress = await tester.startGesture(itemCenter);
    await tester.pumpAndSettle();
    expect(tester.getRect(panel), pressed);
    await secondPress.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(tester.getRect(panel), original);
  });

  testWidgets('dragging over an item does not rebuild it', (tester) async {
    var builds = 0;

    await tester.pumpMenu(
      items: [
        SmartContextMenuItem.simple(
          closeOnTap: false,
          onTap: () {},
          customBuilder: (context, state) {
            builds++;
            return const Text('Item');
          },
        ),
      ],
    );
    await tester.openMenu();

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Item')),
    );
    await tester.pump();
    final buildsAfterPress = builds;

    for (var i = 1; i <= 5; i++) {
      await gesture.moveBy(const Offset(4, 0));
      await tester.pump();
    }

    expect(builds, buildsAfterPress);

    await gesture.up();
    await tester.settleMenu();
  });

  testWidgets(
    'a Standard menu scales on press and its preview follows a drag',
    (tester) async {
      await tester.pumpMenu(
        config: const SmartContextMenuConfig(
          style: SmartContextMenuStyle(
            surface: SmartContextMenuSurface.standard,
          ),
        ),
        items: [
          SmartContextMenuItem.simple(
            title: 'Item',
            closeOnTap: false,
            onTap: () {},
          ),
        ],
      );
      await tester.openMenu();

      Offset previewOffset() {
        final transform = tester.widget<Transform>(
          find
              .descendant(
                of: find.byType(TweenAnimationBuilder<Offset>),
                matching: find.byType(Transform),
              )
              .first,
        );
        final translation = transform.transform.getTranslation();
        return Offset(translation.x, translation.y);
      }

      final panel = find.byType(SmartContextMenuPanel);
      final original = tester.getRect(panel);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Item')),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(panel).width, closeTo(original.width * 1.01, 0.01));
      await gesture.moveBy(const Offset(40, 0));
      await tester.pumpAndSettle();

      expect(tester.getRect(panel).height, lessThan(original.height * 1.01));
      expect(previewOffset().dx, greaterThan(0));
      expect(previewOffset().dy, 0);

      await gesture.up();
      await tester.pumpAndSettle();

      expect(previewOffset(), Offset.zero);
      expect(tester.getRect(panel), original);
    },
  );

  testWidgets('the blur and the shadow follow the stretched menu', (
    tester,
  ) async {
    await tester.pumpMenu(
      config: const SmartContextMenuConfig(
        style: SmartContextMenuStyle(
          standardStyle: SmartContextMenuStandardStyle(
            blur: SmartContextMenuBlur.small,
          ),
        ),
      ),
      items: [
        SmartContextMenuItem.simple(
          title: 'Item',
          closeOnTap: false,
          onTap: () {},
        ),
      ],
    );
    await tester.openMenu();

    final blur = find.byType(SmartContextMenuBlurBox);
    final shadow = find.byType(SmartContextMenuShadowBox);
    final blurCenter = tester.getCenter(blur);
    final shadowCenter = tester.getCenter(shadow);

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Item')),
    );
    await tester.pump();
    await gesture.moveBy(const Offset(40, 0));
    await tester.pumpAndSettle();

    expect(tester.getCenter(blur).dx, greaterThan(blurCenter.dx));
    expect(tester.getCenter(shadow).dx, greaterThan(shadowCenter.dx));

    await gesture.up();
    await tester.pumpAndSettle();

    expect(tester.getCenter(blur), blurCenter);
    expect(tester.getCenter(shadow), shadowCenter);
  });
}
