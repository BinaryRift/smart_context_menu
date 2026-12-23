import 'dart:async' show FutureOr;
import 'dart:ui' as ui show Image;
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart'
    show CupertinoDynamicColor, CupertinoTheme;
// ignore: deprecated_member_use
import 'package:flutter/material.dart' show Material, MaterialType;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import '../../core/ui/gestures/gesture_thresholds.dart';
import '../../core/ui/motion/tokens/motion_curves.dart';
import '../../core/ui/motion/tokens/motion_timing.dart';
import '../../domain/smart_context_menu_config.dart';
import '../../domain/smart_context_menu_header_details.dart';
import '../../domain/smart_context_menu_item.dart';
import '../components/fixed_extent_header_delegate.dart';
import '../components/smart_menu_reactive_physics.dart';
import '../components/smart_context_menu_scroll_controller.dart';
import '../extensions/animation_ext.dart';
import '../extensions/render_object_ext.dart';
import '../layout/smart_context_menu_horizontal_layout.dart';
import '../layout/smart_context_menu_vertical_layout.dart';
import '../state/smart_context_menu_glass_shader.dart';
import '../state/smart_context_menu_header_animation.dart';
import '../state/web_glass_backdrop.dart';
import '../widgets/smart_context_menu_background.dart';
import '../widgets/smart_context_menu_header.dart';
import '../widgets/smart_context_menu_panel.dart';
import '../widgets/smart_context_menu_preview.dart';
import '../widgets/web_glass_sliver.dart';
import 'smart_context_menu_view.dart';

final class SmartContextMenuOverlay extends StatefulWidget {
  final Animation<double> routeAnimation;
  final Rect anchorRect;
  final ui.Image? snapshot;
  final String heroTag;
  final List<SmartContextMenuItem> items;
  final SmartContextMenuConfig config;
  final SmartContextMenuResolvedGlass? glass;
  final RenderRepaintBoundary? webPage;
  final FutureOr<void> Function()? onPreviewTap;
  final SmartContextMenuHeaderBuilder? headerSliversBuilder;
  final bool fadeHeaderSlivers;
  final Duration headerSliversDelay;

  const SmartContextMenuOverlay({
    super.key,
    required this.routeAnimation,
    required this.anchorRect,
    required this.snapshot,
    required this.heroTag,
    required this.items,
    required this.config,
    this.glass,
    this.webPage,
    this.onPreviewTap,
    this.headerSliversBuilder,
    this.fadeHeaderSlivers = true,
    this.headerSliversDelay = Duration.zero,
  });

  @override
  State<SmartContextMenuOverlay> createState() =>
      _SmartContextMenuOverlayState();
}

