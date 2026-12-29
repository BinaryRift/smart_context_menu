import 'package:flutter/widgets.dart'
    show
        BorderRadiusGeometry,
        BoxDecoration,
        Color,
        Decoration,
        IconData,
        ShapeDecoration,
        TextStyle;

import '../core/ui/styles/smart_context_menu_defaults.dart';
import 'smart_context_menu_blur.dart';

/// The appearance of the back item pinned to the top of a submenu.
///
/// Set it as [SmartContextMenuStyle.backButtonStyle]. The back item also
/// takes [SmartContextMenuStyle.titleStyle], the item padding and
/// [SmartContextMenuStyle.defaultIconSize] of the style, and always has a
/// divider below it.
///
/// ```dart
/// const style = SmartContextMenuStyle(
///   backButtonStyle: SmartContextMenuBackButtonStyle(
///     foregroundColor: Color(0xFF0A84FF),
///     blur: SmartContextMenuBlur.extraStrong,
///   ),
/// );
/// ```
final class SmartContextMenuBackButtonStyle {
  /// The background decoration of the back item.
  ///
  /// Takes precedence over [backgroundColor] and [borderRadius]. Its shape
  /// clips both the back item and [blur]. Use a decoration that supports
  /// [Decoration.getClipPath], such as [BoxDecoration] or [ShapeDecoration].
  /// A transparent decoration shows the blurred scrolling items underneath.
  final Decoration? decoration;

  /// The fill of the pinned Back row at the top of a submenu.
  ///
  /// When [decoration] is null, an explicit color uses the supplied alpha
  /// together with the row's usual shape, divider and blur.
  /// A `CupertinoDynamicColor` is resolved in the menu.
  /// If this color is null, the row uses `standardStyle.color` on Standard
  /// and custom surfaces, and the glass tint at 14% opacity on Liquid Glass.
  final Color? backgroundColor;

  /// The overlay color when the Back row is pressed or hovered.
  ///
  /// Defaults to null, which uses [SmartContextMenuStyle.highlightColor]
  /// or the built-in Back highlight. A `CupertinoDynamicColor` is resolved
  /// in the menu.
  final Color? highlightColor;

  /// The blur behind the back item.
  ///
  /// Visible when submenu items scroll under the back item. If null,
  /// they are not blurred. Defaults to [SmartContextMenuBlur.strong].
  final SmartContextMenuBlur? blur;

  /// The corner radius of the back item.
  ///
  /// Ignored when [decoration] is set; that decoration determines the clip
  /// instead. Defaults to [SmartContextMenuDefaults.backButtonBorderRadius].
  final BorderRadiusGeometry borderRadius;

  /// The title and icon color of the back item.
  ///
  /// If null, the title uses [titleStyle] over
  /// [SmartContextMenuStyle.titleStyle], and the icon uses
  /// [SmartContextMenuStyle.defaultIconColor].
  final Color? foregroundColor;

  /// The style of the back item title, merged over
  /// [SmartContextMenuStyle.titleStyle].
  ///
  /// [foregroundColor] takes precedence over its color.
  /// Defaults to [SmartContextMenuDefaults.backButtonTitleStyle].
  final TextStyle titleStyle;

  /// The icon of the back item.
  ///
  /// Defaults to [SmartContextMenuDefaults.backIcon], which points the other
  /// way in right-to-left text.
  final IconData icon;

  /// Creates a back item style.
  const SmartContextMenuBackButtonStyle({
    this.decoration,
    this.backgroundColor,
    this.highlightColor,
    this.blur = SmartContextMenuBlur.strong,
    this.borderRadius = SmartContextMenuDefaults.backButtonBorderRadius,
    this.foregroundColor,
    this.titleStyle = SmartContextMenuDefaults.backButtonTitleStyle,
    this.icon = SmartContextMenuDefaults.backIcon,
  });

  /// Creates a copy of this style with the given fields replaced.
  ///
  /// Null arguments keep the current values, including for [blur] and
  /// [backgroundColor]. Create a new style without [backgroundColor] to
  /// restore the fill chosen by the menu surface.
  SmartContextMenuBackButtonStyle copyWith({
    Decoration? decoration,
    Color? backgroundColor,
    Color? highlightColor,
    SmartContextMenuBlur? blur,
    BorderRadiusGeometry? borderRadius,
    Color? foregroundColor,
    TextStyle? titleStyle,
    IconData? icon,
  }) {
    return SmartContextMenuBackButtonStyle(
      decoration: decoration ?? this.decoration,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      highlightColor: highlightColor ?? this.highlightColor,
      blur: blur ?? this.blur,
      borderRadius: borderRadius ?? this.borderRadius,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      titleStyle: titleStyle ?? this.titleStyle,
      icon: icon ?? this.icon,
    );
  }
}
