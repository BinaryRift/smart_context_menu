import 'dart:async' show FutureOr, unawaited;

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../../controllers/smart_context_menu_controller.dart';
import '../../domain/smart_context_menu_activation_mode.dart';
import '../../domain/smart_context_menu_config.dart';
import '../../domain/smart_context_menu_header_details.dart';
import '../../domain/smart_context_menu_item.dart';
import '../../domain/smart_context_menu_labels.dart';
import '../../domain/smart_context_menu_style.dart';
import '../../domain/smart_context_menu_theme_data.dart';
import '../routes/smart_context_menu_route.dart';
import '../state/smart_context_menu_anchor_glass.dart';
import '../state/smart_context_menu_preview_capture.dart';
import '../state/smart_context_menu_session.dart';
import '../theme/smart_context_menu_theme.dart';
import '../widgets/smart_context_menu_anchor.dart';
import '../widgets/smart_context_menu_press_detector.dart';

/// Shows an iOS-style context menu for [child] on long press or secondary click.
///
/// During a long press, [child] shrinks slightly. When the menu opens, [child]
/// is lifted above the dimmed screen and the menu with [items] appears
/// next to it. The preview is a snapshot of [child] taken when the menu
/// opens. Switching between light and dark themes captures the current
/// contents of [child] again. If its size changed or capture fails, the
/// previous snapshot stays in place. If the screen size changes, for
/// example when the device turns, the menu closes without an action,
/// as the system menu of iOS does.
///
/// A button inside [child] opens the menu with
/// `SmartContextMenu.of(context).open()`. To open the menu from outside
/// [child], pass a [controller]. To turn off gesture activation, set
/// [SmartContextMenuConfig.activationMode] to
/// [SmartContextMenuActivationMode.manual].
/// On web, the app can call `BrowserContextMenu.disableContextMenu()` to
/// prevent the browser's menu from appearing on a secondary click. This
/// affects the whole page, including text fields.
///
/// Wrap the app or a subtree in [SmartContextMenuTheme] to share behavior,
/// style and labels across menus.
///
/// To show your own content above the preview, for example a reactions
/// bar, pass [headerSliversBuilder].
///
/// ```dart
/// SmartContextMenu(
///   items: [
///     SmartContextMenuItem.simple(
///       title: 'Copy',
///       leading: const Icon(CupertinoIcons.doc_on_doc),
///       onTap: () => debugPrint('Copy'),
///     ),
///     SmartContextMenuItem.simple(
///       title: 'Delete',
///       leading: const Icon(CupertinoIcons.delete),
///       isDestructive: true,
///       onTap: () => debugPrint('Delete'),
///     ),
///   ],
///   child: const Text('Long press me'),
/// )
/// ```
final class SmartContextMenu extends StatefulWidget {
  /// The widget the menu is attached to.
  ///
  /// It receives the long press or secondary click and is shown as the
  /// preview above the menu.
  final Widget child;

  /// The items of the root menu.
  ///
  /// If empty, the menu does not open by gesture or via [controller].
  final List<SmartContextMenuItem> items;

  /// Behavior, dimensions and positioning of the menu.
  ///
  /// Replaces the config of the nearest [SmartContextMenuTheme] as a whole.
  /// To change a few of its settings, start from it with
  /// `SmartContextMenuTheme.of(context).config.copyWith(...)`.
  /// If null, the config of the theme is used, and without a theme
  /// `const SmartContextMenuConfig()`.
  final SmartContextMenuConfig? config;

  /// Replaces the inherited menu and panel style for this menu.
  final SmartContextMenuStyle? style;

  /// Replaces the inherited strings for this menu.
  final SmartContextMenuLabels? labels;

  /// Opens and closes the menu from code, also from outside [child].
  ///
  /// If null, the menu has its own controller. Inside [child], [of] returns
  /// either of them.
  final SmartContextMenuController? controller;

  /// Called when the preview above the open menu is tapped.
  ///
  /// The menu closes first, and it is called once the preview is back in
  /// place. Use it for the main action of [child], for example to open
  /// a message: a [Hero] in [child] then flies from its place. If null,
  /// tapping the preview does nothing.
  final FutureOr<void> Function()? onPreviewTap;

  /// The screen reader label for the snapshot when [onPreviewTap] is set.
  ///
  /// Describe the action, for example 'Open photo'. A null or blank label
  /// falls back to [SmartContextMenuLabels.preview]. Without [onPreviewTap]
  /// the snapshot is excluded from semantics.
  final String? previewSemanticLabel;

  /// Builds slivers shown above the preview while the menu is open.
  ///
  /// Use it for content tied to [child], for example a reactions bar above
  /// a message. The slivers move with the preview when it is dragged or
  /// the menu is stretched, and fade in and out with the menu, see
  /// [fadeHeaderSlivers] and [headerSliversDelay]. To line them up with the preview, animate them
  /// with the menu and close the menu, use the
  /// [SmartContextMenuHeaderDetails] passed to the builder.
  ///
  /// The slivers are direct children of the scroll view of the menu, so
  /// a [PinnedHeaderSliver] stays at the top, right below the status bar,
  /// while a tall preview and the menu scroll under it.
  ///
  /// The builder and its slivers share the menu's [DefaultTextStyle].
  /// Wrap any `InkWell` in a local `Material` inside the sliver.
  ///
  /// If null, nothing is shown above the preview.
  final SmartContextMenuHeaderBuilder? headerSliversBuilder;

