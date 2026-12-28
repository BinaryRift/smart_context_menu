import 'package:flutter/widgets.dart';

/// The diagonal stripes make small edge displacements easy to see. Different
/// colors and grid marks above and below the menu expose a flipped texture.
final class ContrastPattern extends CustomPainter {
  final Animation<double>? motion;

  const ContrastPattern({this.motion}) : super(repaint: motion);

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEDF3F7), Color(0xFF499AB1), Color(0xFF232149)],
        ).createShader(bounds),
    );

    const bands = [
      Color(0xFFF2C35D),
      Color(0xFF1A434D),
      Color(0xFFE88C73),
      Color(0xFF5B4EC0),
      Color(0xFF8AD8CF),
    ];
    final stripe = Paint()..strokeWidth = 23;
    for (var i = 0; i < bands.length; i++) {
      final y = size.height * (0.24 + i * 0.145) - 96 * (motion?.value ?? 0);
      canvas.drawLine(
        Offset(0, y + size.width * 0.25),
        Offset(size.width, y),
        stripe..color = bands[i],
      );
    }

    final grid = Paint()
      ..color = const Color(0x8CEEF8FC)
      ..strokeWidth = 1;
    for (var x = 20.0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 20.0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }

  @override
  bool shouldRepaint(ContrastPattern oldDelegate) =>
      oldDelegate.motion != motion;
}
