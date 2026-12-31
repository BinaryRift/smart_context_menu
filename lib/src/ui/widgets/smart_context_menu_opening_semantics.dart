import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../domain/smart_context_menu_labels.dart';

/// Adds the menu's long press while keeping the child's tap and tap hint.
final class SmartContextMenuOpeningSemantics
    extends SingleChildRenderObjectWidget {
  final SmartContextMenuLabels labels;
  final VoidCallback? onLongPress;

  const SmartContextMenuOpeningSemantics({
    super.key,
    required this.labels,
    required this.onLongPress,
    required super.child,
  });

  _OpeningAction? _action(BuildContext context) {
    final open = onLongPress;
    if (open == null) return null;
    return (
      open: open,
      hint: labels.showMenuHint,
      fallbackLabel: labels.menu,
      direction: Directionality.of(context),
    );
  }

  @override
  RenderSmartContextMenuOpeningSemantics createRenderObject(
    BuildContext context,
  ) => RenderSmartContextMenuOpeningSemantics._(_action(context));

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSmartContextMenuOpeningSemantics renderObject,
  ) {
    renderObject._updateAction(_action(context));
  }
}

typedef _OpeningAction = ({
  VoidCallback open,
  String hint,
  String fallbackLabel,
  TextDirection direction,
});

final class RenderSmartContextMenuOpeningSemantics extends RenderProxyBox {
  _OpeningAction? _action;

  RenderSmartContextMenuOpeningSemantics._(this._action);

  void _updateAction(_OpeningAction? value) {
    if (_action == value) return;
    _action = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.isSemanticBoundary = true;
    final action = _action;
    if (action != null) config.onLongPress = action.open;
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    final action = _action;
    if (action == null) {
      return super.assembleSemanticsNode(node, config, children);
    }

    // Flutter merges hint overrides as a pair. Setting the long press hint
    // before the merge would discard the child's tap hint.
    final merged = config.copy();
    if (action.hint.trim().isNotEmpty) {
      merged.hintOverrides = SemanticsHintOverrides(
        onTapHint: config.hintOverrides?.onTapHint,
        onLongPressHint: action.hint,
      );
    }
    // A child with its own semantic boundary keeps its label on a separate node.
    if (config.label.isEmpty && config.value.isEmpty) {
      merged.textDirection ??= action.direction;
      merged.label = action.fallbackLabel;
    }
    super.assembleSemanticsNode(node, merged, children);
  }
}
