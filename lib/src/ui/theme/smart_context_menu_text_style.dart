import 'dart:ui' as ui show TextLeadingDistribution;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/widgets.dart';

import '../../core/ui/styles/smart_context_menu_defaults.dart';
import 'smart_context_menu_colors.dart';

/// Base metrics for titles, headers and custom content in the overlay.
TextStyle menuTextStyle(BuildContext context) {
  final platform = defaultTargetPlatform;
  return TextStyle(
    inherit: false,
    color: resolveMenuColor(SmartContextMenuDefaults.foregroundColor, context),
    fontFamily: switch (platform) {
      TargetPlatform.iOS => 'CupertinoSystemText',
      TargetPlatform.macOS => '.AppleSystemUIFont',
      TargetPlatform.windows => 'Segoe UI',
      _ => 'Roboto',
    },
    fontFamilyFallback: platform == TargetPlatform.linux
        ? const [
            'Ubuntu',
            'Adwaita Sans',
            'Cantarell',
            'DejaVu Sans',
            'Liberation Sans',
            'Arial',
          ]
        : null,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.43,
    letterSpacing: 0.25,
    textBaseline: TextBaseline.alphabetic,
    leadingDistribution: ui.TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );
}
