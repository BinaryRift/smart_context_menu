import 'package:flutter/widgets.dart';

import '../../../core/ui/motion/tokens/motion_durations.dart';
import '../../../core/ui/motion/transitions/tricky_transition.dart';
import '../../../domain/smart_context_menu_item.dart';
import '../../../domain/smart_context_menu_item_state.dart';
import '../../../domain/smart_context_menu_row_size.dart';
import '../../../domain/smart_context_menu_style.dart';
import '../../../domain/smart_context_menu_theme_data.dart';
import '../../keys/item_content_key.dart';
import '../../keys/service_item_key.dart';
import '../../theme/smart_context_menu_item_colors.dart';
import 'smart_context_menu_item_cell.dart';
import 'smart_context_menu_item_row.dart';
import 'smart_context_menu_status_content.dart';

/// The animated background and content of a list item or row cell.
/// The menu uses [itemKey] to find the whole padded area for drag-to-select.
final class SmartContextMenuItemFrame extends StatelessWidget {
  final Key? itemKey;
  final SmartContextMenuItem item;
  final SmartContextMenuThemeData theme;
  final SmartContextMenuRowSize? rowSize;
  final bool isPressed;
  final bool isHovered;
  final bool retries;
  final EdgeInsets? loadingPadding;

  const SmartContextMenuItemFrame({
    super.key,
    required this.itemKey,
    required this.item,
    required this.theme,
    required this.rowSize,
    required this.isPressed,
    required this.isHovered,
    required this.retries,
    this.loadingPadding,
  });

  SmartContextMenuStyle get _style => theme.style;

  // A retry keeps the loading item's padding unless it has its own.
  EdgeInsets get _padding =>
      switch (item) {
        SmartContextMenuContentItem(:final padding) ||
        SmartContextMenuStatusItem(:final padding) => padding,
        _ => null,
      } ??
      loadingPadding ??
      switch (rowSize) {
        null => _style.itemPadding,
        SmartContextMenuRowSize.small => _style.rowStyle.smallItemPadding,
        SmartContextMenuRowSize.medium => _style.rowStyle.mediumItemPadding,
      };

  @override
  Widget build(BuildContext context) {
    final colors = SmartContextMenuItemColors.resolve(
      context,
      item: item,
      style: _style,
      isPressed: isPressed,
      isHovered: isHovered,
      isBack: itemKey == ServiceItemKey.back,
    );
    final (isDisabled, isDestructive) = switch (item) {
      SmartContextMenuContentItem item => (item.isDisabled, item.isDestructive),
      _ => (false, false),
    };
    final itemState = SmartContextMenuItemState(
      isPressed: isPressed,
      isHovered: isHovered,
      isDisabled: isDisabled,
      isDestructive: isDestructive,
      foregroundColor: colors.foreground,
      rowSize: rowSize,
    );

    return MetaData(
      metaData: itemKey,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: MotionDurations.instant,
        color: colors.overlay,
        padding: _padding,
        child: AnimatedSwitcher(
          duration: MotionDurations.fast,
          transitionBuilder: (child, animation) =>
              TrickyTransition(animation: animation, child: child),
          // A cell lower than its row keeps its content at the top.
          layoutBuilder: rowSize == null
              ? AnimatedSwitcher.defaultLayoutBuilder
              : (currentChild, previousChildren) => Stack(
                  alignment: Alignment.topCenter,
                  children: [...previousChildren, ?currentChild],
                ),
          child: _buildContent(context, itemState),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, SmartContextMenuItemState state) {
    return switch (item) {
      SmartContextMenuStatusItem item => SmartContextMenuStatusContent(
        key: switch (item) {
          SmartContextMenuLoadingItem() => ItemContentKey.loading,
          SmartContextMenuErrorItem() => ItemContentKey.error,
          SmartContextMenuEmptyItem() => ItemContentKey.empty,
        },
        item: item,
        theme: theme,
        foregroundColor: state.foregroundColor,
        // The menu retries the failed load on tap.
        retries: retries,
        rowSize: rowSize,
      ),
      SmartContextMenuContentItem item => KeyedSubtree(
        key: ItemContentKey.content,
        child:
            item.customBuilder?.call(context, state) ??
            switch (rowSize) {
              null => SmartContextMenuItemRow.content(
                item: item,
                style: _style,
                foregroundColor: state.foregroundColor,
              ),
              final size => SmartContextMenuItemCell.content(
                item: item,
                size: size,
                padding: _padding,
                style: _style,
                foregroundColor: state.foregroundColor,
              ),
            },
      ),
      // Async and listenable items show the item they load or build, and
      // a separator and a row are built without the item frame.
      SmartContextMenuAsyncItem() ||
      SmartContextMenuListenableItem() ||
      SmartContextMenuSeparatorItem() ||
      SmartContextMenuRowItem() => const SizedBox.shrink(),
    };
  }
}
