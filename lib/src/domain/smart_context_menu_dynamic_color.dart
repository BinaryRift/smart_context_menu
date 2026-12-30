import 'dart:ui' show Color, ColorSpace;

/// A menu color with light and dark variants.
///
/// Use it in any menu style field that accepts a [Color]. In custom content,
/// call [SmartContextMenuTheme.resolveColor] with the local build context.
/// Reading channels directly gives the light variant.
final class SmartContextMenuDynamicColor extends Color {
  /// The light variant.
  final Color color;

  /// The dark variant.
  final Color darkColor;

  /// Creates a color that follows the menu's brightness.
  const SmartContextMenuDynamicColor({
    required this.color,
    required this.darkColor,
  }) : super(0);

  // The const constructor cannot read the channels of another Color.
  @override
  double get a => color.a;

  @override
  double get r => color.r;

  @override
  double get g => color.g;

  @override
  double get b => color.b;

  @override
  ColorSpace get colorSpace => color.colorSpace;

  SmartContextMenuDynamicColor _map(Color Function(Color) update) =>
      SmartContextMenuDynamicColor(
        color: update(color),
        darkColor: update(darkColor),
      );

  /// Applies the supplied changes to both variants.
  @override
  SmartContextMenuDynamicColor withValues({
    double? alpha,
    double? red,
    double? green,
    double? blue,
    ColorSpace? colorSpace,
  }) => _map(
    (variant) => variant.withValues(
      alpha: alpha,
      red: red,
      green: green,
      blue: blue,
      colorSpace: colorSpace,
    ),
  );

  @override
  SmartContextMenuDynamicColor withAlpha(int a) => _map((c) => c.withAlpha(a));

  @override
  SmartContextMenuDynamicColor withRed(int r) => _map((c) => c.withRed(r));

  @override
  SmartContextMenuDynamicColor withGreen(int g) => _map((c) => c.withGreen(g));

  @override
  SmartContextMenuDynamicColor withBlue(int b) => _map((c) => c.withBlue(b));

  @override
  bool operator ==(Object other) =>
      other is SmartContextMenuDynamicColor &&
      other.color == color &&
      other.darkColor == darkColor;

  @override
  int get hashCode => Object.hash(color, darkColor);

  @override
  String toString() =>
      'SmartContextMenuDynamicColor(color: $color, darkColor: $darkColor)';
}
