// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/view/smart_context_menu_overlay.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_loading_indicator.dart';

const String menuTargetText = 'Target';

/// The built-in spinner, excluding custom loading widgets.
final menuLoadingIndicator = find.byType(SmartContextMenuLoadingIndicator);

extension MenuTester on WidgetTester {
  /// Pumps a [SmartContextMenu] with a text child centered on the screen.
  ///
  /// [brightness] overrides the app theme brightness.
  Future<void> pumpMenu({
    required List<SmartContextMenuItem> items,
    SmartContextMenuConfig? config,
    SmartContextMenuStyle? style,
    SmartContextMenuLabels? labels,
    SmartContextMenuController? controller,
    Brightness? brightness,
    VoidCallback? onPreviewTap,
    String? previewSemanticLabel,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    return pumpWidget(
      CupertinoApp(
        theme: CupertinoThemeData(brightness: brightness),
        builder: (context, child) => SmartContextMenuTheme(
          brightness: brightness,
          child: Directionality(textDirection: textDirection, child: child!),
        ),
        home: Center(
          child: SmartContextMenu(
            items: items,
            config: config,
            style: style,
            labels: labels,
            controller: controller,
            onPreviewTap: onPreviewTap,
            previewSemanticLabel: previewSemanticLabel,
            child: const Text(menuTargetText),
          ),
        ),
      ),
    );
  }

  /// Long-presses [target] (the menu child by default) and waits
  /// until the menu is open.
  Future<void> openMenu([Finder? target]) async {
    await longPress(target ?? find.text(menuTargetText));
    await settleMenu();
    // A slow snapshot can start the route late. Finish just its transition,
    // since loading indicators may keep scheduling frames indefinitely.
    final overlay = find.byType(SmartContextMenuOverlay);
    if (overlay.evaluate().isEmpty) return;
    final route = ModalRoute.of(element(overlay))!;
    if (!route.animation!.isCompleted) {
      await pump(route.transitionDuration);
      await pump();
    }
  }

  /// Puts a finger on [from], slides it to [to] and lifts it there.
  Future<void> dragTo(Finder from, Finder to) async {
    final gesture = await startGesture(getCenter(from));
    await pump();
    await gesture.moveTo(getCenter(to));
    await pump();
    await gesture.up();
    await settleMenu();
  }

  /// Advances frames while letting real async work complete.
  ///
  /// Opening captures a snapshot via toImage(), which only completes
  /// in real time, so plain [pumpAndSettle] never sees the menu.
  Future<void> settleMenu({int frames = 5}) async {
    for (var i = 0; i < frames; i++) {
      await pump(const Duration(milliseconds: 100));
      await runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
    }
  }
}
