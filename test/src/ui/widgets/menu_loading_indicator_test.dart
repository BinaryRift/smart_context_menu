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
      final firstFrame = paints..translate(x: 10, y: 10);
      for (final alpha in [47, 47, 47, 47, 72, 97, 122, 147]) {
        firstFrame
          ..rrect(color: light.withAlpha(alpha))
          ..rotate(angle: math.pi / 4);
      }
      expect(drawing, firstFrame);
      final painter = tester.widget<CustomPaint>(drawing).painter!;
      var updates = 0;
      painter.addListener(() => updates++);
      await tester.pump(const Duration(milliseconds: 124));
      expect(updates, 0);
      await tester.pump(const Duration(milliseconds: 1));
      expect(updates, 1);
      expect(drawing, paints..rrect(color: light.withAlpha(147)));

      await show(ui.Brightness.dark);
      expect(drawing, paints..rrect(color: dark.withAlpha(147)));
      await tester.pump(const Duration(milliseconds: 875));
      expect(drawing, paints..rrect(color: dark.withAlpha(47)));
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.binding.transientCallbackCount, 0);
    },
  );
}
