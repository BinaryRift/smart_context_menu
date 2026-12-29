/// How a [SmartContextMenu] opens.
enum SmartContextMenuActivationMode {
  /// Opens on a long press of [SmartContextMenu.child], a secondary click
  /// with a mouse or trackpad, or from code.
  ///
  /// The menu handles the long press. Taps and drags still reach the child,
  /// as does a secondary pointer-down event.
  /// A gesture handler that waits for release can be canceled as the menu opens.
  automatic,

  /// Opens only from code via [SmartContextMenu.controller] or
  /// [SmartContextMenu.of] from a button in [SmartContextMenu.child].
  ///
  /// The menu does not listen to gestures of [SmartContextMenu.child],
  /// so it can use the long press and secondary click itself.
  manual,
}
