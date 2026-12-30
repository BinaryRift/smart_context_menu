import 'dart:math' as math;

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/widgets.dart';

import '../../domain/smart_context_menu_dynamic_color.dart';
import '../theme/smart_context_menu_colors.dart';

const _spokeCount = 8;
const _stepMillis = Duration.millisecondsPerSecond ~/ _spokeCount;

/// The default spinner for items, row cells and loading submenus or pages.
final class SmartContextMenuLoadingIndicator extends StatefulWidget {
  final double radius;

  const SmartContextMenuLoadingIndicator({super.key, required this.radius})
    : assert(radius > 0);

  @override
  State<SmartContextMenuLoadingIndicator> createState() =>
      _SmartContextMenuLoadingIndicatorState();
}

class _SmartContextMenuLoadingIndicatorState
    extends State<SmartContextMenuLoadingIndicator>
    with SingleTickerProviderStateMixin {
  static const _color = SmartContextMenuDynamicColor(
    color: Color(0xFF3C3C44),
    darkColor: Color(0xFFEBEBF5),
  );

  final _step = ValueNotifier(0);
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    // One turn per second. Notify the painter only when a spoke changes.
    _ticker = createTicker((elapsed) {
      _step.value = elapsed.inMilliseconds ~/ _stepMillis % _spokeCount;
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _step.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(widget.radius * 2),
      painter: _SpinnerPainter(_step, resolveMenuColor(_color, context)),
    ),
  );
}

class _SpinnerPainter extends CustomPainter {
  final ValueNotifier<int> step;
  final Color color;

  _SpinnerPainter(this.step, this.color) : super(repaint: step);

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide / 2;
    final halfWidth = radius / 10;
    final spoke = RRect.fromRectAndRadius(
      Rect.fromLTRB(-halfWidth, -radius, halfWidth, -radius / 3),
      Radius.circular(halfWidth),
    );
    final brush = Paint();
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    for (var i = 0; i < _spokeCount; i++) {
      // Each step dims the previous spoke until it reaches the base alpha.
      final age = (step.value - 1 - i) % _spokeCount;
      brush.color = color.withAlpha(math.max(47, 147 - age * 25));
      canvas.drawRRect(spoke, brush);
      canvas.rotate(2 * math.pi / _spokeCount);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) =>
      color != oldDelegate.color || step != oldDelegate.step;
}
