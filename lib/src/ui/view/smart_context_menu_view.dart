import 'package:flutter/widgets.dart';

import '../../core/ui/motion/tokens/motion_curves.dart';
import '../../core/ui/motion/tokens/motion_durations.dart';
import '../../core/ui/motion/tokens/motion_timing.dart';
import '../../core/ui/motion/tokens/motion_translation.dart';
import '../../controllers/smart_context_menu_overlay_controller.dart';
import '../../domain/smart_context_menu_config.dart';
import '../../domain/smart_context_menu_item.dart';
import '../../domain/smart_context_menu_level.dart';
import '../../domain/smart_context_menu_navigator.dart';
import '../../domain/smart_context_menu_theme_data.dart';
import '../extensions/animation_ext.dart';
import '../state/smart_context_menu_glass_shader.dart';
import '../state/smart_context_menu_hover_controller.dart';
import '../state/smart_context_menu_stretch_controller.dart';
import '../widgets/smart_context_menu_level_switcher.dart';
import '../widgets/smart_context_menu_panel.dart';
import '../widgets/smart_context_menu_pointer_tracker.dart';
import 'smart_context_menu_level_view.dart';
import '../widgets/widget_size_listener.dart';

final class SmartContextMenuView extends StatefulWidget {
  final List<SmartContextMenuItem> initialItems;
  final SmartContextMenuThemeData theme;
  final ValueNotifier<double> heightNotifier;
  final ValueNotifier<Offset> previewMotionNotifier;
  final SmartContextMenuResolvedGlass? glass;
  final Animation<double> animation;

  const SmartContextMenuView({
    super.key,
    required this.initialItems,
    required this.theme,
    required this.heightNotifier,
    required this.previewMotionNotifier,
    this.glass,
    required this.animation,
  });

  @override
  State<SmartContextMenuView> createState() => _SmartContextMenuViewState();
}

final class _SmartContextMenuViewState extends State<SmartContextMenuView>
    implements SmartContextMenuNavigator {
  late final SmartContextMenuOverlayController _controller;
  late final SmartContextMenuHoverController _hoverController;
  late final SmartContextMenuStretchController _stretchController;
  final ValueNotifier<bool> _isSwiping = ValueNotifier(false);

  SmartContextMenuConfig get _config => widget.theme.config;

  @override
  void initState() {
    super.initState();
    _controller = SmartContextMenuOverlayController(
      navigator: this,
      initialItems: widget.initialItems,
      enableHaptics: _config.enableHaptics,
    )..addListener(_onControllerUpdate);
    _hoverController = SmartContextMenuHoverController();
    _stretchController = SmartContextMenuStretchController();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    _hoverController.dispose();
    _stretchController.dispose();
    _isSwiping.dispose();
    super.dispose();
  }

  @override
  Future<void> dismissWithDelay() async {
    final route = ModalRoute.of(context);
    if (!mounted || route == null) return;

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      await route.animation?.closedBy(MotionTiming.closingAction);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final glass = widget.glass;
    final backItemGlassTint = glass?.style.color;
    final levels = ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: screenHeight * _config.menuHeightFactor,
      ),
      child: SmartContextMenuPointerTracker(
        hoverController: _hoverController,
        isSwiping: _isSwiping,
        onPress: _stretchController.press,
        onDrag: _setMenuEffect,
        onRelease: _resetMenuEffect,
        child: SmartContextMenuLevelSwitcher(
          isForward: _controller.isForward,
          submenuLabel: _submenuLabel,
          enableSwipeBack: _config.enableSwipeBack,
          isSwiping: _isSwiping,
          onSwipeBack: _controller.popSubmenu,
          previous: _buildPreviousLevel(backItemGlassTint),
          child: _buildLevel(
            _controller.currentLevel,
            depth: _controller.stackLength,
            glassTint: backItemGlassTint,
          ),
        ),
      ),
    );
    // The stretch moves the surface and its shadow together with the menu.
    return WidgetSizeListener(
      onSizeChanged: _onSizeChanged,
      child: ListenableBuilder(
        listenable: _stretchController,
        builder: (context, child) => AnimatedContainer(
          duration: MotionDurations.fast,
          curve: MotionCurves.quartOut,
          transformAlignment: Alignment.center,
          transform: _stretchController.transform,
          child: AnimatedScale(
            scale: _stretchController.pressScale,
            duration: MotionDurations.fast,
            curve: MotionCurves.entrance,
            child: child,
          ),
        ),
        child: SmartContextMenuPanel(
          width: _config.menuWidth,
          animation: widget.animation,
          child: PopScope<void>(
            canPop: !_controller.currentLevel.hasBack,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _controller.popSubmenu();
            },
            child: levels,
          ),
        ),
      ),
    );
  }

  String? get _submenuLabel {
    final level = _controller.currentLevel;
    if (!level.hasBack) return null;
    final title = level.parentTitle?.trim();
    return title == null || title.isEmpty ? widget.theme.labels.submenu : title;
  }

  Widget? _buildPreviousLevel(Color? glassTint) {
    final level = _controller.previousLevel;
    if (level == null) return null;
    return _buildLevel(
      level,
      depth: _controller.stackLength - 1,
      glassTint: glassTint,
    );
  }

  // The key is the depth, so a level keeps its key when it becomes current
  // after a swipe back.
  Widget _buildLevel(
    SmartMenuLevel level, {
    required int depth,
    required Color? glassTint,
  }) {
    return SmartContextMenuLevelView(
      key: ValueKey(depth),
      level: level,
      controller: _controller,
      theme: widget.theme,
      hoverController: _hoverController,
      glassTint: glassTint,
    );
  }

  void _onControllerUpdate() => setState(() {});

  void _onSizeChanged(Size size) {
    final newHeight = size.height.roundToDouble();
    final oldHeight = widget.heightNotifier.value.roundToDouble();

    if (oldHeight != newHeight) {
      widget.heightNotifier.value = newHeight;
    }
  }

  void _setMenuEffect(Offset delta) {
    final RenderObject? renderObject = context.findRenderObject();
    if (renderObject is! RenderBox) return;

    final RenderBox? box = renderObject as RenderBox?;
    if (box == null || !box.hasSize) return;

    _stretchController.stretch(delta, box.size);
    widget.previewMotionNotifier.value = _stretchController.translation;
  }

  void _resetMenuEffect() {
    _stretchController.reset();
    widget.previewMotionNotifier.value = MotionTranslation.none.toOffset;
  }
}
