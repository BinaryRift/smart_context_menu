// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

Widget _bareSurface(
  BuildContext context,
  SmartContextMenuSurfaceDetails details,
  Widget child,
) => child;

void main() {
  test('defaults to Glass and keeps both styles when changing the surface', () {
    const defaultStyle = SmartContextMenuStyle();
    const customGlass = SmartContextMenuGlassStyle(refraction: 2);
    const customStandard = SmartContextMenuStandardStyle(
      blur: SmartContextMenuBlur.small,
      showEdgeHighlight: false,
    );

    expect(defaultStyle.surface, SmartContextMenuSurface.glass);
    expect(defaultStyle.glassStyle.blur.sigmaX, 2);
    expect(defaultStyle.glassStyle.blur.sigmaY, 2);
    expect(defaultStyle.glassStyle.rimWidth, 4.6);
    expect(defaultStyle.glassStyle.bevelWidth, 24);
    expect(defaultStyle.glassStyle.lightDirection, const Offset(-0.6, -0.8));
    expect(defaultStyle.standardStyle.blur, isNull);
    expect(defaultStyle.standardStyle.border, BorderSide.none);
    expect(const SmartContextMenuStandardStyle().border, BorderSide.none);
    expect(defaultStyle.standardStyle.showEdgeHighlight, isTrue);
    expect(defaultStyle.standardStyle.lightDirection, const Offset(-1, -1));
    final style = defaultStyle.copyWith(
      glassStyle: customGlass,
      standardStyle: customStandard,
    );
    final standard = style.copyWith(surface: SmartContextMenuSurface.standard);
    expect(standard.surface, SmartContextMenuSurface.standard);
    expect(standard.glassStyle, same(customGlass));
    expect(standard.standardStyle, same(customStandard));
    final glass = standard.copyWith(surface: SmartContextMenuSurface.glass);
    expect(glass.surface, SmartContextMenuSurface.glass);
    expect(glass.glassStyle, same(customGlass));
    expect(glass.standardStyle, same(customStandard));
  });

  test('a custom surface keeps both built-in styles and explicit shadows', () {
    const surface = SmartContextMenuSurface.custom(builder: _bareSurface);
    const style = SmartContextMenuStyle(surface: surface);
    expect(style.menuShadows, isEmpty);
    expect(style.copyWith().surface, same(surface));

    final standard = style.copyWith(surface: SmartContextMenuSurface.standard);
    expect(standard.menuShadows, SmartContextMenuDefaults.menuShadows);
    final custom = standard.copyWith(surface: surface);
    expect(custom.glassStyle, same(style.glassStyle));
    expect(custom.standardStyle, same(style.standardStyle));
    expect(custom.menuShadows, isEmpty);

    const shadows = [BoxShadow(blurRadius: 3)];
    final explicit = standard.copyWith(menuShadows: shadows);
    expect(explicit.copyWith(surface: surface).menuShadows, same(shadows));
  });

  test('glass styles compare by value', () {
    const tint = Color(0x90778899);
    const blur = SmartContextMenuBlur(2);
    const style = SmartContextMenuGlassStyle(
      color: tint,
      blur: blur,
      refraction: 2,
    );
    final copy = const SmartContextMenuGlassStyle().copyWith(
      color: tint,
      blur: blur,
      refraction: 2,
    );

    expect(copy, style);
    expect(copy.hashCode, style.hashCode);
    expect(copy.copyWith(color: const Color(0x00FFFFFF)), isNot(style));
    expect(copy.copyWith(refraction: 0), isNot(style));
    final withoutBlur = copy.copyWith(blur: SmartContextMenuBlur.none);
    expect(withoutBlur.blur.sigmaX, 0);
    expect(withoutBlur, isNot(style));
    expect(
      withoutBlur.copyWith(blur: SmartContextMenuBlur(style.blur.sigmaX)),
      style,
    );
    final withoutHighlight = copy.copyWith(edgeHighlight: 0);
    expect(withoutHighlight.color, tint);
    expect(withoutHighlight.refraction, 2);
    expect(withoutHighlight, isNot(style));

    expect(copy.copyWith(rimWidth: 0), isNot(style));
    expect(copy.copyWith(bevelWidth: 0), isNot(style));
    expect(copy.copyWith(lightDirection: Offset.zero), isNot(style));

    expect(copy.border, BorderSide.none);
    const border = BorderSide(color: Color(0x6633FF99), width: 2);
    final withBorder = copy.copyWith(border: border);
    expect(withBorder.border, border);
    expect(withBorder, isNot(style));
    expect(withBorder.copyWith(border: BorderSide.none), copy);
  });

  test('changing the Standard border color keeps the other settings', () {
    const standard = SmartContextMenuStandardStyle(
      border: BorderSide(width: 3, strokeAlign: BorderSide.strokeAlignCenter),
      blur: SmartContextMenuBlur.small,
      showEdgeHighlight: false,
      lightDirection: Offset(1, 0),
    );
    const color = Color(0xFF123456);
    final copy = standard.copyWith(
      border: standard.border.copyWith(color: color),
    );

    expect(copy.border.color, color);
    expect(copy.border.width, 3);
    expect(copy.border.strokeAlign, BorderSide.strokeAlignCenter);
    expect(copy.blur, standard.blur);
    expect(copy.showEdgeHighlight, isFalse);
    expect(copy.lightDirection, standard.lightDirection);
  });

  test(
    'Standard accepts a null border and removes a border with BorderSide.none',
    () {
      const standard = SmartContextMenuStandardStyle(border: null);
      expect(standard.border, BorderSide.none);

      const border = BorderSide(color: Color(0xFF123456));
      final outlined = standard.copyWith(border: border);
      expect(outlined.border, border);
      expect(outlined.copyWith(border: null).border, border);
      expect(
        outlined.copyWith(border: BorderSide.none).border,
        BorderSide.none,
      );
    },
  );

  group('copyWith', () {
    const original = SmartContextMenuStyle(
      standardStyle: SmartContextMenuStandardStyle(
        color: Color(0xFF000001),
        border: BorderSide(color: Color(0xFF000002)),
        decoration: BoxDecoration(color: Color(0xFF000003)),
        blur: SmartContextMenuBlur(1),
      ),
      borderRadius: BorderRadius.all(Radius.circular(1)),
      menuShadows: [BoxShadow(blurRadius: 1)],
      backgroundColor: Color(0xFF000004),
      backgroundBlur: SmartContextMenuBlur(2),
      backButtonStyle: SmartContextMenuBackButtonStyle(blur: null),
      itemPadding: EdgeInsets.all(1),
      itemChildrenGap: 1,
      titleStyle: TextStyle(fontSize: 11),
      titleMaxLines: 1,
      disabledForegroundColor: Color(0xFF000005),
      destructiveColor: Color(0xFF000006),
      disabledBackgroundColor: Color(0xFF000007),
      highlightColor: Color(0xFF00000B),
      dividerColor: Color(0xFF000008),
      dividerThickness: 1,
      dividerIndent: 1,
      dividerEndIndent: 1,
      dividersBetweenItems: true,
      separatorThickness: 1,
      separatorColor: Color(0xFF00000C),
      rowStyle: SmartContextMenuRowStyle(childrenGap: 1),
      statusStyle: SmartContextMenuStatusStyle(titleAlign: TextAlign.end),
      defaultIconSize: 11,
      defaultIconColor: Color(0xFF000009),
      submenuIcon: CupertinoIcons.arrow_right,
    );

    final fields = <String, Object? Function(SmartContextMenuStyle)>{
      'standardStyle': (s) => s.standardStyle,
      'borderRadius': (s) => s.borderRadius,
      'menuShadows': (s) => s.menuShadows,
      'backgroundColor': (s) => s.backgroundColor,
      'backgroundBlur': (s) => s.backgroundBlur,
      'backButtonStyle': (s) => s.backButtonStyle,
      'itemPadding': (s) => s.itemPadding,
      'itemChildrenGap': (s) => s.itemChildrenGap,
      'titleStyle': (s) => s.titleStyle,
      'titleMaxLines': (s) => s.titleMaxLines,
      'disabledForegroundColor': (s) => s.disabledForegroundColor,
      'destructiveColor': (s) => s.destructiveColor,
      'disabledBackgroundColor': (s) => s.disabledBackgroundColor,
      'highlightColor': (s) => s.highlightColor,
      'dividerColor': (s) => s.dividerColor,
      'dividerThickness': (s) => s.dividerThickness,
      'dividerIndent': (s) => s.dividerIndent,
      'dividerEndIndent': (s) => s.dividerEndIndent,
      'dividersBetweenItems': (s) => s.dividersBetweenItems,
      'separatorThickness': (s) => s.separatorThickness,
      'separatorColor': (s) => s.separatorColor,
      'rowStyle': (s) => s.rowStyle,
      'statusStyle': (s) => s.statusStyle,
      'defaultIconSize': (s) => s.defaultIconSize,
      'defaultIconColor': (s) => s.defaultIconColor,
      'submenuIcon': (s) => s.submenuIcon,
    };

    const color = Color(0xFFFFFFFF);
    const radius = BorderRadius.all(Radius.circular(9));
    const blur = SmartContextMenuBlur(9);
    const standardStyle = SmartContextMenuStandardStyle(
      color: color,
      blur: blur,
    );
    const titleStyle = TextStyle(fontSize: 19);
    const backButtonStyle = SmartContextMenuBackButtonStyle(
      backgroundColor: Color(0x660A84FF),
      blur: blur,
    );
    const rowStyle = SmartContextMenuRowStyle(childrenGap: 9);
    const statusStyle = SmartContextMenuStatusStyle(loaderVerticalPadding: 9);
    final changes = <String, (Object, SmartContextMenuStyle Function())>{
      'standardStyle': (
        standardStyle,
        () => original.copyWith(standardStyle: standardStyle),
      ),
      'borderRadius': (radius, () => original.copyWith(borderRadius: radius)),
      'menuShadows': (
        const <BoxShadow>[],
        () => original.copyWith(menuShadows: const []),
      ),
      'backgroundColor': (
        color,
        () => original.copyWith(backgroundColor: color),
      ),
      'backgroundBlur': (blur, () => original.copyWith(backgroundBlur: blur)),
      'backButtonStyle': (
        backButtonStyle,
        () => original.copyWith(backButtonStyle: backButtonStyle),
      ),
      'itemPadding': (
        const EdgeInsets.all(9),
        () => original.copyWith(itemPadding: const EdgeInsets.all(9)),
      ),
      'itemChildrenGap': (9.0, () => original.copyWith(itemChildrenGap: 9)),
      'titleStyle': (
        titleStyle,
        () => original.copyWith(titleStyle: titleStyle),
      ),
      'titleMaxLines': (9, () => original.copyWith(titleMaxLines: 9)),
      'disabledForegroundColor': (
        color,
        () => original.copyWith(disabledForegroundColor: color),
      ),
      'destructiveColor': (
        color,
        () => original.copyWith(destructiveColor: color),
      ),
      'disabledBackgroundColor': (
        color,
        () => original.copyWith(disabledBackgroundColor: color),
      ),
      'highlightColor': (color, () => original.copyWith(highlightColor: color)),
      'dividerColor': (color, () => original.copyWith(dividerColor: color)),
      'dividerThickness': (9.0, () => original.copyWith(dividerThickness: 9)),
      'dividerIndent': (9.0, () => original.copyWith(dividerIndent: 9)),
      'dividerEndIndent': (9.0, () => original.copyWith(dividerEndIndent: 9)),
      'dividersBetweenItems': (
        false,
        () => original.copyWith(dividersBetweenItems: false),
      ),
      'separatorThickness': (
        9.0,
        () => original.copyWith(separatorThickness: 9),
      ),
      'separatorColor': (color, () => original.copyWith(separatorColor: color)),
      'rowStyle': (rowStyle, () => original.copyWith(rowStyle: rowStyle)),
      'statusStyle': (
        statusStyle,
        () => original.copyWith(statusStyle: statusStyle),
      ),
      'defaultIconSize': (19.0, () => original.copyWith(defaultIconSize: 19)),
      'defaultIconColor': (
        color,
        () => original.copyWith(defaultIconColor: color),
      ),
      'submenuIcon': (
        CupertinoIcons.chevron_right,
        () => original.copyWith(submenuIcon: CupertinoIcons.chevron_right),
      ),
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

  test('omitted or null nested styles use the defaults', () {
    for (final style in const [
      SmartContextMenuStyle(),
      SmartContextMenuStyle(
        standardStyle: null,
        backButtonStyle: null,
        rowStyle: null,
        statusStyle: null,
      ),
    ]) {
      expect(style.standardStyle, same(const SmartContextMenuStandardStyle()));
      expect(
        style.backButtonStyle,
        same(const SmartContextMenuBackButtonStyle()),
      );
      expect(style.rowStyle, same(const SmartContextMenuRowStyle()));
      expect(style.statusStyle, same(const SmartContextMenuStatusStyle()));
    }
  });

  test(
    'null separatorThickness uses the default or keeps the current value',
    () {
      const defaults = SmartContextMenuStyle(separatorThickness: null);
      expect(
        defaults.separatorThickness,
        SmartContextMenuDefaults.separatorThickness,
      );

      const style = SmartContextMenuStyle(separatorThickness: 3);
      expect(style.copyWith(separatorThickness: null).separatorThickness, 3);
    },
  );
}
