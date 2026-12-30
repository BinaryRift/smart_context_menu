// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' show CupertinoDynamicColor;
import 'package:smart_context_menu/smart_context_menu.dart';

/// The theme of all menus in the app before the user settings.
const appMenuTheme = SmartContextMenuThemeData(
  colorResolver: CupertinoDynamicColor.resolve,
  style: SmartContextMenuStyle(
    standardStyle: SmartContextMenuStandardStyle(
      blur: SmartContextMenuBlur.small,
    ),
  ),
);
