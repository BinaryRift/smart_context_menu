import 'dart:ui' as ui show Image;

import 'package:flutter/widgets.dart';

import '../theme/smart_context_menu_theme.dart';

/// The widget the menu is attached to, in its place on the screen.
///
/// The snapshot of the preview is taken from the [RepaintBoundary] with
/// [previewKey]. While the menu is open, [child] is hidden but keeps its
/// size and state, and the snapshot flies between its place and the menu
/// with a [Hero].
final class SmartContextMenuAnchor extends StatelessWidget {
  /// The key of the [RepaintBoundary] around [child].
  final GlobalKey previewKey;

  /// The key that keeps the state of [child] when the widgets around it
  /// change.
  final GlobalKey contentKey;

  final String heroTag;

  /// Returns the snapshot of the preview.
  ///
  /// Read when the [Hero] flies too: the snapshot is set right before
  /// the menu opens, without a rebuild.
  final ValueGetter<ui.Image?> snapshot;

  /// Whether the menu is opening, open or closing.
  final bool isMenuActive;

  /// Whether the menu is open or closing.
  final bool isMenuVisible;

  /// Paint the hidden child for one frame to capture its new appearance.
  final bool refreshing;

  /// Recaptures local themes for the open route.
  final VoidCallback? onThemeChanged;

  final Widget child;

  const SmartContextMenuAnchor({
    super.key,
    required this.previewKey,
    required this.contentKey,
    required this.heroTag,
    required this.snapshot,
    required this.isMenuActive,
    required this.isMenuVisible,
    this.refreshing = false,
    this.onThemeChanged,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        _buildSourceContent(),
        if (isMenuActive)
          _ThemeObserver(onChanged: onThemeChanged, child: _buildPhantomHero())
        else
          const SizedBox.shrink(),
      ],
    );
  }

  Widget _buildSourceContent() {
    // Clip outside the boundary so toImage sees the child but the page
    // (including the glass backdrop) does not. Keep it inaccessible too.
    return ExcludeFocus(
      excluding: isMenuVisible,
      child: ExcludeSemantics(
        excluding: isMenuVisible,
        child: ClipRect(
          clipBehavior: refreshing ? Clip.hardEdge : Clip.none,
          clipper: refreshing ? const _EmptyClip() : null,
          child: RepaintBoundary(
            key: previewKey,
            child: Visibility(
              visible: !isMenuVisible || refreshing,
              maintainState: true,
              maintainAnimation: true,
              maintainSize: true,
              child: KeyedSubtree(key: contentKey, child: child),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhantomHero() {
    final image = snapshot();
    return Positioned.fill(
      child: IgnorePointer(
        child: Hero(
          tag: heroTag,
          flightShuttleBuilder: _buildFlightShuttle,
          child: isMenuVisible && image != null
              ? RawImage(image: image, fit: BoxFit.fill)
              : const DecoratedBox(
                  decoration: BoxDecoration(color: Color(0x00000000)),
                ),
        ),
      ),
    );
  }

  Widget _buildFlightShuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection flightDirection,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final image = snapshot();
    return image != null
        ? RawImage(image: image, fit: BoxFit.fill)
        : const SizedBox.shrink();
  }
}

class _EmptyClip extends CustomClipper<Rect> {
  const _EmptyClip();

  @override
  Rect getClip(Size size) => Rect.zero;

  @override
  bool shouldReclip(_EmptyClip oldClipper) => false;
}

/// Listen only while the source Hero is mounted. A closed menu should not
/// keep rebuilding when a local text, icon or application theme changes.
class _ThemeObserver extends StatefulWidget {
  final VoidCallback? onChanged;
  final Widget child;

  const _ThemeObserver({required this.onChanged, required this.child});

  @override
  State<_ThemeObserver> createState() => _ThemeObserverState();
}

class _ThemeObserverState extends State<_ThemeObserver> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.onChanged == null) return;

    SmartContextMenuTheme.of(context);
    // InheritedTheme.capture freezes the nearest provider of each type
    // without subscribing to it. Watch the same providers here.
    final root = Navigator.of(context, rootNavigator: true).context;
    final types = <Type>{};
    context.visitAncestorElements((ancestor) {
      if (ancestor == root) return false;
      if (ancestor is InheritedElement &&
          ancestor.widget is InheritedTheme &&
          types.add(ancestor.widget.runtimeType)) {
        context.dependOnInheritedElement(ancestor);
      }
      return true;
    });
    // The route may already have been pushed before this first build.
    widget.onChanged!();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
