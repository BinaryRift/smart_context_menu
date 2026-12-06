import 'package:flutter/cupertino.dart'
    show Brightness, BuildContext, CupertinoDynamicColor, CupertinoTheme;
import 'package:smart_context_menu/smart_context_menu.dart';

const _appMenuConfig = SmartContextMenuConfig(
  style: SmartContextMenuStyle(
    standardStyle: SmartContextMenuStandardStyle(
      blur: SmartContextMenuBlur.small,
    ),
  ),
);

/// The config of all menus in the app before the user settings.
SmartContextMenuConfig appMenuConfig(BuildContext context) {
  const mediaCapture = bool.fromEnvironment('SCM_MEDIA_CAPTURE');
  if (!mediaCapture ||
      CupertinoTheme.brightnessOf(context) != Brightness.light) {
    return _appMenuConfig;
  }

  final style = _appMenuConfig.style;
  final glass = style.glassStyle;
  final tint = CupertinoDynamicColor.resolve(glass.color, context);
  return _appMenuConfig.copyWith(
    style: style.copyWith(
      glassStyle: glass.copyWith(color: tint.withValues(alpha: 0.52)),
    ),
  );
}
