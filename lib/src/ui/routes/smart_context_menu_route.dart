import 'dart:async' show FutureOr;
import 'dart:ui' as ui show Image;
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/widgets.dart'
    show
        CapturedThemes,
        InheritedTheme,
        ModalBarrier,
        Semantics,
        WidgetsBinding,
        PageRoute,
        NavigatorState,
        Rect,
        Widget,
        Color,
        BuildContext,
        Animation,
        TransitionRoute;

import '../../core/ui/motion/tokens/motion_durations.dart';
import '../../domain/smart_context_menu_header_details.dart';
import '../../domain/smart_context_menu_item.dart';
import '../../domain/smart_context_menu_theme_data.dart';
import '../state/smart_context_menu_glass_shader.dart';
import '../theme/smart_context_menu_theme.dart';
import '../view/smart_context_menu_overlay.dart';

final class SmartContextMenuRoute extends PageRoute<void> {
  final Rect anchorRect;
  final ValueListenable<ui.Image?> snapshot;
  final String heroTag;
  final List<SmartContextMenuItem> items;
  SmartContextMenuThemeData _theme;
  CapturedThemes? _capturedThemes;
  final SmartContextMenuResolvedGlass? glass;
  final RenderRepaintBoundary? webPage;
  final FutureOr<void> Function()? onPreviewTap;
  final String? previewSemanticLabel;
  final SmartContextMenuHeaderBuilder? headerSliversBuilder;
  final bool fadeHeaderSlivers;
  final Duration headerSliversDelay;

  SmartContextMenuRoute({
    required this.anchorRect,
    required this.snapshot,
    required this.heroTag,
    required this.items,
    required SmartContextMenuThemeData theme,
    this.glass,
    this.webPage,
    this.onPreviewTap,
    this.previewSemanticLabel,
    this.headerSliversBuilder,
    this.fadeHeaderSlivers = true,
    this.headerSliversDelay = Duration.zero,
  }) : _theme = theme;

  @override
  bool get opaque => false;

  @override
  bool get barrierDismissible => _theme.config.barrierDismissible;

  @override
  String get barrierLabel => _theme.labels.barrierDismissLabel;

  @override
  Color? get barrierColor => const Color(0x00000000);

  // The default barrier calls maybePop, which would only leave the
  // current submenu. Dismissing the barrier closes the entire menu.
  @override
  Widget buildModalBarrier() => ModalBarrier(
    dismissible: barrierDismissible,
    semanticsLabel: barrierLabel,
    barrierSemanticsDismissible: semanticsDismissible,
    onDismiss: () {
      if (isCurrent) navigator?.pop();
    },
  );

  @override
  Duration get transitionDuration => MotionDurations.standard;

  @override
  Duration get reverseTransitionDuration => MotionDurations.fast;

  @override
  bool get maintainState => true;

  /// The page below stays in place while the menu is open.
  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) => false;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final page = SmartContextMenuTheme.fromData(
      data: _theme,
      child: SmartContextMenuOverlay(
        routeAnimation: animation,
        anchorRect: anchorRect,
        heroTag: heroTag,
        items: items,
        theme: _theme,
        glass: glass,
        webPage: webPage,
        snapshot: snapshot,
        onPreviewTap: onPreviewTap,
        previewSemanticLabel: previewSemanticLabel,
        headerSliversBuilder: headerSliversBuilder,
        fadeHeaderSlivers: fadeHeaderSlivers,
        headerSliversDelay: headerSliversDelay,
      ),
    );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: _theme.labels.menu,
      child: _capturedThemes?.wrap(page) ?? page,
    );
  }

  /// Keep the route and its current menu level when the source theme changes.
  void captureThemes({
    required BuildContext from,
    required NavigatorState root,
    required SmartContextMenuThemeData source,
  }) {
    _capturedThemes = InheritedTheme.capture(from: from, to: root.context);
    _theme = source.copyWith(
      config: _theme.config,
      style: _theme.style,
      labels: _theme.labels,
    );
    // Before the first build the page will already use the latest capture.
    // Later the overlay must be rebuilt outside the source's build pass.
    if (subtreeContext == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isActive) changedExternalState();
    });
  }

  /// A navigator that rejects the push before taking ownership won't
  /// dispose the route.
  void pushTo(NavigatorState target) {
    try {
      target.push(this);
    } catch (_) {
      if (navigator == null) dispose();
      rethrow;
    }
  }
}
