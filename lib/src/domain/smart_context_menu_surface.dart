/// Selects which surface a [SmartContextMenuStyle] uses.
///
/// The surface is chosen on each opening. A change to
/// [SmartContextMenuStyle.surface] keeps both surface styles available.
enum SmartContextMenuSurface {
  /// Uses Liquid Glass with [SmartContextMenuStyle.glassStyle].
  ///
  /// The menu uses [standard] while the shader is unavailable or when the
  /// anchor requests high contrast. On the web, the menu and its header
  /// panels share an image of the Flutter page. The menu falls back to
  /// [standard] if it cannot capture the page or draw the glass.
  glass,

  /// Uses the standard panel with [SmartContextMenuStyle.standardStyle].
  standard,
}