final class _SmartContextMenuOverlayState extends State<SmartContextMenuOverlay>
    with SingleTickerProviderStateMixin {
  final _scrollController = SmartContextMenuScrollController();
  final GlobalKey _menuKey = GlobalKey();
  final GlobalKey _previewKey = GlobalKey();
  final List<GlobalKey> _headerKeys = [];
  final List<double> _headerExtents = [];
  final ValueNotifier<double> _currentMenuHeight = ValueNotifier(0.0);
  final ValueNotifier<Offset> _previewMotion = ValueNotifier(Offset.zero);

  CurvedAnimation? _webStrength;
  WebGlassBackdrop? _backdrop;
  bool _pending = false;
  Brightness? _brightness;
  SmartContextMenuResolvedGlass? _themedGlass;
  SmartContextMenuResolvedGlass? get _glass =>
      widget.webPage == null || _backdrop != null
      ? _themedGlass ?? widget.glass
      : null;

  late final CurvedAnimation _menuAnimation;
  late final SmartContextMenuHeaderAnimation _headerAnimation;

  late SmartContextMenuHorizontalLayout _horizontalLayout;
  late final SmartContextMenuVerticalLayout _verticalLayout;
  Offset? _pointerDownPos;
  bool _isScrolling = false;
  Future<void>? _closing;

  /// The size of the screen when the menu opened.
  Size? _openedScreenSize;
  double? _openedDevicePixelRatio;

  SmartContextMenuConfig get _config => widget.config;

  @override
  void initState() {
    super.initState();
    if (widget.webPage != null) {
      _pending = true;
      _webStrength = SmartContextMenuBackground.curveFor(widget.routeAnimation);
      // The first post-frame callback marks the route open. Wait for the
      // resulting paint with the anchor hidden and Hero in the overlay.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) WidgetsBinding.instance.addPostFrameCallback(_capturePage);
      });
    }
    _verticalLayout = SmartContextMenuVerticalLayout(
      anchorTop: widget.anchorRect.top,
      previewHeight: widget.anchorRect.height,
      menuGap: _config.menuGap,
      moveBackDown: _config.moveBackDown,
    );
    _menuAnimation = CurvedAnimation(
      parent: widget.routeAnimation,
      curve: MotionCurves.menuScaleIn,
      reverseCurve: MotionCurves.menuScaleOut,
    );
    _headerAnimation = SmartContextMenuHeaderAnimation(
      route: widget.routeAnimation,
      delay: widget.headerSliversDelay,
      isScrolled: () =>
          _scrollController.hasClients && _scrollController.offset > 0,
      vsync: this,
    );
    if (widget.headerSliversBuilder != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _headerAnimation.completeInitialLayout();
      });
    }
  }

  void _capturePage(Duration _) {
    if (!mounted || !_pending) return;
    if (widget.routeAnimation.status == AnimationStatus.reverse ||
        ModalRoute.of(context)?.isCurrent != true) {
      setState(() => _pending = false);
      return;
    }
    final media = MediaQuery.of(context);
    final style = _config.style;
    final backdrop = WebGlassBackdrop.capture(
      page: widget.webPage!,
      size: media.size,
      pixelRatio: 1,
      frameRate: _config.webGlassFrameRate,
      dim: CupertinoDynamicColor.resolve(style.backgroundColor, context),
      blur: style.backgroundBlur,
      strength: _webStrength!,
      onFailure: _useStandard,
    );
    setState(() {
      _pending = false;
      _backdrop = backdrop;
    });
  }

  void _useStandard() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _backdrop == null) return;
      _backdrop!.dispose();
      setState(() => _backdrop = null);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final media = MediaQuery.of(context);

    // The place of the widget and its snapshot are measured once, so they
    // are out of date after the screen turns or the window is resized:
    // the menu closes, keeping its layout, as the system menu of iOS does.
    final openedScreenSize = _openedScreenSize ??= media.size;
    _openedDevicePixelRatio ??= media.devicePixelRatio;
    if (media.size != openedScreenSize ||
        (widget.webPage != null &&
            _openedDevicePixelRatio != media.devicePixelRatio)) {
      // The page will paint at its new size before the route can close.
      // Use Standard for the exit instead of sampling an outdated backdrop.
      _pending = false;
      _backdrop?.dispose();
      _backdrop = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _close();
      });
      return;
    }

    final glass = widget.glass;
    if (glass != null) {
      // Keep the anchor's initial style. When the menu theme changes, resolve
      // the original dynamic colors and defaults for both panels together.
      final brightness = CupertinoTheme.brightnessOf(context);
      if (_brightness != null && _brightness != brightness) {
        _themedGlass = SmartContextMenuGlassShader.resolve(
          glass.program,
          _config.style.glassStyle,
          context,
        );
      }
      _brightness = brightness;
      _backdrop?.updateDim(
        CupertinoDynamicColor.resolve(_config.style.backgroundColor, context),
      );
    }

    final screenPadding = _config.screenPadding;
    _horizontalLayout = SmartContextMenuHorizontalLayout(
      anchorRect: widget.anchorRect,
      screenWidth: media.size.width,
      screenPadding: screenPadding.copyWith(
        left: screenPadding.left + media.padding.left,
        right: screenPadding.right + media.padding.right,
      ),
      menuWidth: _config.menuWidth,
    );
  }

  @override
  void dispose() {
    _backdrop?.dispose();
    _webStrength?.dispose();
    _currentMenuHeight.dispose();
    _previewMotion.dispose();
    _menuAnimation.dispose();
    _headerAnimation.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Listener(
        onPointerDown: _handlePointerDown,
        onPointerUp: _handlePointerUp,
        child: Stack(
          children: [
            Positioned.fill(
              child: SmartContextMenuBackground(
                animation: widget.routeAnimation,
                color: _config.style.backgroundColor,
                blur: _config.style.backgroundBlur,
              ),
            ),
            Positioned.fill(
              child: NotificationListener<ScrollNotification>(
                onNotification: _handleScrollNotification,
                child: SmartContextMenuPanelScope(
                  style: _config.style,
                  glass: _glass,
                  webBackdrop: _backdrop,
                  child: _buildContent(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final media = MediaQuery.of(context);
    final screenHeight = media.size.height;
    final double topSafe = media.padding.top + _config.screenPadding.top;
    final double bottomSafe =
        media.padding.bottom + _config.screenPadding.bottom;
    // Pinned header slivers pin below this space, not under the status bar.
    final double statusBarHeight = widget.headerSliversBuilder == null
        ? 0
        : media.padding.top;

    _verticalLayout.setBounds(
      screenHeight: screenHeight,
      topSafe: topSafe,
      bottomSafe: bottomSafe,
    );

    return CustomScrollView(
      controller: _scrollController,
      physics: SmartMenuReactivePhysics(
        isOverflowing: _isOverflowing,
        parent: const BouncingScrollPhysics(),
      ),
      slivers: [
        if (statusBarHeight > 0)
          SliverPersistentHeader(
            pinned: true,
            delegate: FixedExtentHeaderDelegate(
              height: statusBarHeight,
              child: const SizedBox.shrink(),
            ),
          ),

        AnimatedBuilder(
          animation: _currentMenuHeight,
          builder: (context, child) {
            if (_verticalLayout.update(_currentMenuHeight.value)) {
              _scrollToBottom();
            } else if (!_scrollController.hasClients ||
                !_scrollController.position.hasContentDimensions) {
              _scrollController.scrollToBottomOnLayout(
                extraTopPadding: _verticalLayout.topPadding - topSafe,
              );
            }

            return SliverPadding(
              padding: EdgeInsets.only(
                top: _verticalLayout.topPadding - statusBarHeight,
              ),
            );
          },
        ),

        for (final header in _buildHeader())
          _webSliver(
            widget.webPage == null
                ? header
                : SliverOpacity(opacity: _pending ? 0 : 1, sliver: header),
          ),

        _webSliver(
          SliverPersistentHeader(
            pinned: false,
            delegate: FixedExtentHeaderDelegate(
              height: widget.anchorRect.height,
              child: SmartContextMenuPreview(
                snapshot: widget.snapshot,
                size: widget.anchorRect.size,
                heroTag: widget.heroTag,
                layout: _horizontalLayout,
                motion: _previewMotion,
                snapshotKey: _previewKey,
                onTap: widget.onPreviewTap == null ? null : _onPreviewTap,
              ),
            ),
          ),
        ),

        SliverPadding(padding: EdgeInsets.only(top: _config.menuGap)),

        _webSliver(SliverToBoxAdapter(child: _buildMenu())),

        SliverPadding(padding: EdgeInsets.only(bottom: bottomSafe)),
      ],
    );
  }

  Widget _webSliver(Widget sliver) =>
      widget.webPage != null && widget.headerSliversBuilder != null
      ? WebGlassSliver(sliver: sliver)
      : sliver;

  List<Widget> _buildHeader() {
    final builder = widget.headerSliversBuilder;
    if (builder == null) return const [];

    final slivers = SmartContextMenuHeader(
      builder: builder,
      layout: _horizontalLayout,
      animation: _headerAnimation.animation,
      fade: widget.fadeHeaderSlivers,
      motion: _previewMotion,
      close: _close,
      onExtentChanged: _onHeaderExtentChanged,
      keyOf: _headerKeyOf,
    ).build(context);

    if (_headerExtents.length > slivers.length) {
      _headerExtents.length = slivers.length;
      _verticalLayout.headerExtent = _totalHeaderExtent();
    }
    return slivers;
  }

  Widget _buildMenu() {
    final glass = _glass;
    final menu = Padding(
      padding: _horizontalLayout.menuPadding,
      child: GestureDetector(
        onVerticalDragStart: (_) {},
        child: SmartContextMenuView(
          key: _menuKey,
          config: _config,
          initialItems: widget.items,
          heightNotifier: _currentMenuHeight,
          previewMotionNotifier: _previewMotion,
          glass: glass,
          opacity: widget.routeAnimation,
        ),
      ),
    );
    return Align(
      alignment: _horizontalLayout.alignment,
      child: ScaleTransition(
        alignment: Alignment.center,
        scale: _menuAnimation,
        child: widget.webPage == null
            ? menu
            : Opacity(opacity: _pending ? 0 : 1, child: menu),
      ),
    );
  }

  /// Whether [position] is on the menu, the preview or a widget in the
  /// header slivers, so a tap there does not close the menu.
  bool _isOnContent(Offset position) {
    RenderObject? find(GlobalKey key) => key.currentContext?.findRenderObject();

    final menu = find(_menuKey);
    final preview = find(_previewKey);
    final header = [for (final key in _headerKeys) ?find(key)];
    return (menu is RenderBox && menu.containsGlobal(position)) ||
        (preview is RenderBox && preview.containsGlobal(position)) ||
        header.anyHitAt(position, viewId: View.of(context).viewId);
  }

  void _handlePointerDown(PointerDownEvent event) {
    _pointerDownPos = event.position;
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (_pointerDownPos == null) return;
    if (!_config.barrierDismissible) {
      _pointerDownPos = null;
      return;
    }

    if (_isScrolling) {
      _isScrolling = false;
      return;
    }

    // Ignore tiny finger movements: treat as a tap only within tap slop.
    final double distance = (event.position - _pointerDownPos!).distance;
    _pointerDownPos = null;
    if (distance > GestureThresholds.tapSlop) return;

    if (!_isOnContent(event.position)) {
      Navigator.of(context).pop();
    }
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollUpdateNotification &&
        notification.dragDetails != null) {
      _isScrolling = true;
    }
    return false;
  }

  /// Aligns the menu during layout when the preview is flying to its slot.
  ///
  /// While the menu opens, the header slivers wait for the preview,
  /// so it does not fly over a pinned sliver.
  void _scrollToBottom() {
    final isOpening = widget.routeAnimation.status == AnimationStatus.forward;
    if (isOpening) _scrollController.scrollToBottomOnLayout();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _headerAnimation.waitForPreview();
      // A height notification can arrive when the viewport already has the
      // right extent and does not need another layout.
      if (_scrollController.hasClients) {
        final max = _scrollController.position.maxScrollExtent;
        if (!isOpening || _scrollController.takePendingScrollToBottom(max)) {
          _scrollController.jumpTo(max);
        }
      }
    });
  }

  bool _isOverflowing() =>
      _verticalLayout.isOverflowing(_currentMenuHeight.value);

  GlobalKey _headerKeyOf(int index) {
    while (_headerKeys.length <= index) {
      _headerKeys.add(GlobalKey());
    }
    return _headerKeys[index];
  }

  void _onHeaderExtentChanged(int index, double extent) {
    while (_headerExtents.length <= index) {
      _headerExtents.add(0);
    }
    _headerExtents[index] = extent;

    final total = _totalHeaderExtent();
    if (total != _verticalLayout.headerExtent) {
      setState(() => _verticalLayout.headerExtent = total);
    }
  }

  double _totalHeaderExtent() {
    return _headerExtents
        .fold(0.0, (sum, extent) => sum + extent)
        .roundToDouble();
  }

  /// Closes the menu and calls [SmartContextMenuOverlay.onPreviewTap] once
  /// it has closed and the preview is back in place.
  ///
  /// It often opens the widget, so a [Hero] in the widget flies from its
  /// place only after the preview has landed there.
  Future<void> _onPreviewTap() async {
    if (_closing != null) return;
    if (_config.enableHaptics) HapticFeedback.lightImpact();

    await _close(actionAt: 1);
    await widget.onPreviewTap?.call();
  }

  /// Closes the menu once and completes [actionAt] through the closing,
  /// three quarters by default.
  ///
  /// Does nothing if the menu is already closing, so it never pops
  /// the route below the menu.
  Future<void> _close({double actionAt = MotionTiming.closingAction}) {
    return _closing ??= () async {
      final route = ModalRoute.of(context);
      if (route == null || !route.isCurrent) return;

      Navigator.of(context).pop();
      await widget.routeAnimation.closedBy(actionAt);
    }();
  }
}
