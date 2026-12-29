import 'package:flutter/widgets.dart' show EdgeInsets;

import '../core/ui/styles/smart_context_menu_defaults.dart';
import 'smart_context_menu_activation_mode.dart';
import 'smart_context_menu_alignment.dart';
import 'smart_context_menu_frame_rate.dart';
import 'smart_context_menu_labels.dart';
import 'smart_context_menu_style.dart';

/// The behavior and appearance of a [SmartContextMenu].
///
/// Every field has a default, so set only what you need. The appearance is
/// set by [style].
///
/// To use one config for all menus in the app or in a part of the tree, set
/// it with a [SmartContextMenuTheme]. Pass it to [SmartContextMenu.config]
/// to set it for one menu: it replaces the theme then.
///
/// ```dart
/// const menuConfig = SmartContextMenuConfig(
///   menuWidth: 220,
///   labels: SmartContextMenuLabels(retry: 'Retry'),
///   style: SmartContextMenuStyle(
///     standardStyle: SmartContextMenuStandardStyle(blur: SmartContextMenuBlur.small),
///   ),
/// );
///
/// SmartContextMenuTheme(
///   config: menuConfig,
///   child: child,
/// )
/// ```
final class SmartContextMenuConfig {
  /// The strings shown by the menu itself.
  final SmartContextMenuLabels labels;

  /// Whether to play haptic feedback.
  ///
  /// Feedback plays when the menu opens on long press, an item is
  /// highlighted or tapped, the preview is tapped, and a submenu opens
  /// or closes.
  /// Defaults to true.
  final bool enableHaptics;

  /// Whether swiping right in LTR or left in RTL on a submenu returns to
  /// the parent level.
  ///
  /// The submenu follows the finger and slides back in place if the swipe
  /// is short and slow. The back item works either way. Defaults to true.
  final bool enableSwipeBack;

  /// Whether tapping outside the menu and its preview closes the menu.
  ///
  /// Defaults to true.
  final bool barrierDismissible;

  /// How the menu opens.
  ///
  /// Both modes allow opening from code with [SmartContextMenu.of] or
  /// [SmartContextMenu.controller]. By default, the menu also opens on long
  /// press and secondary click ([SmartContextMenuActivationMode.automatic]).
  /// Use [SmartContextMenuActivationMode.manual] to disable both gestures.
  final SmartContextMenuActivationMode activationMode;

  /// How the menu lines up horizontally below the preview.
  ///
  /// Defaults to [SmartContextMenuAlignment.auto]. Choosing an edge or
  /// the center leaves the preview and header slivers in place. The menu
  /// shifts inward when needed to keep [screenPadding] and the safe area.
  final SmartContextMenuAlignment menuAlignment;

  /// The width of the menu.
  ///
  /// On a screen narrower than the width with [screenPadding], the menu
  /// gets narrower. Defaults to [SmartContextMenuDefaults.menuWidth].
  final double menuWidth;

  /// The maximum height of the menu as a fraction of the screen height.
  ///
  /// Items that do not fit are scrolled.
  /// Defaults to [SmartContextMenuDefaults.menuHeightFactor].
  final double menuHeightFactor;

  /// The minimum distance between the menu and the screen edges.
  ///
  /// It is added to the safe area, for example below the status bar and
  /// next to the notch in landscape.
  /// Defaults to [SmartContextMenuDefaults.screenPadding].
  final EdgeInsets screenPadding;

  /// The gap between the preview and the menu.
  ///
  /// Defaults to [SmartContextMenuDefaults.menuGap].
  final double menuGap;

  /// Whether the widget and the menu move back down when the menu gets
  /// shorter, for example after returning from a submenu.
  ///
  /// The widget moves up when the menu grows and does not fit below it.
  /// With this flag, it also moves back down as the menu shrinks, but never
  /// below its place and never while the widget and the menu scroll.
  /// Defaults to `false`, so the menu stays under the finger: after tapping
  /// the back item, the parent menu starts where the back item was.
  final bool moveBackDown;

  /// How often Liquid Glass on the web updates its image of the page.
  ///
  /// All glass panels in one menu share the same image. The page stays
  /// live. This setting only limits page captures inside the glass.
  /// Ignored on other platforms and when using the standard surface.
  ///
  /// The image comes from the underlying Flutter page. Platform views,
  /// external textures and separate overlay entries may be missing from
  /// the glass even when visible on screen.
  ///
  /// Defaults to [SmartContextMenuFrameRate.auto]. Use
  /// `SmartContextMenuFrameRate.limit(30)` for up to 30 updates per second
  /// or [SmartContextMenuFrameRate.once] for one image per opening.
  final SmartContextMenuFrameRate webGlassFrameRate;

  /// The appearance of the menu.
  ///
  /// Defaults to `const SmartContextMenuStyle()`.
  final SmartContextMenuStyle style;

  /// Creates a menu configuration.
  const SmartContextMenuConfig({
    this.labels = const SmartContextMenuLabels(),
    this.enableHaptics = true,
    this.enableSwipeBack = true,
    this.barrierDismissible = true,
    this.activationMode = SmartContextMenuActivationMode.automatic,
    this.menuAlignment = SmartContextMenuAlignment.auto,
    this.menuWidth = SmartContextMenuDefaults.menuWidth,
    this.menuHeightFactor = SmartContextMenuDefaults.menuHeightFactor,
    this.screenPadding = SmartContextMenuDefaults.screenPadding,
    this.menuGap = SmartContextMenuDefaults.menuGap,
    this.moveBackDown = false,
    this.webGlassFrameRate = SmartContextMenuFrameRate.auto,
    this.style = const SmartContextMenuStyle(),
  });

  /// Creates a copy of this config with the given fields replaced.
  ///
  /// ```dart
  /// final manualConfig = menuConfig.copyWith(
  ///   activationMode: SmartContextMenuActivationMode.manual,
  /// );
  /// ```
  SmartContextMenuConfig copyWith({
    SmartContextMenuLabels? labels,
    bool? enableHaptics,
    bool? enableSwipeBack,
    bool? barrierDismissible,
    SmartContextMenuActivationMode? activationMode,
    SmartContextMenuAlignment? menuAlignment,
    double? menuWidth,
    double? menuHeightFactor,
    EdgeInsets? screenPadding,
    double? menuGap,
    bool? moveBackDown,
    SmartContextMenuFrameRate? webGlassFrameRate,
    SmartContextMenuStyle? style,
  }) {
    return SmartContextMenuConfig(
      labels: labels ?? this.labels,
      enableHaptics: enableHaptics ?? this.enableHaptics,
      enableSwipeBack: enableSwipeBack ?? this.enableSwipeBack,
      barrierDismissible: barrierDismissible ?? this.barrierDismissible,
      activationMode: activationMode ?? this.activationMode,
      menuAlignment: menuAlignment ?? this.menuAlignment,
      menuWidth: menuWidth ?? this.menuWidth,
      menuHeightFactor: menuHeightFactor ?? this.menuHeightFactor,
      screenPadding: screenPadding ?? this.screenPadding,
      menuGap: menuGap ?? this.menuGap,
      moveBackDown: moveBackDown ?? this.moveBackDown,
      webGlassFrameRate: webGlassFrameRate ?? this.webGlassFrameRate,
      style: style ?? this.style,
    );
  }
}
