// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: implementation_imports
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_divider.dart';
import 'package:smart_context_menu_example/core/data/demo_loader.dart';

import '../../helpers/appearance_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  for (final (preset, item) in [
    ('Default', find.text('Copy')),
    ('Compact', find.text('Duplicate')),
    ('Colorful', find.text('Favorite')),
    ('Brand', find.text('Copy')),
    ('Terminal', find.text('rm -rf')),
    ('Glow', find.text('Duplicate')),
    ('Quick actions', find.text('Copy')),
    ('Only rows', find.text('Cut')),
    // Small cells show only their icons.
    ('Wide row', find.byIcon(CupertinoIcons.lasso)),
    ('Editing rows', find.text('Cut')),
    ('Drawing toolbar', find.byIcon(CupertinoIcons.lasso)),
    ('Custom content', find.text('Organize')),
    ('Styled rows', find.text('Inbox')),
    ('Paper', find.text('Rename')),
    ('Localized', find.text('Копировать')),
    ('Status items', find.text('Syncing')),
  ]) {
    testWidgets('$preset opens its menu', (tester) async {
      await tester.openAppearance();

      await tester.openPreset(preset);

      expect(item, findsOneWidget);
      // Lets the items that load finish.
      await tester.pump(demoLoadDelay);
      await tester.settleMenu();
    });
  }

  testWidgets('Dividers & separators shows inset lines and group separators', (
    tester,
  ) async {
    await tester.openAppearance();
    await tester.openPreset('Dividers & separators');

    expect(find.text('Danger zone'), findsOneWidget);
    final dividers = find.byType(SmartContextMenuDivider);
    expect(dividers, findsNWidgets(2));
    for (final divider in tester.widgetList<SmartContextMenuDivider>(
      dividers,
    )) {
      expect(divider.style.dividerIndent, 16);
      expect(divider.style.dividerEndIndent, 16);
    }
  });
}
