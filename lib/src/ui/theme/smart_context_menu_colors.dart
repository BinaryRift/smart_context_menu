import 'dart:ui' show Brightness, Color;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart'
    show CupertinoDynamicColor, CupertinoTheme;
import 'package:flutter/widgets.dart' show BuildContext;

import 'smart_context_menu_theme.dart';

Brightness menuBrightnessOf(BuildContext context) =>
    SmartContextMenuTheme.of(context).brightness!;

/// The current palette still uses Cupertino colors. Honor the menu's own
/// brightness even when the surrounding app has a different preference.
Color resolveMenuColor(Color color, BuildContext context) {
  if (color is! CupertinoDynamicColor) return color;
  final brightness = menuBrightnessOf(context);
  if (brightness == CupertinoTheme.maybeBrightnessOf(context)) {
    return color.resolveFrom(context);
  }
  return brightness == Brightness.dark ? color.darkColor : color.color;
}

Color? resolveOptionalMenuColor(Color? color, BuildContext context) =>
    color == null ? null : resolveMenuColor(color, context);
