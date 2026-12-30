import 'dart:math' as math;
import 'dart:ui' as ui show Brightness;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_loading_indicator.dart';

void main() {
  testWidgets(
    'advances one spoke every 125 ms and keeps its phase across themes',
    (tester) async {
      const light = Color(0xFF3C3C44);
      const dark = Color(0xFFEBEBF5);
      const spinner = SmartContextMenuLoadingIndicator(radius: 10);
      final drawing = find.descendant(
        of: find.byWidget(spinner),
        matching: find.byType(CustomPaint),
      );
      Future<void> show(ui.Brightness brightness) => tester.pumpWidget(
        SmartContextMenuTheme(
          brightness: brightness,
          child: const Center(child: spinner),
        ),
      );

      await show(ui.Brightness.light);
      expect(tester.getSize(drawing), const Size.square(20));
      void expectSpokes(Color base, List<int> alphas) {
        final canvas = _SpokeCanvas();
        final painter = tester.widget<CustomPaint>(drawing).painter!;
        painter.paint(canvas, tester.getSize(drawing));
        expect(canvas.colors, [
          for (final alpha in alphas) base.withAlpha(alpha).toARGB32(),
        ]);
      }

      const alphas = [47, 47, 47, 47, 72, 97, 122, 147];
      const next = [147, 47, 47, 47, 47, 72, 97, 122];
      final firstFrame = paints..translate(x: 10, y: 10);
      for (var i = 0; i < alphas.length; i++) {
        firstFrame
          ..rrect()
          ..rotate(angle: math.pi / 4);
      }
      expect(drawing, firstFrame);
      expectSpokes(light, alphas);
      final painter = tester.widget<CustomPaint>(drawing).painter!;
      var updates = 0;
      painter.addListener(() => updates++);
      await tester.pump(const Duration(milliseconds: 124));
      expect(updates, 0);
      await tester.pump(const Duration(milliseconds: 1));
      expect(updates, 1);
      expectSpokes(light, next);

      await show(ui.Brightness.dark);
      expectSpokes(dark, next);
      await tester.pump(const Duration(milliseconds: 875));
      expectSpokes(dark, alphas);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.binding.transientCallbackCount, 0);
    },
  );
}

// Flutter 3.32's recording canvas stores the shared Paint by reference.
// Read each color before the painter changes it for the next spoke.
class _SpokeCanvas extends TestRecordingCanvas {
  final colors = <int>[];

  @override
  void drawRRect(RRect rect, Paint paint) => colors.add(paint.color.toARGB32());
}
