import 'dart:ui' show Brightness, Color;

import 'package:flutter/widgets.dart' show BuildContext;

import 'smart_context_menu_theme.dart';

Brightness menuBrightnessOf(BuildContext context) =>
    SmartContextMenuTheme.of(context).brightness!;

Color resolveMenuColor(Color color, BuildContext context) =>
    SmartContextMenuTheme.resolveColor(context, color);

Color? resolveOptionalMenuColor(Color? color, BuildContext context) =>
    color == null ? null : resolveMenuColor(color, context);
