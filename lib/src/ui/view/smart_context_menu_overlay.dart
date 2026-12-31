import 'dart:async' show FutureOr;
import 'dart:ui' as ui show Image;
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import '../../core/ui/motion/tokens/motion_curves.dart';
import '../../core/ui/motion/tokens/motion_timing.dart';
import '../../domain/smart_context_menu_config.dart';
import '../../domain/smart_context_menu_header_details.dart';
import '../../domain/smart_context_menu_item.dart';
import '../../domain/smart_context_menu_theme_data.dart';
import '../components/fixed_extent_header_delegate.dart';
import '../components/smart_menu_reactive_physics.dart';
import '../components/smart_context_menu_scroll_controller.dart';
import '../extensions/animation_ext.dart';
import '../layout/smart_context_menu_horizontal_layout.dart';
import '../layout/smart_context_menu_vertical_layout.dart';
import '../state/smart_context_menu_barrier.dart';
import '../state/smart_context_menu_glass_shader.dart';
import '../state/smart_context_menu_header_animation.dart';
import '../state/smart_context_menu_overlay_glass.dart';
import '../theme/smart_context_menu_text_style.dart';
import '../widgets/smart_context_menu_background.dart';
import '../widgets/smart_context_menu_content.dart';
import '../widgets/smart_context_menu_header.dart';
import '../widgets/smart_context_menu_panel.dart';
import '../widgets/smart_context_menu_preview.dart';
import '../widgets/web_glass_sliver.dart';
import 'smart_context_menu_view.dart';

final class SmartContextMenuOverlay extends StatefulWidget {
  final Animation<double> routeAnimation;
  final Rect anchorRect;
  final ValueListenable<ui.Image?> snapshot;
  final String heroTag;
  final List<SmartContextMenuItem> items;
  final SmartContextMenuThemeData theme;
  final SmartContextMenuResolvedGlass? glass;
  final RenderRepaintBoundary? webPage;
  final FutureOr<void> Function()? onPreviewTap;
  final String? previewSemanticLabel;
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
    required this.theme,
    this.glass,
    this.webPage,
    this.onPreviewTap,
    this.previewSemanticLabel,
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
  final _barrier = SmartContextMenuBarrier();
  late final SmartContextMenuOverlayGlass _glass;
  final _scrollController = SmartContextMenuScrollController();
  final ValueNotifier<double> _currentMenuHeight = ValueNotifier(0.0);
  final ValueNotifier<Offset> _previewMotion = ValueNotifier(Offset.zero);

  late final CurvedAnimation _menuAnimation;
  late final SmartContextMenuHeaderAnimation _headerAnimation;

  late SmartContextMenuHorizontalLayout _horizontalLayout;
  late final SmartContextMenuVerticalLayout _verticalLayout;
  Future<void>? _closing;

  /// The size of the screen when the menu opened.
  Size? _openedScreenSize;
  double? _openedDevicePixelRatio;

  SmartContextMenuConfig get _config => widget.theme.config;

