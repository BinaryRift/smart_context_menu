import 'dart:ui' show Brightness, Color;

import 'package:flutter/widgets.dart' show BuildContext, immutable;

import 'smart_context_menu_config.dart';
import 'smart_context_menu_labels.dart';
import 'smart_context_menu_style.dart';

/// Resolves an application color in the context where it is used.
///
/// Receives all colors except [SmartContextMenuDynamicColor]. Return the
/// input unchanged for colors the application does not need to resolve.
typedef SmartContextMenuColorResolver =
    Color Function(Color color, BuildContext context);

/// Settings shared by menus through [SmartContextMenuTheme].
@immutable
final class SmartContextMenuThemeData {
  /// Behavior, dimensions and positioning.
  final SmartContextMenuConfig config;

  /// Appearance of the menu and its panels.
  final SmartContextMenuStyle style;

  /// Strings displayed by the menu.
  final SmartContextMenuLabels labels;

  /// The preferred brightness. Null follows the system.
  final Brightness? brightness;

  /// An optional resolver for application colors.
  final SmartContextMenuColorResolver? colorResolver;

  /// Creates a complete theme with package defaults for omitted settings.
  const SmartContextMenuThemeData({
    this.config = const SmartContextMenuConfig(),
    this.style = const SmartContextMenuStyle(),
    this.labels = const SmartContextMenuLabels(),
    this.brightness,
    this.colorResolver,
  });

  /// Replaces whole groups. Null arguments keep the current settings.
  SmartContextMenuThemeData copyWith({
    SmartContextMenuConfig? config,
    SmartContextMenuStyle? style,
    SmartContextMenuLabels? labels,
    Brightness? brightness,
    SmartContextMenuColorResolver? colorResolver,
  }) {
    if (config == null &&
        style == null &&
        labels == null &&
        brightness == null &&
        colorResolver == null) {
      return this;
    }
    return SmartContextMenuThemeData(
      config: config ?? this.config,
      style: style ?? this.style,
      labels: labels ?? this.labels,
      brightness: brightness ?? this.brightness,
      colorResolver: colorResolver ?? this.colorResolver,
    );
  }
}