  /// Whether the slivers from [headerSliversBuilder] fade in and out with
  /// the menu.
  ///
  /// Set it to false to animate them only with
  /// [SmartContextMenuHeaderDetails.animation]. Defaults to true.
  final bool fadeHeaderSlivers;

  /// How long after the menu starts opening the slivers from
  /// [headerSliversBuilder] start to appear.
  ///
  /// With the default [Duration.zero], they appear with the menu. The menu
  /// opens in 300 milliseconds, so a shorter delay starts them while the
  /// preview moves into place, and a longer one after that.
  ///
  /// If the preview and the menu do not fit on the screen and the content
  /// scrolls as the menu opens, the slivers also wait until the preview is
  /// nearly in place, and hide at once when the menu closes while the content is
  /// scrolled. The preview moves above the menu as it opens and closes, so
  /// it would cover a [PinnedHeaderSliver] over it.
  final Duration headerSliversDelay;

  /// Creates a context menu for [child].
  const SmartContextMenu({
    super.key,
    required this.child,
    required this.items,
    this.config,
    this.style,
    this.labels,
    this.controller,
    this.onPreviewTap,
    this.previewSemanticLabel,
    this.headerSliversBuilder,
    this.fadeHeaderSlivers = true,
    this.headerSliversDelay = Duration.zero,
  });

  /// The controller of the nearest [SmartContextMenu] whose [child]
  /// contains [context].
  ///
  /// It is [controller], or the menu's own controller if [controller] is
  /// null. Use it to open the menu from a button in [child]:
  ///
  /// ```dart
  /// CupertinoButton(
  ///   onPressed: () => SmartContextMenu.of(context).open(),
  ///   child: const Icon(CupertinoIcons.ellipsis_circle),
  /// )
  /// ```
  ///
  /// The items of the open menu are not inside [child], so their context
  /// does not find it. If there is no such menu, an assert fails in debug
  /// builds; see [maybeOf] for a nullable result.
  static SmartContextMenuController of(BuildContext context) {
    final controller = maybeOf(context);
    assert(
      controller != null,
      "SmartContextMenu.of() was called with a context that is not inside "
      "the child of a SmartContextMenu.",
    );
    return controller!;
  }

  /// The controller of the nearest [SmartContextMenu] whose [child]
  /// contains [context], or null if there is none.
  ///
  /// See [of].
  static SmartContextMenuController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SmartContextMenuScope>()
        ?.controller;
  }

  @override
  State<SmartContextMenu> createState() => _SmartContextMenuState();
}

final class _SmartContextMenuState extends State<SmartContextMenu> {
  final GlobalKey _persistentKey = GlobalKey();
  final _session = SmartContextMenuSession();
  final _glass = SmartContextMenuAnchorGlass();
  late final SmartContextMenuPreviewCapture _preview;
  late final String _heroTag;
  late SmartContextMenuThemeData _theme;

  /// Used when [SmartContextMenu.controller] is null.
  SmartContextMenuController? _ownController;

  SmartContextMenuController get _controller =>
      widget.controller ?? (_ownController ??= SmartContextMenuController());

  List<SmartContextMenuItem> get _items => widget.items;
  bool get _hasInternalActivation =>
      _theme.config.activationMode == SmartContextMenuActivationMode.automatic;

  @override
  void initState() {
    super.initState();
    _heroTag = "menu_hero_${identityHashCode(widget)}";
    _preview = SmartContextMenuPreviewCapture(
      session: _session,
      onChanged: () => setState(() {}),
    );
    _bindController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveTheme();
    _preview.updateTheme(context);
  }

