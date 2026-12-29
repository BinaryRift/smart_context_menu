import 'dart:ui' as ui show Brightness;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

Color _resolve(Color color, BuildContext context) => color;

void main() {
  const outer = SmartContextMenuConfig(menuWidth: 200, enableHaptics: false);
  const inner = SmartContextMenuConfig(menuWidth: 300);
  const style = SmartContextMenuStyle(
    surface: SmartContextMenuSurface.standard,
  );
  const labels = SmartContextMenuLabels(back: 'Return');
  const brand = SmartContextMenuThemeData(
    config: outer,
    style: style,
    labels: labels,
    brightness: ui.Brightness.dark,
    colorResolver: _resolve,
  );

  test('copyWith keeps omitted settings and replaces supplied groups', () {
    final copy = brand.copyWith(config: inner);
    expect(copy.config, same(inner));
    expect(copy.style, same(style));
    expect(copy.labels, same(labels));
    expect(copy.brightness, ui.Brightness.dark);
    expect(copy.colorResolver, _resolve);
    expect(brand.config, same(outer));

    final changed = const SmartContextMenuThemeData().copyWith(
      style: style,
      labels: labels,
      brightness: ui.Brightness.light,
      colorResolver: _resolve,
    );
    expect(changed.config, same(const SmartContextMenuConfig()));
    expect(changed.style, same(style));
    expect(changed.labels, same(labels));
    expect(changed.brightness, ui.Brightness.light);
    expect(changed.colorResolver, _resolve);
  });

  const reader = SizedBox();
  BuildContext contextOf(WidgetTester tester) =>
      tester.element(find.byWidget(reader));

  testWidgets('without a theme of returns defaults and maybeOf returns null', (
    tester,
  ) async {
    await tester.pumpWidget(reader);
    final context = contextOf(tester);
    final theme = SmartContextMenuTheme.of(context);
    expect(SmartContextMenuTheme.maybeOf(context), isNull);
    expect(theme.config, same(const SmartContextMenuConfig()));
    expect(theme.style, same(const SmartContextMenuStyle()));
    expect(theme.labels, same(const SmartContextMenuLabels()));
    expect(theme.brightness, ui.Brightness.light);
    expect(theme.colorResolver, isNull);
  });

  testWidgets('an empty theme follows the platform like the default theme', (
    tester,
  ) async {
    for (final child in [reader, const SmartContextMenuTheme(child: reader)]) {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(platformBrightness: ui.Brightness.dark),
          child: child,
        ),
      );
      final context = contextOf(tester);
      expect(SmartContextMenuTheme.of(context).brightness, ui.Brightness.dark);
      expect(
        SmartContextMenuTheme.maybeOf(context),
        child == reader ? isNull : isNotNull,
      );
    }
  });

  testWidgets('a theme above MediaQuery follows system changes at the reader', (
    tester,
  ) async {
    final values = <ui.Brightness?>[];
    final dependent = Builder(
      builder: (context) {
        values.add(SmartContextMenuTheme.of(context).brightness);
        return const SizedBox();
      },
    );
    for (final brightness in [ui.Brightness.dark, ui.Brightness.light]) {
      await tester.pumpWidget(
        SmartContextMenuTheme.fromData(
          data: const SmartContextMenuThemeData(),
          child: MediaQuery(
            data: MediaQueryData(platformBrightness: brightness),
            child: dependent,
          ),
        ),
      );
    }
    expect(values, [ui.Brightness.dark, ui.Brightness.light]);
  });

  testWidgets('each setting inherits from its nearest provider', (
    tester,
  ) async {
    const translation = SmartContextMenuLabels(empty: 'Empty');
    await tester.pumpWidget(
      const SmartContextMenuTheme(
        config: outer,
        labels: labels,
        brightness: ui.Brightness.dark,
        colorResolver: _resolve,
        child: SmartContextMenuTheme(
          style: style,
          config: inner,
          child: SmartContextMenuTheme(labels: translation, child: reader),
        ),
      ),
    );
    final context = contextOf(tester);
    final theme = SmartContextMenuTheme.of(context);
    expect(SmartContextMenuTheme.maybeOf(context), same(theme));
    expect(theme.config, same(inner));
    expect(theme.config.enableHaptics, isTrue);
    expect(theme.style, same(style));
    expect(theme.labels, same(translation));
    expect(theme.labels.back, const SmartContextMenuLabels().back);
    expect(theme.brightness, ui.Brightness.dark);
    expect(theme.colorResolver, _resolve);
  });

  testWidgets('fromData resets omitted groups and follows the system', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(platformBrightness: ui.Brightness.light),
        child: SmartContextMenuTheme.fromData(
          data: brand,
          child: SmartContextMenuTheme.fromData(
            data: SmartContextMenuThemeData(config: inner),
            child: reader,
          ),
        ),
      ),
    );
    final theme = SmartContextMenuTheme.of(contextOf(tester));
    expect(theme.config, same(inner));
    expect(theme.style, same(const SmartContextMenuStyle()));
    expect(theme.labels, same(const SmartContextMenuLabels()));
    expect(theme.brightness, ui.Brightness.light);
    expect(theme.colorResolver, isNull);
  });

  testWidgets('dependents rebuild only when effective settings change', (
    tester,
  ) async {
    final themes = <SmartContextMenuThemeData>[];
    final dependent = Builder(
      builder: (context) {
        themes.add(SmartContextMenuTheme.of(context));
        return const SizedBox();
      },
    );
    final nested = SmartContextMenuTheme(config: inner, child: dependent);
    Future<void> pump(SmartContextMenuThemeData data) => tester.pumpWidget(
      SmartContextMenuTheme.fromData(data: data, child: nested),
    );

    await pump(brand);
    await pump(brand.copyWith(config: outer));
    await pump(brand.copyWith(config: inner));
    expect(themes, hasLength(1));
    expect(themes.single.config, same(inner));

    final restyled = brand.copyWith(style: const SmartContextMenuStyle());
    await pump(restyled);
    expect(themes, hasLength(2));
    expect(themes.last.style, same(restyled.style));
    final translated = restyled.copyWith(labels: labels.copyWith(back: 'Back'));
    await pump(translated);
    expect(themes, hasLength(3));
    expect(themes.last.labels, same(translated.labels));
    await pump(translated.copyWith(brightness: ui.Brightness.light));
    expect(themes, hasLength(4));
    expect(themes.last.brightness, ui.Brightness.light);
    await pump(
      SmartContextMenuThemeData(
        style: translated.style,
        labels: translated.labels,
        brightness: ui.Brightness.light,
      ),
    );
    expect(themes, hasLength(5));
    expect(themes.last.colorResolver, isNull);
  });

  testWidgets('maybeOf dependents rebuild when the config changes', (
    tester,
  ) async {
    final configs = <SmartContextMenuConfig>[];
    final dependent = Builder(
      builder: (context) {
        configs.add(SmartContextMenuTheme.maybeOf(context)!.config);
        return const SizedBox();
      },
    );
    for (final config in [outer, outer, inner]) {
      await tester.pumpWidget(
        SmartContextMenuTheme(config: config, child: dependent),
      );
    }
    expect(configs, [same(outer), same(inner)]);
  });
}
