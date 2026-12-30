import 'package:flutter/widgets.dart'
    show
        BorderRadiusGeometry,
        BoxShadow,
        Color,
        EdgeInsets,
        IconData,
        TextStyle;
import 'package:meta/meta.dart' show internal;

import '../core/ui/styles/smart_context_menu_defaults.dart';
import 'smart_context_menu_back_button_style.dart';
import 'smart_context_menu_blur.dart';
import 'smart_context_menu_glass_style.dart';
import 'smart_context_menu_row_style.dart';
import 'smart_context_menu_standard_style.dart';
import 'smart_context_menu_status_style.dart';
import 'smart_context_menu_surface.dart';

/// The appearance of a [SmartContextMenu]: colors, blurs, radii, text
/// and icons.
///
/// Set [SmartContextMenuTheme.style] or [SmartContextMenu.style].
/// Every field has a default, so set only what you need.
/// The back item, the status items and the rows have their own parts:
/// [backButtonStyle], [statusStyle] and [rowStyle].
///
/// Use [SmartContextMenuDynamicColor] to follow the menu brightness.
/// To support other color types, set [SmartContextMenuTheme.colorResolver].
///
/// ```dart
/// const menuTheme = SmartContextMenuThemeData(
///   style: SmartContextMenuStyle(
///     surface: SmartContextMenuSurface.standard,
///     standardStyle: SmartContextMenuStandardStyle(
///       blur: SmartContextMenuBlur.small,
///     ),
///     titleStyle: TextStyle(fontSize: 15, color: Color(0xFF1C1C1E)),
///   ),
/// );
/// ```
final class SmartContextMenuStyle {
  // Menu

  /// The surface of the menu. Defaults to [SmartContextMenuSurface.glass].
  ///
  /// The surface and its settings are taken from this style when the menu
  /// opens, whether this style is set on the menu or in [SmartContextMenuTheme].
  final SmartContextMenuSurface surface;

  /// The appearance of the Liquid Glass panel.
  final SmartContextMenuGlassStyle glassStyle;

  /// The Standard panel, also used when Glass is unavailable or a custom
  /// surface builder returns null.
  final SmartContextMenuStandardStyle standardStyle;

  /// The corner radius of the menu.
  ///
  /// Applied to the built-in surfaces, their borders, [menuShadows] and the
  /// local blur. A custom [SmartContextMenuStandardStyle.decoration] defines
  /// the clip for the Standard panel contents.
  /// Liquid Glass takes the smaller component of each elliptical radius
  /// and caps each corner at half the shorter side of the panel.
  /// Defaults to [SmartContextMenuDefaults.borderRadius].
  final BorderRadiusGeometry borderRadius;

  /// The shadows for the requested [surface].
  ///
  /// Liquid Glass and custom surfaces default to an empty list. Standard uses
  /// [SmartContextMenuDefaults.menuShadows], with a lighter built-in shadow
  /// on the web. These defaults also apply when falling back to Standard.
  ///
  /// An explicit list applies to both built-in surfaces and is passed to
  /// the custom builder as [SmartContextMenuSurfaceDetails.shadows].
  /// Pass an empty list to disable shadows even during fallback.
  List<BoxShadow> get menuShadows =>
      customMenuShadows ??
      (surface == SmartContextMenuSurface.standard
          ? SmartContextMenuDefaults.menuShadows
          : const []);

  /// Keeps explicit shadows distinct from the defaults of the active surface.
  @internal
  final List<BoxShadow>? customMenuShadows;

  // Background

  /// The color that dims the screen behind the menu.
  ///
  /// Defaults to [SmartContextMenuDefaults.backgroundColor].
  final Color backgroundColor;

  /// The blur of the screen behind the menu.
  ///
  /// Defaults to null. Set a blur to apply it in addition to [backgroundColor].
  final SmartContextMenuBlur? backgroundBlur;

  // Back item

  /// The appearance of the back item pinned to the top of a submenu.
  final SmartContextMenuBackButtonStyle backButtonStyle;

  // Items

  /// The padding around the content of items without their own padding,
  /// see [SmartContextMenuContentItem.padding] and
  /// [SmartContextMenuStatusItem.padding].
  ///
  /// Also used by the back and retry items.
  /// Defaults to [SmartContextMenuDefaults.itemPadding].
  final EdgeInsets itemPadding;

  /// The gap between the parts of items without their own gap, see
  /// [SmartContextMenuContentItem.childrenGap] and
  /// [SmartContextMenuStatusItem.childrenGap].
  ///
  /// Also used by the back and retry items.
  /// Defaults to [SmartContextMenuDefaults.itemChildrenGap].
  final double itemChildrenGap;

