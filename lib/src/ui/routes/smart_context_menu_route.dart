import 'dart:async' show FutureOr;
import 'dart:ui' as ui show Image;
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/widgets.dart'
    show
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
import '../view/smart_context_menu_overlay.dart';

final class SmartContextMenuRoute extends PageRoute<void> {
  final Rect anchorRect;
  final ValueListenable<ui.Image?> snapshot;
  final String heroTag;
  final List<SmartContextMenuItem> items;
  final SmartContextMenuThemeData theme;
  final SmartContextMenuResolvedGlass? glass;
  final RenderRepaintBoundary? webPage;
  final FutureOr<void> Function()? onPreviewTap;
  final SmartContextMenuHeaderBuilder? headerSliversBuilder;
  final bool fadeHeaderSlivers;
  final Duration headerSliversDelay;

  @override
  final String? barrierLabel;

  SmartContextMenuRoute({
    required this.anchorRect,
    required this.snapshot,
    required this.heroTag,
    required this.items,
    required this.theme,
    this.glass,
    this.webPage,
    this.onPreviewTap,
    this.headerSliversBuilder,
    this.fadeHeaderSlivers = true,
    this.headerSliversDelay = Duration.zero,
    this.barrierLabel,
  });

  @override
  bool get opaque => false;

  @override
  bool get barrierDismissible => theme.config.barrierDismissible;

  @override
  Color? get barrierColor => const Color(0x00000000);

  @override
  Duration get transitionDuration => MotionDurations.standard;

  @override
  Duration get reverseTransitionDuration => MotionDurations.fast;

  @override
  bool get maintainState => true;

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

  /// The page below stays in place while the menu is open.
  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) => false;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return SmartContextMenuOverlay(
      routeAnimation: animation,
      anchorRect: anchorRect,
      heroTag: heroTag,
      items: items,
      theme: theme,
      glass: glass,
      webPage: webPage,
      snapshot: snapshot,
      onPreviewTap: onPreviewTap,
      headerSliversBuilder: headerSliversBuilder,
      fadeHeaderSlivers: fadeHeaderSlivers,
      headerSliversDelay: headerSliversDelay,
    );
  }
}
