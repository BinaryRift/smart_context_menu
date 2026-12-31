/// Strings used by the menu and its accessibility actions.
///
/// Override them to localize the menu, for example in
/// a [SmartContextMenuTheme] to localize all menus at once:
///
/// ```dart
/// const SmartContextMenuThemeData(
///   labels: SmartContextMenuLabels(
///     showMenuHint: 'Mostrar menú',
///     menu: 'Menú contextual',
///     submenu: 'Submenú',
///     preview: 'Vista previa',
///     barrierDismissLabel: 'Cerrar el menú',
///     destructiveHint: 'Acción destructiva',
///     submenuHint: 'Abre un submenú',
///     back: 'Atrás',
///     retry: 'Reintentar',
///     loading: 'Cargando…',
///     error: 'No se pudo cargar',
///     empty: 'No hay elementos',
///   ),
/// )
/// ```
final class SmartContextMenuLabels {
  /// The screen reader hint for opening the menu with a long press.
  ///
  /// Used in automatic mode when there are items. TalkBack supports this
  /// hint. VoiceOver on iOS ignores it. Defaults to 'Show menu'.
  final String showMenuHint;

  /// The screen reader name of the root menu. Also names the long press
  /// target if it has no label or value. Defaults to 'Context menu'.
  final String menu;

  /// The screen reader name of a submenu without a title. Defaults to 'Submenu'.
  final String submenu;

  /// The fallback label for a tappable preview without a
  /// [SmartContextMenu.previewSemanticLabel]. Defaults to 'Preview'.
  final String preview;

  /// The accessibility label for dismissing the menu from the area outside it.
  ///
  /// Used when [SmartContextMenuConfig.barrierDismissible] is true.
  /// Defaults to `'Dismiss'`. Supply the translation here even if the app
  /// already provides Material or Cupertino localizations.
  final String barrierDismissLabel;

  /// The screen reader hint for actions marked as destructive.
  ///
  /// Defaults to `'Destructive action'`.
  final String destructiveHint;

  /// The screen reader hint for items that open a submenu.
  ///
  /// Defaults to `'Opens submenu'`. A destructive submenu also announces
  /// [destructiveHint].
  final String submenuHint;

  /// The title of the back item in a submenu.
  ///
  /// Defaults to `'Back'`.
  final String back;

  /// The title of the item that retries a failed load.
  ///
  /// Shown when a submenu or a [SmartContextMenuItem.async] item fails
  /// to load, unless its [SmartContextMenuItem.error] item has its own
  /// title. Screen readers get [error] and [retry] together for the
  /// default button, or [retry] as a hint for custom content.
  /// Defaults to `'Try again'`.
  final String retry;

  /// The title of a [SmartContextMenuItem.loading] item without its own
  /// title, for example the default loading item of
  /// a [SmartContextMenuItem.async] item. Also labels the default
  /// indicator while a submenu or page loads.
  /// Defaults to `'Loading…'`.
  final String loading;

  /// The title of a [SmartContextMenuItem.error] item without its own title.
  ///
  /// Defaults to `'Could not load'`.
  final String error;

  /// The title of a [SmartContextMenuItem.empty] item without its own title.
  ///
  /// Defaults to `'No items'`.
  final String empty;

  /// The title of a loading cell of a [SmartContextMenuItem.row] without its
  /// own title, instead of [loading].
  ///
  /// Shown in a [SmartContextMenuRowSize.medium] row. Defaults to
  /// `'Loading…'`.
  final String rowLoading;

  /// The title of an error cell of a [SmartContextMenuItem.row] without its
  /// own title, instead of [error].
  ///
  /// Shown in a [SmartContextMenuRowSize.medium] row. Defaults to `'Error'`.
  final String rowError;

  /// The title of a cell of a [SmartContextMenuItem.row] that retries
  /// a failed load, instead of [retry].
  ///
  /// Shown in a [SmartContextMenuRowSize.medium] row, unless the error item
  /// has its own title. The default retry button uses [rowError] and
  /// [rowRetry] for its screen reader label in both cell sizes.
  /// Defaults to `'Retry'`.
  final String rowRetry;

  /// The title of an empty cell of a [SmartContextMenuItem.row] without its
  /// own title, instead of [empty].
  ///
  /// Shown in a [SmartContextMenuRowSize.medium] row. Defaults to
  /// `'No items'`.
  final String rowEmpty;

  /// Creates the strings of the menu.
  const SmartContextMenuLabels({
    this.showMenuHint = "Show menu",
    this.menu = "Context menu",
    this.submenu = "Submenu",
    this.preview = "Preview",
    this.barrierDismissLabel = "Dismiss",
    this.destructiveHint = "Destructive action",
    this.submenuHint = "Opens submenu",
    this.back = "Back",
    this.retry = "Try again",
    this.loading = "Loading…",
    this.error = "Could not load",
    this.empty = "No items",
    this.rowLoading = "Loading…",
    this.rowError = "Error",
    this.rowRetry = "Retry",
    this.rowEmpty = "No items",
  });

  /// Creates a copy with the given translations replaced.
  SmartContextMenuLabels copyWith({
    String? showMenuHint,
    String? menu,
    String? submenu,
    String? preview,
    String? barrierDismissLabel,
    String? destructiveHint,
    String? submenuHint,
    String? back,
    String? retry,
    String? loading,
    String? error,
    String? empty,
    String? rowLoading,
    String? rowError,
    String? rowRetry,
    String? rowEmpty,
  }) {
    return SmartContextMenuLabels(
      showMenuHint: showMenuHint ?? this.showMenuHint,
      menu: menu ?? this.menu,
      submenu: submenu ?? this.submenu,
      preview: preview ?? this.preview,
      barrierDismissLabel: barrierDismissLabel ?? this.barrierDismissLabel,
      destructiveHint: destructiveHint ?? this.destructiveHint,
      submenuHint: submenuHint ?? this.submenuHint,
      back: back ?? this.back,
      retry: retry ?? this.retry,
      loading: loading ?? this.loading,
      error: error ?? this.error,
      empty: empty ?? this.empty,
      rowLoading: rowLoading ?? this.rowLoading,
      rowError: rowError ?? this.rowError,
      rowRetry: rowRetry ?? this.rowRetry,
      rowEmpty: rowEmpty ?? this.rowEmpty,
    );
  }
}
