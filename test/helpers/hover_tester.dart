import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

const hoverColor = Color(0x33000001);
const transparent = Color(0x00000000);
const hoverStyle = SmartContextMenuStyle(highlightColor: hoverColor);

extension HoverTester on WidgetTester {
  /// Moves a mouse to the center of [target] and removes it after the test.
  Future<TestGesture> mouseAt(
    Finder target, {
    int buttons = kPrimaryButton,
  }) async {
    final mouse = await createGesture(
      kind: PointerDeviceKind.mouse,
      buttons: buttons,
    );
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(getCenter(target));
    await pump();
    return mouse;
  }
}
