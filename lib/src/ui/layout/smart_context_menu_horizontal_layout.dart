import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../core/ui/gestures/gesture_thresholds.dart';
import '../../domain/smart_context_menu_alignment.dart';

/// How the preview, the menu and the header slivers line up horizontally.
final class SmartContextMenuHorizontalLayout {
  /// The preview and header slivers always follow the widget.
  final Alignment previewAlignment;
  final EdgeInsets padding;

  /// Where to place the padded menu box on the screen.
  final Alignment menuAlignment;

  /// Keeps the screen padding on both sides, so on a screen narrower than
  /// the menu with the padding, the menu gets narrower.
  final EdgeInsets menuPadding;

  const SmartContextMenuHorizontalLayout._(
    this.previewAlignment,
    this.padding,
    this.menuAlignment,
    this.menuPadding,
  );

  /// [screenPadding] includes the system paddings.
  factory SmartContextMenuHorizontalLayout({
    required Rect anchorRect,
    required double screenWidth,
    required EdgeInsets screenPadding,
    required double menuWidth,
    SmartContextMenuAlignment menuAlignment = SmartContextMenuAlignment.auto,
  }) {
    final centerX = anchorRect.center.dx;
    final screenCenter = screenWidth / 2;
    final Alignment previewAlignment;
    final EdgeInsets padding;
    if ((centerX - screenCenter).abs() < GestureThresholds.centerThreshold) {
      previewAlignment = Alignment.topCenter;
      padding = EdgeInsets.zero;
    } else if (centerX < screenCenter) {
      previewAlignment = Alignment.topLeft;
      padding = EdgeInsets.only(
        left: anchorRect.left.clamp(screenPadding.left, screenWidth),
      );
    } else {
      previewAlignment = Alignment.topRight;
      padding = EdgeInsets.only(
        right: (screenWidth - anchorRect.right).clamp(
          screenPadding.right,
          screenWidth,
        ),
      );
    }

    final insets = EdgeInsets.only(
      left: screenPadding.left,
      right: screenPadding.right,
    );
    final freeWidth = screenWidth - insets.horizontal - menuWidth;
    if (freeWidth <= 0) {
      return SmartContextMenuHorizontalLayout._(
        previewAlignment,
        padding,
        previewAlignment,
        insets,
      );
    }
    // Use the actual preview bounds after centering and screen padding.
    final available = padding.deflateRect(
      Rect.fromLTWH(0, anchorRect.top, screenWidth, anchorRect.height),
    );
    final preview = previewAlignment.inscribe(
      Size(math.min(anchorRect.width, available.width), anchorRect.height),
      available,
    );
    final left = switch (menuAlignment) {
      SmartContextMenuAlignment.auto => null,
      SmartContextMenuAlignment.left => preview.left,
      SmartContextMenuAlignment.center => preview.center.dx - menuWidth / 2,
      SmartContextMenuAlignment.right => preview.right - menuWidth,
    };
    if (left == null) {
      // Keep the original insets and scale origin, including when the
      // menu centers between asymmetric safe areas.
      final menuPadding = insets.copyWith(
        left: padding.left.clamp(insets.left, insets.left + freeWidth),
        right: padding.right.clamp(insets.right, insets.right + freeWidth),
      );
      return SmartContextMenuHorizontalLayout._(
        previewAlignment,
        padding,
        previewAlignment,
        menuPadding,
      );
    }

    // Place the box with Align so the opening animation scales the menu
    // without scaling the distance from the edge of the screen.
    final fraction = ((left - insets.left) / freeWidth).clamp(0.0, 1.0);
    return SmartContextMenuHorizontalLayout._(
      previewAlignment,
      padding,
      FractionalOffset(fraction, 0),
      insets,
    );
  }
}
