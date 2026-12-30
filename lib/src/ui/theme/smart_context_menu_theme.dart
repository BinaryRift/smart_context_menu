import 'dart:ui' as ui show Brightness;

import 'package:flutter/widgets.dart';

import '../../domain/smart_context_menu_config.dart';
import '../../domain/smart_context_menu_dynamic_color.dart';
import '../../domain/smart_context_menu_labels.dart';
import '../../domain/smart_context_menu_style.dart';
import '../../domain/smart_context_menu_theme_data.dart';

/// Shares menu settings with descendants.
///
/// Each setting inherits independently. A supplied [config], [style] or
/// [labels] replaces that entire group. Use [SmartContextMenuTheme.fromData]
/// to replace all settings at once.
///
/// ```dart
/// SmartContextMenuTheme(
///   style: const SmartContextMenuStyle(
///     surface: SmartContextMenuSurface.standard,
///   ),
///   child: child,
/// )
/// ```
///
/// An open menu follows changes to brightness and local inherited themes.
/// It keeps the surface, config, style and labels selected when it opened.
///
/// To change only the width of one menu, keep the other config fields
/// with `SmartContextMenuTheme.of(context).config.copyWith(menuWidth: 280)`.
final class SmartContextMenuTheme extends StatelessWidget {
  /// Behavior, dimensions and positioning.
  final SmartContextMenuConfig? config;

  /// Appearance of the menu and its panels.
  final SmartContextMenuStyle? style;

  /// Strings displayed by the menu.
  final SmartContextMenuLabels? labels;

  /// The preferred brightness. Without an override, menus follow
  /// [MediaQuery.platformBrightnessOf], falling back to `Brightness.light`.
  ///
  /// If the app controls its brightness, read it inside the app builder
  /// with `Theme.brightnessOf(context)` or `CupertinoTheme.brightnessOf(context)`.
  final ui.Brightness? brightness;

  /// Resolves colors other than [SmartContextMenuDynamicColor].
  ///
  /// For Cupertino colors, pass `CupertinoDynamicColor.resolve` from the
  /// library used by the app. Without a resolver these colors pass through
  /// unchanged.
  final SmartContextMenuColorResolver? colorResolver;

  final SmartContextMenuThemeData? _data;

  /// The subtree that uses this theme.
  final Widget child;

  /// Inherits omitted settings from the surrounding theme.
  const SmartContextMenuTheme({
    super.key,
    this.config,
    this.style,
    this.labels,
    this.brightness,
    this.colorResolver,
    required this.child,
  }) : _data = null;

  /// Replaces the surrounding theme with [data].
  ///
  /// A null brightness in [data] follows the system.
  const SmartContextMenuTheme.fromData({
    super.key,
    required SmartContextMenuThemeData data,
    required this.child,
  }) : _data = data,
       config = null,
       style = null,
       labels = null,
       brightness = null,
       colorResolver = null;

  /// The effective settings, using package defaults without a theme.
  ///
  /// Read the individual groups with `of(context).config`, `of(context).style`
  /// and `of(context).labels`. The returned brightness is always resolved.
  static SmartContextMenuThemeData of(BuildContext context) {
    return maybeOf(context) ??
        SmartContextMenuThemeData(
          brightness: MediaQuery.platformBrightnessOf(context),
        );
  }

  /// The effective settings, or null without a theme.
  static SmartContextMenuThemeData? maybeOf(BuildContext context) {
    final data = _inheritedData(context);
    if (data == null || data.brightness != null) return data;

    // A theme can wrap the app, above its MediaQuery. Resolve the system
    // brightness where the settings are read.
    return data.copyWith(brightness: MediaQuery.platformBrightnessOf(context));
  }

  /// Resolves a color for a custom item, header or surface.
  ///
  /// [SmartContextMenuDynamicColor] follows the menu's brightness. Other
  /// colors go through [colorResolver] when provided, or pass through unchanged.
  static Color resolveColor(BuildContext context, Color color) {
    if (color is SmartContextMenuDynamicColor) {
      return of(context).brightness == ui.Brightness.dark
          ? color.darkColor
          : color.color;
    }
    final resolver = _inheritedData(context)?.colorResolver;
    return resolver?.call(color, context) ?? color;
  }

  static SmartContextMenuThemeData? _inheritedData(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_MenuTheme>()?.data;
  }

  @override
  Widget build(BuildContext context) {
    final data =
        _data ??
        (_inheritedData(context) ?? const SmartContextMenuThemeData()).copyWith(
          config: config,
          style: style,
          labels: labels,
          brightness: brightness,
          colorResolver: colorResolver,
        );
    return _MenuTheme(data: data, child: child);
  }
}

final class _MenuTheme extends InheritedWidget {
  final SmartContextMenuThemeData data;

  const _MenuTheme({required this.data, required super.child});

  @override
  bool updateShouldNotify(_MenuTheme oldWidget) {
    final old = oldWidget.data;
    return data.config != old.config ||
        data.style != old.style ||
        data.labels != old.labels ||
        data.brightness != old.brightness ||
        data.colorResolver != old.colorResolver;
  }
}
