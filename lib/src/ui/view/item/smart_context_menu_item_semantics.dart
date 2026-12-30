import 'package:flutter/widgets.dart';

import '../../../domain/smart_context_menu_item.dart';
import '../../../domain/smart_context_menu_labels.dart';

/// Keeps each action or cell separate and lets its content supply the label.
/// An item without an action can still contain controls of its own.
final class SmartContextMenuItemSemantics extends StatelessWidget {
  final SmartContextMenuItem item;
  final SmartContextMenuLabels labels;
  final bool isCell;

  /// Null when the item has no action.
  final bool? enabled;

  final VoidCallback onTap;
  final Widget child;

  const SmartContextMenuItemSemantics({
    super.key,
    required this.item,
    required this.labels,
    required this.isCell,
    required this.enabled,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isButton = enabled != null;
    return Semantics(
      container: true,
      button: isButton,
      enabled: enabled,
      liveRegion:
          item is SmartContextMenuLoadingItem ||
          item is SmartContextMenuErrorItem,
      hint: isButton ? _hint : null,
      onTap: enabled == true ? onTap : null,
      onDismiss: isButton || item is SmartContextMenuStatusItem
          ? () => _dismissLevel(context)
          : null,
      child: child,
    );
  }

  // Use the same path as system Back, including the menu's PopScope.
  void _dismissLevel(BuildContext context) {
    if (ModalRoute.isCurrentOf(context) == true) {
      Navigator.of(context).maybePop();
    }
  }

  String? get _hint {
    final item = this.item;
    if (item is SmartContextMenuErrorItem) {
      final retry = isCell ? labels.rowRetry : labels.retry;
      if (item.child != null) return retry;
      return item.title == null || item.title == retry ? null : retry;
    }
    if (item is! SmartContextMenuContentItem) return null;
    if (item is SmartContextMenuSimpleItem) {
      return item.isDestructive ? labels.destructiveHint : null;
    }
    if (!item.isDestructive) return labels.submenuHint;
    return [
      labels.destructiveHint,
      labels.submenuHint,
    ].where((hint) => hint.isNotEmpty).join('\n');
  }
}
