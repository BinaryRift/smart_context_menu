import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu_example/resources/assets/app_images.dart';

import 'menu_tester.dart';

final myMessage = find.text('I am in. I will bring snacks for everyone');

Finder photo(AppImage image) => find.byWidgetPredicate(
  (widget) =>
      widget is Image &&
      widget.image is AssetImage &&
      (widget.image as AssetImage).assetName == image.path,
);

extension ChatTester on WidgetTester {
  Future<void> openChat() async {
    await pumpPhoneApp();
    await tap(find.text('Chat'));
    await pumpAndSettle();
  }

  /// Scrolls back through the chat and opens an earlier message's menu.
  Future<void> openEarlierMessageMenu(Finder message) async {
    await dragUntilVisible(
      message,
      find.byType(ListView),
      const Offset(0, 300),
    );
    await pumpAndSettle();
    await openMenu(message);
  }
}
