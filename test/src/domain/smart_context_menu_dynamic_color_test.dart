import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

void main() {
  const light = Color.from(
    alpha: 0.6,
    red: 0.8,
    green: 0.5,
    blue: 0.2,
    colorSpace: ColorSpace.displayP3,
  );
  const dark = Color(0xBB0A1520);
  const pair = SmartContextMenuDynamicColor(color: light, darkColor: dark);

  test('an unresolved Color exposes the light channels and color space', () {
    const Color color = pair;
    expect(color.a, light.a);
    expect(color.r, light.r);
    expect(color.g, light.g);
    expect(color.b, light.b);
    expect(color.colorSpace, light.colorSpace);
    expect(color.toARGB32(), light.toARGB32());
    expect(color.computeLuminance(), light.computeLuminance());
  });

  test('both variants participate in equality', () {
    final copy = SmartContextMenuDynamicColor(color: light, darkColor: dark);
    expect(copy, pair);
    expect(copy.hashCode, pair.hashCode);
    expect(pair, isNot(light));
    expect(
      pair,
      isNot(const SmartContextMenuDynamicColor(color: light, darkColor: light)),
    );
    expect(
      pair,
      isNot(const SmartContextMenuDynamicColor(color: dark, darkColor: dark)),
    );
  });

  test('withValues updates both variants through a Color reference', () {
    const Color color = pair;
    final result =
        color.withValues(alpha: 0.25, red: 0.3) as SmartContextMenuDynamicColor;
    expect(result.color, light.withValues(alpha: 0.25, red: 0.3));
    expect(result.darkColor, dark.withValues(alpha: 0.25, red: 0.3));
    expect(pair.color, light);
    expect(pair.darkColor, dark);
  });

  test('integer channel updates keep both variants', () {
    final changed = pair.withAlpha(20).withRed(30).withGreen(40).withBlue(50);
    expect(changed.color, const Color.fromARGB(20, 30, 40, 50));
    expect(changed.darkColor, changed.color);
  });
}
