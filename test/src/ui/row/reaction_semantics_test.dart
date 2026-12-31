import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../../helpers/menu_tester.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('paged reactions stay individually accessible in $direction', (
      tester,
    ) async {
      final cursors = <String?>[];
      final selected = <String>[];
      final second = Completer<List<SmartContextMenuItem>>();

      SmartContextMenuSimpleItem reaction(String emoji, String label) {
        return SmartContextMenuItem.simple(
          title: label,
          leading: ExcludeSemantics(child: Text(emoji)),
          onTap: () => selected.add(emoji),
        );
      }

      await tester.pumpMenu(
        textDirection: direction,
        config: const SmartContextMenuConfig(barrierDismissible: false),
        items: [
          SmartContextMenuItem.pagingSubmenu(
            title: 'Reactions',
            initialMetadata: const SmartContextMenuPagingMetadata(limit: 2),
            asyncPagingChildren: (metadata) async {
              cursors.add(metadata.nextCursor);
              if (metadata.nextCursor != null) return second.future;
              return [
                SmartContextMenuItem.row(
                  size: SmartContextMenuRowSize.small,
                  pagingMetadata: metadata.copyWith(nextCursor: 'more'),
                  children: [reaction('👍', 'Like'), reaction('❤️', 'Love')],
                ),
              ];
            },
          ),
        ],
      );
      await tester.openMenu();
      tester.semantics.tap(find.semantics.byLabel('Reactions'));
      await tester.settleMenu();

      List<String> traversal() => tester.semantics
          .simulatedAccessibilityTraversal()
          .map((node) => node.label)
          .toList();

      expect(traversal(), ['Back', 'Like', 'Love', 'Loading…']);
      final like = find.semantics.byLabel('Like');
      // Appending a page should keep the existing target for screen readers.
      final firstId = like.evaluate().single.id;
      second.complete([
        SmartContextMenuItem.row(
          size: SmartContextMenuRowSize.small,
          children: [reaction('🎉', 'Celebrate'), reaction('😂', 'Laugh')],
        ),
      ]);
      await tester.settleMenu();

      expect(cursors, [null, 'more']);
      expect(traversal(), ['Back', 'Like', 'Love', 'Celebrate', 'Laugh']);
      expect(like.evaluate().single.id, firstId);
      expect(find.text('Celebrate'), findsNothing);
      tester.semantics.tap(find.semantics.byLabel('Celebrate'));
      await tester.settleMenu();
      expect(selected, ['🎉']);
      expect(find.semantics.byLabel(menuTargetText), findsOne);
    });
  }
}