  /// The base style of item titles.
  ///
  /// Used for items without their own title style, see
  /// [SmartContextMenuContentItem.titleStyle], and for the
  /// retry and loading items. The back item merges
  /// [SmartContextMenuBackButtonStyle.titleStyle] over it. Its color is used only while an item is
  /// enabled, not destructive and has no
  /// [SmartContextMenuContentItem.tintColor],
  /// and also tints the press highlight unless [highlightColor] is set.
  /// If the style has no color, [SmartContextMenuDefaults.foregroundColor] is used.
  /// Defaults to [SmartContextMenuDefaults.titleStyle]. Titles use a
  /// platform font unless you set a font family here. The overlay supplies
  /// its own base text style independently of the app's `bodyMedium`.
  final TextStyle titleStyle;

  /// The maximum number of lines of an item title.
  ///
  /// Longer titles are truncated with an ellipsis.
  /// Defaults to [SmartContextMenuDefaults.titleMaxLines].
  final int titleMaxLines;

  /// The color of the title, icons and submenu chevron of a disabled item.
  ///
  /// Defaults to [SmartContextMenuDefaults.disabledForegroundColor].
  final Color disabledForegroundColor;

  /// The color of the title, icons and background tint of a destructive
  /// item.
  ///
  /// [SmartContextMenuContentItem.tintColor] takes precedence over it.
  /// Defaults to [SmartContextMenuDefaults.destructiveColor].
  final Color destructiveColor;

  /// The background of a disabled item, including a tinted one.
  ///
  /// If null, which is the default, disabled items have no background.
  final Color? disabledBackgroundColor;

  /// The background of a hovered or pressed item, including the back item.
  ///
  /// [SmartContextMenuBackButtonStyle.highlightColor] takes precedence
  /// for the back item.
  ///
  /// Tinted and destructive items keep their own highlight tint. If null,
  /// which is the default, the highlight uses the color of [titleStyle]. In the
  /// dark theme it uses [SmartContextMenuDefaults.darkHoverHighlightOpacity]
  /// while hovered and [SmartContextMenuDefaults.darkHighlightOpacity] while
  /// pressed. In the light theme it uses
  /// [SmartContextMenuDefaults.highlightOpacity] for both states and
  /// [SmartContextMenuDefaults.backHighlightOpacity] for the back item.
  final Color? highlightColor;

  /// The color of the dividers, see [dividersBetweenItems].
  ///
  /// Defaults to [SmartContextMenuDefaults.dividerColor].
  final Color dividerColor;

  /// The thickness of the divider, which is also the space it takes.
  ///
  /// Defaults to [SmartContextMenuDefaults.dividerThickness].
  final double dividerThickness;

  /// The empty space before the divider, on the left in left-to-right text.
  ///
  /// Defaults to 0.
  final double dividerIndent;

  /// The empty space after the divider, on the right in left-to-right text.
  ///
  /// Defaults to 0.
  final double dividerEndIndent;

  /// Whether to draw a divider between every two adjacent items, as in iOS.
  ///
  /// No divider is drawn next to a [SmartContextMenuItem.separator]. The back
  /// item of a submenu always has a divider below it. Defaults to false.
  final bool dividersBetweenItems;

  /// The thickness of a [SmartContextMenuItem.separator] without a child:
  /// its height in a menu level, its width in a [SmartContextMenuItem.row].
  ///
  /// Defaults to [SmartContextMenuDefaults.separatorThickness].
  final double separatorThickness;

  /// The color of a [SmartContextMenuItem.separator] without a child.
  ///
  /// Defaults to [SmartContextMenuDefaults.separatorColor].
  final Color separatorColor;

  // Rows

  /// The appearance of the rows, see [SmartContextMenuItem.row].
  final SmartContextMenuRowStyle rowStyle;

  // Status items

  /// The appearance of the loading, error and empty items, and of the
  /// loading indicator of a submenu or page.
  final SmartContextMenuStatusStyle statusStyle;

  // Icons

  /// The size of the icons drawn by the menu itself: the submenu chevron,
  /// the back icon, the error, retry and empty icons, and the activity
  /// indicator of loading items.
  ///
  /// Does not affect the leading and trailing widgets of items, such as
  /// [SmartContextMenuContentItem.leading].
  /// Defaults to [SmartContextMenuDefaults.iconSize].
  final double defaultIconSize;

  /// The color of the submenu chevron and the back icon.
  ///
  /// [SmartContextMenuBackButtonStyle.foregroundColor] takes precedence for
  /// the back icon. If null,
  /// the icons take the title color of their item.
  final Color? defaultIconColor;

  /// The chevron of an item that opens a submenu.
  ///
  /// Defaults to [SmartContextMenuDefaults.submenuIcon].
  final IconData submenuIcon;

