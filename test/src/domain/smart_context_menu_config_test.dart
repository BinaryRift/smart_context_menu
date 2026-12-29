import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

void main() {
  test('has the documented defaults', () {
    const config = SmartContextMenuConfig();

    expect(config.labels, same(const SmartContextMenuLabels()));
    expect(config.enableHaptics, isTrue);
    expect(config.enableSwipeBack, isTrue);
    expect(config.barrierDismissible, isTrue);
    expect(config.activationMode, SmartContextMenuActivationMode.automatic);
    expect(config.menuAlignment, SmartContextMenuAlignment.auto);
    expect(config.menuWidth, 250);
    expect(config.menuHeightFactor, 0.6);
    expect(config.screenPadding, SmartContextMenuDefaults.screenPadding);
    expect(config.menuGap, SmartContextMenuDefaults.menuGap);
    expect(config.moveBackDown, isFalse);
    expect(config.webGlassFrameRate, SmartContextMenuFrameRate.auto);
    expect(config.style, same(const SmartContextMenuStyle()));
  });

  test('can switch from a limit to one snapshot and back to auto', () {
    const config = SmartContextMenuConfig(
      webGlassFrameRate: SmartContextMenuFrameRate.limit(60),
    );
    final once = config.copyWith(
      webGlassFrameRate: SmartContextMenuFrameRate.once,
    );
    final live = once.copyWith(
      webGlassFrameRate: SmartContextMenuFrameRate.auto,
    );

    expect(config.webGlassFrameRate.maxFramesPerSecond, 60);
    expect(once.webGlassFrameRate.maxFramesPerSecond, 0);
    expect(live.webGlassFrameRate.maxFramesPerSecond, isNull);
  });

  test('frame rates compare by value', () {
    final rate = SmartContextMenuFrameRate.limit(30);
    expect(rate, const SmartContextMenuFrameRate.limit(30));
    expect(rate.hashCode, const SmartContextMenuFrameRate.limit(30).hashCode);
    expect(rate, isNot(const SmartContextMenuFrameRate.limit(60)));
  });

  test('frame rate limits must be positive', () {
    expect(() => SmartContextMenuFrameRate.limit(0), throwsAssertionError);
    expect(() => SmartContextMenuFrameRate.limit(-1), throwsAssertionError);
  });

  group('copyWith', () {
    const original = SmartContextMenuConfig(
      labels: SmartContextMenuLabels(back: 'Back 1'),
      enableHaptics: false,
      enableSwipeBack: false,
      barrierDismissible: false,
      activationMode: SmartContextMenuActivationMode.manual,
      menuAlignment: SmartContextMenuAlignment.right,
      menuWidth: 200,
      menuHeightFactor: 0.5,
      screenPadding: EdgeInsets.all(8),
      menuGap: 4,
      moveBackDown: true,
      webGlassFrameRate: SmartContextMenuFrameRate.limit(30),
      style: SmartContextMenuStyle(
        standardStyle: SmartContextMenuStandardStyle(
          blur: SmartContextMenuBlur.small,
        ),
      ),
    );

    final fields = <String, Object? Function(SmartContextMenuConfig)>{
      'labels': (c) => c.labels,
      'enableHaptics': (c) => c.enableHaptics,
      'enableSwipeBack': (c) => c.enableSwipeBack,
      'barrierDismissible': (c) => c.barrierDismissible,
      'activationMode': (c) => c.activationMode,
      'menuAlignment': (c) => c.menuAlignment,
      'menuWidth': (c) => c.menuWidth,
      'menuHeightFactor': (c) => c.menuHeightFactor,
      'screenPadding': (c) => c.screenPadding,
      'menuGap': (c) => c.menuGap,
      'moveBackDown': (c) => c.moveBackDown,
      'webGlassFrameRate': (c) => c.webGlassFrameRate,
      'style': (c) => c.style,
    };

    const labels = SmartContextMenuLabels(back: 'Back 2');
    const style = SmartContextMenuStyle(
      standardStyle: SmartContextMenuStandardStyle(
        blur: SmartContextMenuBlur.strong,
      ),
    );
    final changes = <String, (Object, SmartContextMenuConfig Function())>{
      'labels': (labels, () => original.copyWith(labels: labels)),
      'enableHaptics': (true, () => original.copyWith(enableHaptics: true)),
      'enableSwipeBack': (true, () => original.copyWith(enableSwipeBack: true)),
      'barrierDismissible': (
        true,
        () => original.copyWith(barrierDismissible: true),
      ),
      'activationMode': (
        SmartContextMenuActivationMode.automatic,
        () => original.copyWith(
          activationMode: SmartContextMenuActivationMode.automatic,
        ),
      ),
      'menuAlignment': (
        SmartContextMenuAlignment.auto,
        () => original.copyWith(menuAlignment: SmartContextMenuAlignment.auto),
      ),
      'menuWidth': (300.0, () => original.copyWith(menuWidth: 300)),
      'menuHeightFactor': (0.8, () => original.copyWith(menuHeightFactor: 0.8)),
      'screenPadding': (
        const EdgeInsets.all(24),
        () => original.copyWith(screenPadding: const EdgeInsets.all(24)),
      ),
      'menuGap': (20.0, () => original.copyWith(menuGap: 20)),
      'moveBackDown': (false, () => original.copyWith(moveBackDown: false)),
      'webGlassFrameRate': (
        SmartContextMenuFrameRate.auto,
        () => original.copyWith(
          webGlassFrameRate: SmartContextMenuFrameRate.auto,
        ),
      ),
      'style': (style, () => original.copyWith(style: style)),
    };

    test('covers every field', () {
      expect(changes.keys, unorderedEquals(fields.keys));
    });

    test('without arguments keeps every field', () {
      final copy = original.copyWith();
      for (final MapEntry(key: name, value: get) in fields.entries) {
        expect(get(copy), get(original), reason: name);
      }
    });

    for (final MapEntry(key: changed, value: (value, copyWith))
        in changes.entries) {
      test('changes only $changed', () {
        final copy = copyWith();
        for (final MapEntry(key: name, value: get) in fields.entries) {
          expect(
            get(copy),
            name == changed ? value : get(original),
            reason: name,
          );
        }
      });
    }
  });
}
