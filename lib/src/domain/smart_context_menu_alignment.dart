/// Where the menu lines up horizontally below the preview.
///
/// The edges are physical in both left-to-right and right-to-left layouts.
enum SmartContextMenuAlignment {
  /// Choose the edge closest to the screen edge, or center the menu
  /// when the widget is near the middle of the screen.
  auto,

  /// Line up the left edges of the menu and the preview.
  left,

  /// Center the menu under the preview.
  center,

  /// Line up the right edges of the menu and the preview.
  right,
}
