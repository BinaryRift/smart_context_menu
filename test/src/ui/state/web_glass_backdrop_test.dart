import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/state/web_glass_backdrop.dart';

Widget _background(GlobalKey key, Color color) => RepaintBoundary(
  key: key,
  child: ColoredBox(color: color),
);

WebGlassBackdrop _capture(GlobalKey key, SmartContextMenuFrameRate rate) {
  final page = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final source = WebGlassBackdrop.capture(
    page: page,
    size: page.size,
    pixelRatio: 1,
    frameRate: rate,
    dim: CupertinoColors.transparent,
    blur: null,
    strength: const AlwaysStoppedAnimation(1),
    onFailure: () => fail('Unexpected fallback'),
  )!;
  addTearDown(source.dispose);
  return source;
}

void main() {
  testWidgets(
    'shares the current page across panels and flushes a skipped frame',
    (tester) async {
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = const Size(300, 240);
      addTearDown(tester.view.reset);
      final page = GlobalKey();
      await tester.pumpWidget(_background(page, const Color(0xFF000000)));
      final live = _capture(page, SmartContextMenuFrameRate.auto);
      final once = _capture(page, SmartContextMenuFrameRate.once);
      final limited = _capture(page, const SmartContextMenuFrameRate.limit(24));
      ui.Image texture(WebGlassBackdrop page) =>
          page.texture(const Offset(1, 1), 0);
      final original = texture(live);
      expect(original.width, 100);
      expect(original.height, 80);

      await tester.pumpWidget(
        _background(page, const Color(0xFFFF0000)),
        duration: const Duration(milliseconds: 5),
      );
      live.refresh();
      final updated = texture(live);
      expect(original.debugDisposed, isTrue);
      live.refresh();
      expect(texture(live), same(updated));
      expect(live.revision, 1);
      once.refresh();
      limited.refresh();
      expect(once.revision, 0);
      expect(limited.revision, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);

      await tester.pump(const Duration(milliseconds: 50));
      limited.refresh();
      expect(limited.revision, 1);
      for (final source in [live, limited, once]) {
        final bytes = await tester.runAsync(() => texture(source).toByteData());
        expect(bytes!.getUint8(0), source == once ? 0 : 255);
      }
      // Changing the dim updates the texture while the once snapshot stays black.
      final cached = texture(once);
      once.updateDim(const Color(0x800000FF));
      final tinted = await tester.runAsync(() => texture(once).toByteData());
      expect(cached.debugDisposed, isTrue);
      expect(tinted!.getUint8(0), 0);
      expect(tinted.getUint8(2), 128);

      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isFalse);
    },
  );

  testWidgets('adapts to Flutter changing from 60 to 120 fps and back', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(120, 120);
    addTearDown(tester.view.reset);
    final page = GlobalKey();
    await tester.pumpWidget(_background(page, const Color(0xFF000000)));
    final live = _capture(page, SmartContextMenuFrameRate.auto);
    final at60 = _capture(page, const SmartContextMenuFrameRate.limit(60));
    final at120 = _capture(page, const SmartContextMenuFrameRate.limit(120));
    final once = _capture(page, SmartContextMenuFrameRate.once);

    // Each phase lasts 100 ms. Round frame timestamps to avoid accumulating
    // fractional microseconds when advancing the test clock.
    for (final fps in [60, 120, 60]) {
      final start = live.revision;
      final start60 = at60.revision;
      var previous = Duration.zero;
      for (var frame = 1; frame <= fps ~/ 10; frame++) {
        final time = Duration(
          microseconds: (frame * Duration.microsecondsPerSecond / fps).ceil(),
        );
        await tester.pumpWidget(
          _background(page, Color(0xFF000000 + frame)),
          duration: time - previous,
        );
        previous = time;
        for (final source in [live, at60, at120, once]) {
          source.refresh();
        }
        expect(live.revision, start + frame);
        expect(at120.revision, start + frame);
        expect(at60.revision, start60 + (fps == 120 ? frame ~/ 2 : frame));
        expect(once.revision, 0);
      }
    }
  });
}
