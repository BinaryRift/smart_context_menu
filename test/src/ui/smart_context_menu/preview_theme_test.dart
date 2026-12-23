import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_preview.dart';

import '../../../helpers/menu_tester.dart';

void main() {
  late SmartContextMenuController controller;

  setUp(() => controller = SmartContextMenuController());
  tearDown(() => controller.dispose());

  Future<void> open(
    WidgetTester tester,
    Widget child, {
    Key? pageKey,
    Brightness? switchOnOpen,
  }) async {
    final platform = tester.platformDispatcher;
    addTearDown(platform.clearPlatformBrightnessTestValue);
    platform.platformBrightnessTestValue = Brightness.light;
    await tester.pumpWidget(
      CupertinoApp(
        home: RepaintBoundary(
          key: pageKey,
          child: ColoredBox(
            color: const Color(0xff00ff00),
            child: Center(
              child: SmartContextMenu(
                controller: controller,
                items: [
                  SmartContextMenuItem.submenu(
                    title: 'Move',
                    children: [SmartContextMenuItem.simple(title: 'Archive')],
                  ),
                ],
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
    controller.open();
    if (switchOnOpen != null) {
      platform.platformBrightnessTestValue = switchOnOpen;
    }
    await tester.settleMenu(frames: 8);
  }

  testWidgets('a theme switch paints once without revealing the source', (
    tester,
  ) async {
    final page = GlobalKey();
    final key = GlobalKey();
    var paints = 0;
    await open(
      tester,
      StatefulBuilder(
        key: key,
        builder: (context, _) => CustomPaint(
          size: const Size(110, 70),
          painter: _Swatch(
            CupertinoTheme.brightnessOf(context),
            () => paints++,
          ),
        ),
      ),
      pageKey: page,
    );
    final state = key.currentState;
    await tester.tap(find.text('Move'));
    await tester.pumpAndSettle();
    expect(await _pixel(tester, _preview(tester)), 0xff0000ff);

    final idle = paints;
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(paints, idle);

    for (final mode in [Brightness.dark, Brightness.light, Brightness.dark]) {
      final old = _preview(tester);
      final before = paints;
      tester.platformDispatcher.platformBrightnessTestValue = mode;
      await tester.pump();

      // Read the underlying page in the frame that paints the new snapshot.
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(page),
      );
      final frame = boundary.toImageSync();
      try {
        expect(await _pixel(tester, frame), 0x00ff00ff);
      } finally {
        frame.dispose();
      }

      await tester.settleMenu();
      expect(
        await _pixel(tester, _preview(tester)),
        mode == Brightness.dark ? 0x0000ffff : 0xff0000ff,
      );
      expect(old.debugDisposed, isTrue);
      expect(key.currentState, same(state));
      expect(paints, before + 1);
      expect(find.text('Archive').hitTestable(), findsOneWidget);
    }

    final latest = _preview(tester);
    controller.close();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final flight = tester.widgetList<RawImage>(find.byType(RawImage));
    expect(flight, isNotEmpty);
    expect(flight.map((widget) => widget.image), everyElement(same(latest)));
    await tester.settleMenu();
    expect(latest.debugDisposed, isTrue);
    expect(key.currentState, same(state));
  });

  testWidgets(
    'the preview catches up with changes during opening and on consecutive frames',
    (tester) async {
      await open(
        tester,
        Builder(
          builder: (context) => CustomPaint(
            size: const Size(110, 70),
            painter: _Swatch(CupertinoTheme.brightnessOf(context), () {}),
          ),
        ),
        switchOnOpen: Brightness.dark,
      );
      final first = _preview(tester);
      expect(await _pixel(tester, first), 0x0000ffff);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pump();
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.settleMenu();
      expect(first.debugDisposed, isTrue);
      expect(await _pixel(tester, _preview(tester)), 0x0000ffff);
      controller.close();
      await tester.settleMenu();
    },
  );

  testWidgets('a theme switch refreshes a row with a fractional height', (
    tester,
  ) async {
    // Computing the height from the centered row's global edges loses precision.
    await open(
      tester,
      Builder(
        builder: (context) => CustomPaint(
          size: const Size(240, 52.4),
          painter: _Swatch(CupertinoTheme.brightnessOf(context), () {}),
        ),
      ),
    );
    expect(await _pixel(tester, _preview(tester)), 0xff0000ff);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.settleMenu();
    expect(await _pixel(tester, _preview(tester)), 0x0000ffff);
    controller.close();
    await tester.settleMenu();
  });

  testWidgets(
    'a new snapshot includes current content only at the original size',
    (tester) async {
      final tile = ValueNotifier((70.0, const Color(0xffff0000)));
      addTearDown(tile.dispose);
      await open(
        tester,
        ValueListenableBuilder(
          valueListenable: tile,
          builder: (_, value, _) => SizedBox(
            height: 80,
            width: value.$1,
            child: ColoredBox(color: value.$2),
          ),
        ),
      );
      final first = _preview(tester);
      tile.value = (70.0, const Color(0xff00ff00));
      await tester.settleMenu();
      expect(_preview(tester), same(first));

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.settleMenu();
      final changed = _preview(tester);
      expect(first.debugDisposed, isTrue);
      expect(await _pixel(tester, changed), 0x00ff00ff);

      tile.value = (120.0, const Color(0xff0000ff));
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.settleMenu();
      expect(_preview(tester), same(changed));
      expect(changed.debugDisposed, isFalse);
      controller.close();
      await tester.settleMenu();
      expect(changed.debugDisposed, isTrue);
    },
  );

  testWidgets(
    'closing during a refresh keeps the last preview for the flight',
    (tester) async {
      await open(
        tester,
        Builder(
          builder: (context) {
            if (CupertinoTheme.brightnessOf(context) == Brightness.dark) {
              // The parent has already scheduled the capture for this frame.
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => controller.close(),
              );
            }
            return const Text('Anchor');
          },
        ),
      );
      final image = _preview(tester);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(image.debugDisposed, isFalse);
      await tester.settleMenu();
      expect(image.debugDisposed, isTrue);
      expect(controller.isOpen, isFalse);
    },
  );
}

ui.Image _preview(WidgetTester tester) => tester
    .widget<RawImage>(
      find.descendant(
        of: find.byType(SmartContextMenuPreview),
        matching: find.byType(RawImage),
      ),
    )
    .image!;

Future<int> _pixel(WidgetTester tester, ui.Image image) async {
  final bytes = await tester.runAsync(() => image.toByteData());
  final center = (image.height ~/ 2 * image.width + image.width ~/ 2) * 4;
  return bytes!.getUint32(center);
}

class _Swatch extends CustomPainter {
  _Swatch(this.brightness, this.onPaint);
  final Brightness brightness;
  final VoidCallback onPaint;

  @override
  void paint(Canvas canvas, Size size) {
    onPaint();
    final color = brightness == Brightness.dark
        ? const Color(0xff0000ff)
        : const Color(0xffff0000);
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Swatch old) => old.brightness != brightness;
}
