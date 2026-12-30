import 'package:flutter/widgets.dart';

import '../../../core/ui/motion/tokens/motion_durations.dart';
import '../../../core/ui/motion/transitions/tricky_transition.dart';

/// Switches a menu row or its content. Outgoing children still paint, but
/// only the current child contributes labels and actions to the item.
final class SmartContextMenuItemSwitcher extends StatelessWidget {
  final Widget child;
  final Duration duration;
  final Alignment alignment;

  const SmartContextMenuItemSwitcher({
    super.key,
    required this.child,
    this.duration = MotionDurations.fast,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      transitionBuilder: _transition,
      layoutBuilder: _layout,
      child: child,
    );
  }

  // Keep the transition builder stable and the same keyed wrapper as a
  // child leaves. Remounting a paging trigger would request another page.
  static Widget _transition(Widget child, Animation<double> animation) {
    return TrickyTransition(animation: animation, child: child);
  }

  Widget _layout(Widget? current, List<Widget> previous) {
    return Stack(
      alignment: alignment,
      children: [
        for (final child in previous)
          ExcludeSemantics(key: child.key, child: child),
        if (current != null)
          ExcludeSemantics(key: current.key, excluding: false, child: current),
      ],
    );
  }
}