  @override
  void initState() {
    super.initState();
    _glass = SmartContextMenuOverlayGlass(
      theme: widget.theme,
      glass: widget.glass,
      onChanged: () => setState(() {}),
    );
    final page = widget.webPage;
    if (page != null) {
      _glass.captureAfterOpening(context, page, widget.routeAnimation);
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
      _glass.releaseBackdrop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _close();
      });
      return;
    }

    _glass.updateTheme(context);
    final screenPadding = _config.screenPadding;
    _horizontalLayout = SmartContextMenuHorizontalLayout(
      anchorRect: widget.anchorRect,
      screenWidth: media.size.width,
      screenPadding: screenPadding.copyWith(
        left: screenPadding.left + media.padding.left,
        right: screenPadding.right + media.padding.right,
      ),
      menuWidth: _config.menuWidth,
      menuAlignment: _config.menuAlignment,
    );
  }

  @override
  void dispose() {
    _glass.dispose();
    _currentMenuHeight.dispose();
    _previewMotion.dispose();
    _menuAnimation.dispose();
    _headerAnimation.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle(
      style: menuTextStyle(context),
      child: Listener(
        onPointerDown: _barrier.handlePointerDown,
        onPointerUp: (event) {
          if (_barrier.shouldDismiss(
            context,
            event,
            dismissible: _config.barrierDismissible,
          )) {
            Navigator.of(context).pop();
          }
        },
        child: Stack(
          children: [
            Positioned.fill(
              child: SmartContextMenuBackground(
                animation: widget.routeAnimation,
                color: widget.theme.style.backgroundColor,
                blur: widget.theme.style.backgroundBlur,
              ),
            ),
            Positioned.fill(
              child: NotificationListener<ScrollNotification>(
                onNotification: _barrier.handleScrollNotification,
                child: SmartContextMenuPanelScope(
                  style: widget.theme.style,
                  glass: _glass.resolved,
                  webBackdrop: _glass.backdrop,
                  child: Builder(builder: _buildContent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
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

    final headers = _buildHeader(context);
    final previewLabel = widget.previewSemanticLabel?.trim();
    final body = <Widget>[
      _webSliver(
        // A persistent header is grouped outside the scrollable semantics,
        // which would put the preview after the menu in traversal order.
        SliverToBoxAdapter(
          child: SizedBox(
            height: widget.anchorRect.height,
            child: SmartContextMenuPreview(
              snapshot: widget.snapshot,
              size: widget.anchorRect.size,
              heroTag: widget.heroTag,
              layout: _horizontalLayout,
              motion: _previewMotion,
              snapshotKey: _barrier.previewKey,
              onTap: widget.onPreviewTap == null ? null : _onPreviewTap,
              semanticLabel: previewLabel == null || previewLabel.isEmpty
                  ? widget.theme.labels.preview
                  : previewLabel,
            ),
          ),
        ),
      ),

      SliverPadding(padding: EdgeInsets.only(top: _config.menuGap)),

      _webSliver(SliverToBoxAdapter(child: _buildMenu())),
    ];
    final content = <Widget>[
      for (final header in headers)
        _webSliver(
          widget.webPage == null
              ? header
              : SliverOpacity(opacity: _glass.pending ? 0 : 1, sliver: header),
        ),

      if (widget.glass == null)
        ...body
      else
        SmartContextMenuGlassBody(slivers: body),
      SliverPadding(padding: EdgeInsets.only(bottom: bottomSafe)),
    ];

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

            if (widget.headerSliversBuilder == null) {
              return SliverPadding(
                padding: EdgeInsets.only(top: _verticalLayout.topPadding),
              );
            }
            return SmartContextMenuContent(
              headerCount: headers.length,
              initialTop: _verticalLayout.topPadding - statusBarHeight,
              slivers: content,
              topPadding: (extent) =>
                  _headerPadding(extent, topSafe, statusBarHeight),
            );
          },
        ),
        if (widget.headerSliversBuilder == null) ...content,
      ],
    );
  }

  double _headerPadding(double extent, double topSafe, double statusBarHeight) {
    if (extent != _verticalLayout.headerExtent) {
      final previousTop = _verticalLayout.previewTop;
      _verticalLayout.headerExtent = extent;
      _verticalLayout.update(_currentMenuHeight.value);
      if (_scrollController.position.hasContentDimensions) {
        _scrollController.headerResizedOnLayout(
          _verticalLayout.previewTop - previousTop,
        );
      } else {
        _scrollController.scrollToBottomOnLayout(
          extraTopPadding: _verticalLayout.topPadding - topSafe,
        );
      }
    }
    return _verticalLayout.topPadding - statusBarHeight;
  }

  Widget _webSliver(Widget sliver) =>
      widget.webPage == null ? sliver : WebGlassSliver(sliver: sliver);

  List<Widget> _buildHeader(BuildContext context) {
    final builder = widget.headerSliversBuilder;
    if (builder == null) return const [];

    return SmartContextMenuHeader(
      builder: builder,
      layout: _horizontalLayout,
      animation: _headerAnimation.animation,
      fade: widget.fadeHeaderSlivers,
      motion: _previewMotion,
      close: _close,
      keyOf: _barrier.headerKeyOf,
    ).build(context);
  }

  Widget _buildMenu() {
    final menu = Padding(
      padding: _horizontalLayout.menuPadding,
      child: GestureDetector(
        excludeFromSemantics: true,
        onVerticalDragStart: (_) {},
        child: SmartContextMenuView(
          key: _barrier.menuKey,
          theme: widget.theme,
          initialItems: widget.items,
          heightNotifier: _currentMenuHeight,
          previewMotionNotifier: _previewMotion,
          glass: _glass.resolved,
          animation: widget.routeAnimation,
        ),
      ),
    );
    return Align(
      alignment: _horizontalLayout.menuAlignment,
      child: ScaleTransition(
        alignment: Alignment.center,
        scale: _menuAnimation,
        child: widget.webPage == null
            ? menu
            : Opacity(opacity: _glass.pending ? 0 : 1, child: menu),
      ),
    );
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
