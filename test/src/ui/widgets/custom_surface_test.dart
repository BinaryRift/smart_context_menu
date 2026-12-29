import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_shadow_box.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_standard_surface.dart';

void main() {
  const content = SizedBox(width: 60, height: 40);
  const radius = BorderRadiusDirectional.only(topStart: Radius.circular(12));
  const animation = AlwaysStoppedAnimation<double>(0.4);
  const shadows = [BoxShadow(blurRadius: 3)];
  final panel = find.byType(SmartContextMenuPanel);
  final standard = find.byType(SmartContextMenuStandardSurface);

  Widget app(
    SmartContextMenuStyle style, {
    BorderRadiusGeometry? overrideRadius,
  }) => Directionality(
    textDirection: TextDirection.rtl,
    child: Center(
      child: SmartContextMenuPanel(
        style: style,
        borderRadius: overrideRadius,
        width: 140,
        animation: animation,
        child: content,
      ),
    ),
  );

  testWidgets('wraps the child with the effective panel settings', (
    tester,
  ) async {
    late SmartContextMenuSurfaceDetails received;
    final style = SmartContextMenuStyle(
      surface: SmartContextMenuSurface.custom(
        builder: (context, details, child) {
          received = details;
          return ClipRRect(borderRadius: details.borderRadius, child: child);
        },
      ),
      menuShadows: shadows,
    );
    await tester.pumpWidget(app(style, overrideRadius: radius));

    expect(received.style, same(style));
    expect(received.borderRadius, radius);
    expect(received.animation, same(animation));
    expect(received.shadows, same(shadows));
    expect(tester.getSize(panel), const Size(140, 40));
    expect(
      find.ancestor(
        of: find.byWidget(content),
        matching: find.byType(ClipRRect),
      ),
      findsOneWidget,
    );
    expect(standard, findsNothing);
    expect(find.byType(SmartContextMenuShadowBox), findsNothing);
    expect(find.byType(FadeTransition), findsNothing);
  });

  testWidgets('a bare child distinguishes omitted and empty shadows', (
    tester,
  ) async {
    late SmartContextMenuSurfaceDetails received;
    final style = SmartContextMenuStyle(
      surface: SmartContextMenuSurface.custom(
        builder: (context, details, child) {
          received = details;
          return child;
        },
      ),
      borderRadius: radius,
    );
    await tester.pumpWidget(app(style));
    expect(received.shadows, isNull);
    expect(received.borderRadius, radius);
    expect(tester.getSize(find.byWidget(content)), const Size(140, 40));
    expect(standard, findsNothing);
    expect(find.byType(ClipRRect), findsNothing);
    expect(find.byType(FadeTransition), findsNothing);

    await tester.pumpWidget(app(style.copyWith(menuShadows: const [])));
    expect(received.shadows, isEmpty);
  });

  testWidgets('a builder error reaches Flutter without a fallback', (
    tester,
  ) async {
    final error = StateError('Surface failed');
    final style = SmartContextMenuStyle(
      surface: SmartContextMenuSurface.custom(
        builder: (_, _, _) => throw error,
      ),
    );
    await tester.pumpWidget(app(style));
    expect(tester.takeException(), same(error));
    expect(standard, findsNothing);
  });

  testWidgets('null uses Standard and its platform shadow defaults', (
    tester,
  ) async {
    const decoration = BoxDecoration(color: Color(0xFF123456));
    final style = SmartContextMenuStyle(
      surface: SmartContextMenuSurface.custom(builder: (_, _, _) => null),
      standardStyle: const SmartContextMenuStandardStyle(
        decoration: decoration,
      ),
    );
    for (final explicit in <List<BoxShadow>?>[null, const [], shadows]) {
      await tester.pumpWidget(
        app(style.copyWith(menuShadows: explicit), overrideRadius: radius),
      );
      expect(find.byWidget(content), findsOneWidget);
      expect(tester.getSize(panel), const Size(140, 40));
      expect(
        tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity,
        same(animation),
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is Container && w.decoration == decoration,
        ),
        findsOneWidget,
      );
      final shadow = tester.widget<SmartContextMenuShadowBox>(
        find.byType(SmartContextMenuShadowBox),
      );
      expect(shadow.borderRadius, radius);
      expect(
        shadow.shadows,
        explicit ?? (kIsWeb ? null : SmartContextMenuDefaults.menuShadows),
      );
    }
  });
}
