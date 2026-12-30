// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../../helpers/appearance_tester.dart';
import '../../../helpers/menu_tester.dart';

void main() {
  testWidgets('headers and custom items share the menu text style', (
    tester,
  ) async {
    late TextStyle headerStyle;
    late TextStyle itemStyle;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Brand'),
        home: Center(
          child: SmartContextMenu(
            style: customStyle,
            headerSliversBuilder: (context, _) {
              headerStyle = DefaultTextStyle.of(context).style;
              return [const SliverToBoxAdapter(child: Text('Header'))];
            },
            items: [
              SmartContextMenuItem.simple(title: 'Copy'),
              SmartContextMenuItem.simple(
                title: 'Details',
                customBuilder: (context, _) {
                  itemStyle = DefaultTextStyle.of(context).style;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Details'),
                      Text(
                        'Brand',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  );
                },
              ),
            ],
            child: const Text(menuTargetText),
          ),
        ),
      ),
    );
    await tester.openMenu();

    expect(headerStyle, itemStyle);
    for (final style in [
      headerStyle,
      tester.paintedStyleOf('Header'),
      tester.paintedStyleOf('Details'),
    ]) {
      expect(style.fontFamily, isNot('Brand'));
      expect(style.fontSize, 14);
      expect(style.fontWeight, FontWeight.w400);
      expect(style.height, 1.43);
      expect(style.letterSpacing, 0.25);
      expect(style.decoration, TextDecoration.none);
      expect(style.color, light(SmartContextMenuDefaults.foregroundColor));
    }
    expect(tester.paintedStyleOf('Brand').fontFamily, 'Brand');
    final title = tester.paintedStyleOf('Copy');
    expect(title.fontFamily, customStyle.titleStyle.fontFamily);
    expect(title.decoration, TextDecoration.none);
  });

  testWidgets('titles keep the platform font and line spacing', (tester) async {
    await tester.pumpMenu(items: [SmartContextMenuItem.simple(title: 'Copy')]);
    await tester.openMenu();

    final title = tester.paintedStyleOf('Copy');
    expect(title.fontFamily, ThemeData().textTheme.bodyMedium!.fontFamily);
    expect(title.fontSize, SmartContextMenuDefaults.titleStyle.fontSize);
    expect(title.height, 1.43);
    expect(title.letterSpacing, 0.25);
    expect(title.leadingDistribution, TextLeadingDistribution.even);
  }, variant: TargetPlatformVariant.all());

  testWidgets('a custom item can provide a local Material for InkWell', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpMenu(
      items: [
        SmartContextMenuItem.simple(
          title: 'Action',
          customBuilder: (context, _) => Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () => tapped = true,
              child: const Text('Action'),
            ),
          ),
        ),
      ],
    );
    await tester.openMenu();
    await tester.tap(find.text('Action'));
    await tester.settleMenu();
    expect(tapped, isTrue);
  });
}
