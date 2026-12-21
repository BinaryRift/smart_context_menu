import 'dart:async' show FutureOr, unawaited;
import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show HapticFeedback;

import '../../controllers/smart_context_menu_controller.dart';
import '../../domain/smart_context_menu_activation_mode.dart';
import '../../domain/smart_context_menu_config.dart';
import '../../domain/smart_context_menu_header_details.dart';
import '../../domain/smart_context_menu_item.dart';
import '../../domain/smart_context_menu_surface.dart';
import '../routes/smart_context_menu_route.dart';
import '../state/smart_context_menu_glass_shader.dart';
import '../state/smart_context_menu_session.dart';
import '../state/web_glass_backdrop.dart';
import '../theme/smart_context_menu_theme.dart';
import '../widgets/smart_context_menu_anchor.dart';
import '../widgets/smart_context_menu_press_detector.dart';

/// Shows an iOS-style context menu for [child] on long press or secondary click.
///
/// During a long press, [child] shrinks slightly. When the menu opens, [child]
/// is lifted above the dimmed screen and the menu with [items] appears
/// next to it. The preview is a snapshot of [child] taken at the moment
/// of opening, so it does not update while the menu is open. If the screen
/// size changes, for example when the device turns, the menu closes without
/// an action, as the system menu of iOS does.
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
/// To set the config of all menus in the app or in a part of the tree, wrap
/// it with a [SmartContextMenuTheme].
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

  /// The behavior and appearance of the menu.
  ///
  /// Replaces the config of the nearest [SmartContextMenuTheme] as a whole.
  /// To change a few of its settings, start from it with
  /// `SmartContextMenuTheme.of(context).copyWith(...)`.
  /// If null, the config of the theme is used, and without a theme
  /// `const SmartContextMenuConfig()`.
  final SmartContextMenuConfig? config;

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
    this.controller,
    this.onPreviewTap,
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
  static final _webExperiment =
      kIsWeb &&
      const bool.fromEnvironment('SCM_WEB_GLASS') &&
      !ui.ImageFilter.isShaderFilterSupported;
  static final _glassShader = _webExperiment
      ? SmartContextMenuGlassShader(isSupported: () => true)
      : SmartContextMenuGlassShader.shared;

  final GlobalKey _previewKey = GlobalKey();
  final GlobalKey _persistentKey = GlobalKey();
  late final String _heroTag;

  late final SmartContextMenuSession _session;
  late SmartContextMenuConfig _config;
  bool _canPreloadGlass = false;

  /// Used when [SmartContextMenu.controller] is null.
  SmartContextMenuController? _ownController;

  SmartContextMenuController get _controller =>
      widget.controller ?? (_ownController ??= SmartContextMenuController());

  List<SmartContextMenuItem> get _items => widget.items;
  bool get _hasInternalActivation =>
      _config.activationMode == SmartContextMenuActivationMode.longPress;

  @override
  void initState() {
    super.initState();
    _heroTag = "menu_hero_${identityHashCode(widget)}";
    _session = SmartContextMenuSession();
    _bindController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveConfig();
  }

  @override
  void didUpdateWidget(covariant SmartContextMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    _resolveConfig();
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
      isMenuActive: _session.hasActiveSession,
      onLongPress: _handleLongPress,
      onSecondaryClick: _handleSecondaryClick,
      child: SmartContextMenuAnchor(
        previewKey: _previewKey,
        contentKey: _persistentKey,
        heroTag: _heroTag,
        snapshot: () => _session.snapshot,
        isMenuActive: _session.hasActiveSession,
        isMenuVisible: _session.isMenuVisible,
        child: _SmartContextMenuScope(
          controller: _controller,
          child: widget.child,
        ),
      ),
    );
  }

  void _resolveConfig() {
    _config = widget.config ?? SmartContextMenuTheme.of(context);
    final canPreloadGlass =
        _config.style.surface == SmartContextMenuSurface.glass &&
        !(MediaQuery.maybeHighContrastOf(context) ?? false);
    if (canPreloadGlass && !_canPreloadGlass) {
      unawaited(_glassShader.prepare());
    }
    _canPreloadGlass = canPreloadGlass;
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
    if (_config.enableHaptics) {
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
      // Capture one config and surface for this opening, before the preview.
      final config = _config;
      final glass = _glassShader.select(
        config.style,
        context,
        highContrast: MediaQuery.maybeHighContrastOf(context) ?? false,
      );
      // An app without Cupertino localizations, such as a bare WidgetsApp,
      // gets the English label.
      final localizations =
          Localizations.of<CupertinoLocalizations>(
            context,
            CupertinoLocalizations,
          ) ??
          const DefaultCupertinoLocalizations();
      final barrierLabel = localizations.modalBarrierDismissLabel;

      // Overlapping headers need their own composition in the next experiment.
      final page =
          _webExperiment && glass != null && widget.headerSliversBuilder == null
          ? webGlassPage(context, navigator)
          : null;
      final image = await _captureSnapshot();
      if (!_session.canContinueOpening(sessionId, mounted: mounted) ||
          image == null) {
        image?.dispose();
        return;
      }
      _session.setSnapshot(image);

      final anchorRect = _calculateAnchorRect();
      if (!_session.canContinueOpening(sessionId, mounted: mounted) ||
          anchorRect == Rect.zero) {
        return;
      }

      final route = SmartContextMenuRoute(
        anchorRect: anchorRect,
        snapshot: _session.snapshot,
        heroTag: _heroTag,
        items: widget.items,
        config: config,
        glass: _webExperiment && page == null ? null : glass,
        webPage: page,
        onPreviewTap: widget.onPreviewTap,
        headerSliversBuilder: widget.headerSliversBuilder,
        fadeHeaderSlivers: widget.fadeHeaderSlivers,
        headerSliversDelay: widget.headerSliversDelay,
        barrierLabel: barrierLabel,
      );

      _session.attachRoute(
        sessionId: sessionId,
        route: route,
        navigator: navigator,
      );
      navigator.push(route);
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

  Future<ui.Image?> _captureSnapshot() async {
    final boundary =
        _previewKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) return null;

    return await boundary.toImage(
      pixelRatio: MediaQuery.of(context).devicePixelRatio,
    );
  }

  Rect _calculateAnchorRect() {
    final contextRef = _previewKey.currentContext;
    if (contextRef == null || !contextRef.mounted) return Rect.zero;

    final box = contextRef.findRenderObject() as RenderBox;
    final offset = box.localToGlobal(Offset.zero);
    return offset & box.size;
  }

  void _scheduleRouteOpened(int sessionId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_session.markOpen(sessionId)) _refreshSessionState();
    });
  }

  void _finishSession(int sessionId) {
    if (_session.finishIfCurrent(sessionId)) _refreshSessionState();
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
