import 'dart:async' show TimeoutException;
import 'dart:js_interop';
import 'dart:ui' show FragmentProgram;

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:smart_context_menu/smart_context_menu.dart';

@JS('window.warmUpMenu')
external set _warmUpMenu(JSFunction callback);

/// Registers the first tile's menu for the web splash to open once.
SmartContextMenuController? createWarmUpController() {
  final dispatcher = WidgetsBinding.instance.platformDispatcher;
  final features = dispatcher.accessibilityFeatures;
  if (!kReleaseMode || features.highContrast || features.disableAnimations) {
    return null;
  }

  final controller = SmartContextMenuController();
  _warmUpMenu = (() => _warmUp(controller).toJS).toJS;
  return controller;
}

Future<void> _warmUp(SmartContextMenuController controller) async {
  // Both web renderers share the pending load started by the menu anchors.
  // Skip the warm-up on a slow connection instead of opening Standard.
  const asset =
      'packages/smart_context_menu/lib/src/ui/shaders/smart_context_menu_glass.frag';
  try {
    await FragmentProgram.fromAsset(
      asset,
    ).timeout(const Duration(milliseconds: 150));
  } on TimeoutException {
    return;
  }

  // A partial opening exercises the glass and its backdrop in both directions.
  final session = controller.open();
  try {
    await Future.any([
      session,
      Future<void>.delayed(const Duration(milliseconds: 180)),
    ]);
  } finally {
    await controller.close();
  }
}