  /// Creates a menu style.
  const SmartContextMenuStyle({
    this.surface = SmartContextMenuSurface.glass,
    this.glassStyle = const SmartContextMenuGlassStyle(),
    SmartContextMenuStandardStyle? standardStyle,
    this.borderRadius = SmartContextMenuDefaults.borderRadius,
    List<BoxShadow>? menuShadows,
    this.backgroundColor = SmartContextMenuDefaults.backgroundColor,
    this.backgroundBlur,
    SmartContextMenuBackButtonStyle? backButtonStyle,
    this.itemPadding = SmartContextMenuDefaults.itemPadding,
    this.itemChildrenGap = SmartContextMenuDefaults.itemChildrenGap,
    this.titleStyle = SmartContextMenuDefaults.titleStyle,
    this.titleMaxLines = SmartContextMenuDefaults.titleMaxLines,
    this.disabledForegroundColor =
        SmartContextMenuDefaults.disabledForegroundColor,
    this.destructiveColor = SmartContextMenuDefaults.destructiveColor,
    this.disabledBackgroundColor,
    this.highlightColor,
    this.dividerColor = SmartContextMenuDefaults.dividerColor,
    this.dividerThickness = SmartContextMenuDefaults.dividerThickness,
    this.dividerIndent = 0,
    this.dividerEndIndent = 0,
    this.dividersBetweenItems = false,
    double? separatorThickness,
    this.separatorColor = SmartContextMenuDefaults.separatorColor,
    SmartContextMenuRowStyle? rowStyle,
    SmartContextMenuStatusStyle? statusStyle,
    this.defaultIconSize = SmartContextMenuDefaults.iconSize,
    this.defaultIconColor,
    this.submenuIcon = SmartContextMenuDefaults.submenuIcon,
  }) : standardStyle = standardStyle ?? const SmartContextMenuStandardStyle(),
       customMenuShadows = menuShadows,
       backButtonStyle =
           backButtonStyle ?? const SmartContextMenuBackButtonStyle(),
       separatorThickness =
           separatorThickness ?? SmartContextMenuDefaults.separatorThickness,
       rowStyle = rowStyle ?? const SmartContextMenuRowStyle(),
       statusStyle = statusStyle ?? const SmartContextMenuStatusStyle();

  /// Creates a copy of this style with the given fields replaced.
  ///
  /// Changing [surface] keeps both surface styles. Null arguments keep the
  /// current values. To change one setting in a nested style, pass the
  /// result of calling `copyWith` on that style.
  SmartContextMenuStyle copyWith({
    SmartContextMenuSurface? surface,
    SmartContextMenuGlassStyle? glassStyle,
    SmartContextMenuStandardStyle? standardStyle,
    BorderRadiusGeometry? borderRadius,
    List<BoxShadow>? menuShadows,
    Color? backgroundColor,
    SmartContextMenuBlur? backgroundBlur,
    SmartContextMenuBackButtonStyle? backButtonStyle,
    EdgeInsets? itemPadding,
    double? itemChildrenGap,
    TextStyle? titleStyle,
    int? titleMaxLines,
    Color? disabledForegroundColor,
    Color? destructiveColor,
    Color? disabledBackgroundColor,
    Color? highlightColor,
    Color? dividerColor,
    double? dividerThickness,
    double? dividerIndent,
    double? dividerEndIndent,
    bool? dividersBetweenItems,
    double? separatorThickness,
    Color? separatorColor,
    SmartContextMenuRowStyle? rowStyle,
    SmartContextMenuStatusStyle? statusStyle,
    double? defaultIconSize,
    Color? defaultIconColor,
    IconData? submenuIcon,
  }) {
    return SmartContextMenuStyle(
      surface: surface ?? this.surface,
      glassStyle: glassStyle ?? this.glassStyle,
      standardStyle: standardStyle ?? this.standardStyle,
      borderRadius: borderRadius ?? this.borderRadius,
      menuShadows: menuShadows ?? customMenuShadows,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      backgroundBlur: backgroundBlur ?? this.backgroundBlur,
      backButtonStyle: backButtonStyle ?? this.backButtonStyle,
      itemPadding: itemPadding ?? this.itemPadding,
      itemChildrenGap: itemChildrenGap ?? this.itemChildrenGap,
      titleStyle: titleStyle ?? this.titleStyle,
      titleMaxLines: titleMaxLines ?? this.titleMaxLines,
      disabledForegroundColor:
          disabledForegroundColor ?? this.disabledForegroundColor,
      destructiveColor: destructiveColor ?? this.destructiveColor,
      disabledBackgroundColor:
          disabledBackgroundColor ?? this.disabledBackgroundColor,
      highlightColor: highlightColor ?? this.highlightColor,
      dividerColor: dividerColor ?? this.dividerColor,
      dividerThickness: dividerThickness ?? this.dividerThickness,
      dividerIndent: dividerIndent ?? this.dividerIndent,
      dividerEndIndent: dividerEndIndent ?? this.dividerEndIndent,
      dividersBetweenItems: dividersBetweenItems ?? this.dividersBetweenItems,
      separatorThickness: separatorThickness ?? this.separatorThickness,
      separatorColor: separatorColor ?? this.separatorColor,
      rowStyle: rowStyle ?? this.rowStyle,
      statusStyle: statusStyle ?? this.statusStyle,
      defaultIconSize: defaultIconSize ?? this.defaultIconSize,
      defaultIconColor: defaultIconColor ?? this.defaultIconColor,
      submenuIcon: submenuIcon ?? this.submenuIcon,
    );
  }
}
