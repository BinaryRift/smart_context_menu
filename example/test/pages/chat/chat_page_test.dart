// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu_example/main.dart';
import 'package:smart_context_menu_example/pages/detail/ui/detail_page.dart';
import 'package:smart_context_menu_example/resources/assets/app_images.dart';

import '../../helpers/chat_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  testWidgets('a tap on a photo opens it', (tester) async {
    await tester.openChat();

    await tester.tap(photo(AppImages.waterfall));
    await tester.pumpAndSettle();

    expect(find.byType(DetailPage), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
  });

  testWidgets('a tap on the preview of a photo opens it', (tester) async {
    await tester.openChat();
    await tester.openMenu(photo(AppImages.waterfall));
    // The route ignores pointers until its transition ends.
    await tester.settleMenu();

    // The photo is a RawImage too; the preview is above the page.
    await tester.tap(find.byType(RawImage).last);
    await tester.settleMenu();
    await tester.pumpAndSettle();

    expect(find.byType(DetailPage), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
  });

  testWidgets('on a tablet the chat is not wider than 640', (tester) async {
    tester.view.physicalSize = const Size(2048, 2732);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ExampleApp());
    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(ListView)).width, 640);
  });
}
