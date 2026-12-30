import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter/widgets.dart';

import '../../../domain/smart_context_menu_item.dart';
import '../../../domain/smart_context_menu_row_size.dart';
import '../../../domain/smart_context_menu_theme_data.dart';
import '../../extensions/render_object_ext.dart';
import '../../state/smart_context_menu_hover_controller.dart';
import '../../state/smart_context_menu_item_highlight.dart';
import '../../theme/smart_context_menu_colors.dart';
import 'smart_context_menu_item_frame.dart';
import 'smart_context_menu_item_semantics.dart';

/// Resolves async and listenable items and routes taps to the current action.
final class SmartContextMenuItemView extends StatefulWidget {
  final SmartContextMenuItem item;
  final SmartContextMenuThemeData theme;
  final SmartContextMenuAsyncResult? cachedItem;
  final void Function(SmartContextMenuAsyncResult item)? onLoaded;
  final VoidCallback? onRetry;
  final ValueChanged<SmartContextMenuItem>? onTap;
  final SmartContextMenuHoverController? hoverController;

  /// The size of the cell if the item is shown in a row, or null in a list.
  final SmartContextMenuRowSize? rowSize;

  const SmartContextMenuItemView({
    super.key,
    required this.item,
    required this.theme,
    this.onTap,
    this.hoverController,
    this.rowSize,
  }) : cachedItem = null,
       onLoaded = null,
       onRetry = null;

  const SmartContextMenuItemView.async({
    super.key,
    required this.item,
    required this.theme,
    this.onTap,
    required this.onLoaded,
    this.cachedItem,
    this.hoverController,
    this.rowSize,
  }) : onRetry = null;

  const SmartContextMenuItemView.error({
    super.key,
    required this.item,
    required this.theme,
    required this.onRetry,
    this.hoverController,
    this.rowSize,
  }) : onTap = null,
       cachedItem = null,
       onLoaded = null;

  @override
  State<SmartContextMenuItemView> createState() =>
      _SmartContextMenuItemViewState();
}

final class _SmartContextMenuItemViewState
    extends State<SmartContextMenuItemView> {
  late final _highlight = SmartContextMenuItemHighlight(
    itemKey: widget.key,
    canTap: () => _actionEnabled == true,
    onChanged: () => setState(() {}),
    onPress: _generateFeedback,
    onTap: _handleTap,
  );

  SmartContextMenuAsyncResult? _resolvedItem;
  bool _loadFailed = false;

  SmartContextMenuItem get _item => _resolvedItem ?? widget.item;
  bool get _retries => _loadFailed || widget.onRetry != null;

  /// Null for passive content, false for a disabled button. The menu passes
  /// its tap handler to every item, including those with no action.
  bool? get _actionEnabled {
    if (_retries) return true;
    return switch (_item) {
      SmartContextMenuSimpleItem(onTap: null, closeOnTap: false) => null,
      SmartContextMenuContentItem(:final isDisabled) => !isDisabled,
      _ => null,
    };
  }

  static Listenable? _listenableOf(SmartContextMenuItem item) => switch (item) {
    SmartContextMenuListenableItem(:final listenable) => listenable,
    _ => null,
  };

  @override
  void initState() {
    super.initState();

    switch (widget.item) {
      case SmartContextMenuAsyncItem item:
        if (widget.cachedItem case final cachedItem?) {
          _resolvedItem = cachedItem;
        } else {
          _loadAsyncData(item);
        }
      case SmartContextMenuListenableItem item:
        item.listenable.addListener(_onListenableChanged);
        _buildListenableItem(item);
      default:
    }
    _highlight.attach(widget.hoverController);
  }

  @override
  void didUpdateWidget(SmartContextMenuItemView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _highlight.attach(widget.hoverController);
    final listenable = _listenableOf(widget.item);
    final oldListenable = _listenableOf(oldWidget.item);
    if (listenable != oldListenable) {
      oldListenable?.removeListener(_onListenableChanged);
      listenable?.addListener(_onListenableChanged);
    }
    if (widget.item case SmartContextMenuListenableItem item) {
      _buildListenableItem(item);
    }
  }

  @override
  void dispose() {
    _highlight.dispose();
    _listenableOf(widget.item)?.removeListener(_onListenableChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Separators have no MetaData, so drag-to-select skips them.
    if (_item case SmartContextMenuSeparatorItem item) {
      return _buildSeparator(item);
    }
    final content = SmartContextMenuItemSemantics(
      item: _item,
      labels: widget.theme.labels,
      isCell: widget.rowSize != null,
      enabled: _actionEnabled,
      onTap: _handleTap,
      child: SmartContextMenuItemFrame(
        itemKey: widget.key,
        item: _item,
        theme: widget.theme,
        rowSize: widget.rowSize,
        isPressed: _highlight.isPressed,
        isHovered: _highlight.isHovered,
        retries: _retries,
        loadingPadding: switch (widget.item) {
          SmartContextMenuAsyncItem(:final loading) when _loadFailed =>
            loading.padding,
          _ => null,
        },
      ),
    );
    if (widget.hoverController == null) return content;

    // MouseRegion also handles content moving under a stationary cursor.
    return MouseRegion(
      onEnter: _onCursor,
      onHover: _onCursor,
      onExit: (_) => _highlight.updateCursor(null),
      child: content,
    );
  }

  void _onCursor(PointerEvent event) {
    final key = context.findRenderObject()?.findMenuItemKeyAt(event.position);
    _highlight.updateCursor(key);
  }

  // A row stretches its separators to its height.
  Widget _buildSeparator(SmartContextMenuSeparatorItem item) {
    if (item.child case final child?) return child;
    final style = widget.theme.style;
    final color = resolveMenuColor(style.separatorColor, context);
    if (widget.rowSize != null) {
      return SizedBox(
        width: style.separatorThickness,
        child: ColoredBox(color: color),
      );
    }
    return Container(height: style.separatorThickness, color: color);
  }

  void _handleTap() {
    if (_actionEnabled != true) return;
    if (_retries) {
      if (widget.onRetry case final onRetry?) {
        onRetry();
      } else if (widget.item case SmartContextMenuAsyncItem item) {
        _loadAsyncData(item);
      }
      return;
    }
    widget.onTap?.call(_item);
  }

  Future<void> _loadAsyncData(SmartContextMenuAsyncItem item) async {
    setState(() {
      _resolvedItem = item.loading;
      _loadFailed = false;
    });

    try {
      final result = await item.asyncItem().timeout(item.timeout);

      if (mounted) {
        widget.onLoaded?.call(result);
        setState(() {
          _resolvedItem = result;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadFailed = true;
          _resolvedItem = item.error;
        });
      }
    }
  }

  void _onListenableChanged() {
    if (widget.item case SmartContextMenuListenableItem item) {
      setState(() => _buildListenableItem(item));
    }
  }

  void _buildListenableItem(SmartContextMenuListenableItem item) {
    _resolvedItem = item.builder();
    _highlight.sync();
  }

  void _generateFeedback() {
    if (widget.theme.config.enableHaptics) HapticFeedback.selectionClick();
  }
}