  @override
  void didUpdateWidget(covariant SmartContextMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    _resolveTheme();
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.detach(this);
      _bindController();
      return;
    }
    _syncControllerVisibility();
  }

  @override
  void dispose() {
    final activeRoute = _session.activeRoute;
    if (activeRoute != null) {
      _dismissRouteIfNeeded(activeRoute);
    }
    _session.invalidate();
    (widget.controller ?? _ownController)?.detach(this);
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SmartContextMenuPressDetector(
      enabled: _hasInternalActivation && _items.isNotEmpty,
      labels: _theme.labels,
      isMenuActive: _session.hasActiveSession,
      onLongPress: _handleLongPress,
      onSecondaryClick: _handleSecondaryClick,
      child: SmartContextMenuAnchor(
        previewKey: _preview.boundaryKey,
        contentKey: _persistentKey,
        heroTag: _heroTag,
        snapshot: () => _session.snapshot,
        isMenuActive: _session.hasActiveSession,
        isMenuVisible: _session.isMenuVisible,
        refreshing: _preview.refreshing,
        onThemeChanged: _updateRouteThemes,
        child: _SmartContextMenuScope(
          controller: _controller,
          child: widget.child,
        ),
      ),
    );
  }

  void _resolveTheme() {
    _theme = SmartContextMenuTheme.of(context).copyWith(
      config: widget.config,
      style: widget.style,
      labels: widget.labels,
    );
    _glass.updateStyle(context, _theme.style);
  }

  void _updateRouteThemes() {
    final route = _session.activeRoute;
    final navigator = _session.activeNavigator;
    if (route == null || navigator == null || _session.isClosing) return;

    route.captureThemes(from: context, root: navigator, source: _theme);
  }

  void _bindController() {
    _controller.attach(
      owner: this,
      open: _openMenu,
      close: _closeMenu,
      isOpen: _session.isMenuVisible,
    );
  }

  void _syncControllerVisibility() {
    _controller.syncVisibility(this, _session.isMenuVisible);
  }

  Future<void> _handleLongPress() async {
    if (_theme.config.enableHaptics) {
      await HapticFeedback.lightImpact();
    }

    if (mounted) {
      await _openMenu();
    }
  }

  void _handleSecondaryClick() {
    unawaited(_openMenu());
  }

  Future<void> _openMenu() {
    if (_items.isEmpty) return Future.value();

    final sessionFuture = _session.sessionFuture;
    if (sessionFuture != null) return sessionFuture;

    final sessionId = _session.begin();
    _refreshSessionState();
    final future = _runOpenSession(sessionId);
    _session.bind(sessionId, future);
    return future;
  }

  Future<void> _runOpenSession(int sessionId) async {
    try {
      final navigator = Navigator.of(context, rootNavigator: true);
      // Capture one theme and surface for this opening, before the preview.
      final theme = _theme;
      final surface = _glass.select(context, theme.style, navigator);
      final image = await _preview.captureForOpening(context);
      if (!_session.canContinueOpening(sessionId, mounted: mounted) ||
          image == null) {
        image?.dispose();
        return;
      }
      final preview = _session.setSnapshot(image);

      final anchorRect = _preview.anchorRect;
      if (!_session.canContinueOpening(sessionId, mounted: mounted) ||
          anchorRect == Rect.zero) {
        return;
      }

      // Brightness and local themes may have changed during capture.
      if (!mounted || !navigator.mounted) return;
      final route = SmartContextMenuRoute(
        anchorRect: anchorRect,
        snapshot: preview,
        heroTag: _heroTag,
        items: widget.items,
        theme: theme,
        glass: surface.glass,
        webPage: surface.webPage,
        onPreviewTap: widget.onPreviewTap,
        previewSemanticLabel: widget.previewSemanticLabel,
        headerSliversBuilder: widget.headerSliversBuilder,
        fadeHeaderSlivers: widget.fadeHeaderSlivers,
        headerSliversDelay: widget.headerSliversDelay,
      )..captureThemes(from: context, root: navigator, source: _theme);

      _session.attachRoute(
        sessionId: sessionId,
        route: route,
        navigator: navigator,
      );
      route.pushTo(navigator);
      _scheduleRouteOpened(sessionId);

      if (_session.isClosing) {
        _dismissRouteIfNeeded(route);
      }

      await route.completed;
    } finally {
      _finishSession(sessionId);
    }
  }

  Future<void> _closeMenu() async {
    final sessionFuture = _session.sessionFuture;
    if (sessionFuture == null) return;

    if (_session.startClosing()) _refreshSessionState();

    final route = _session.activeRoute;
    if (route == null) {
      await sessionFuture;
      return;
    }

    _dismissRouteIfNeeded(route);

    await sessionFuture;
  }

  void _scheduleRouteOpened(int sessionId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_session.markOpen(sessionId)) return;
      // The theme may have changed during the initial capture.
      _preview.updateTheme(context);
      _refreshSessionState();
    });
  }

  void _finishSession(int sessionId) {
    if (_session.finishIfCurrent(sessionId)) {
      _preview.reset();
      _refreshSessionState();
    }
  }

  void _dismissRouteIfNeeded(SmartContextMenuRoute route) {
    final navigator = _session.activeNavigator ?? route.navigator;
    if (navigator == null || !route.isActive) return;

    if (route.isCurrent) {
      navigator.pop();
    } else {
      navigator.removeRoute(route);
    }
  }

  void _refreshSessionState() {
    if (mounted) setState(() {});
    _syncControllerVisibility();
  }
}

/// Gives the child of a [SmartContextMenu] the controller of the menu, see
/// [SmartContextMenu.of].
final class _SmartContextMenuScope extends InheritedWidget {
  final SmartContextMenuController controller;

  const _SmartContextMenuScope({
    required this.controller,
    required super.child,
  });

  @override
  bool updateShouldNotify(_SmartContextMenuScope oldWidget) {
    return controller != oldWidget.controller;
  }
}
