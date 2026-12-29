# Match a design reference

Start with the same actions, locale and text scale as the reference. For
an original device screenshot, divide physical pixels by the device pixel
ratio. For a resized image, use a known dimension to recover the scale.
If the scale is unknown, compare proportions and try the closest app
spacing, type and color tokens. Flag estimates when reporting the result.

## Worked example — Colorful

The dark reference shows a rounded panel with six actions. Each white
glyph sits in a colored square. The thin lines between actions start
under the titles. Share has a chevron. Delete has a red square and an
ordinary title. The values below come from the example's implementation.
Use the target app's equivalents when adapting it.

| Detail | App value to look for | Where it goes |
| --- | --- | --- |
| Panel width | Existing menu width (250 logical pixels by default) | Keep `config.menuWidth` unless the design calls for a different width. |
| Corners and shadow | Panel radius 18 and a soft shadow below | `style.borderRadius` and `style.menuShadows` |
| Panel and dimmed screen | Surface fill, glass tint and scrim for each brightness | `standardStyle.color`, `glassStyle.color` and `style.backgroundColor`, respectively |
| Item spacing | Insets 12 horizontal and 10 vertical, gap 12 | `style.itemPadding` and `style.itemChildrenGap` |
| Single-line labels | Regular body text (17, weight 400 here) | Keep a matching `style.titleStyle` or copy it to change size and weight. |
| Icon tiles | Square 28, radius 7, glyph 17, action accent | A decorated `leading` widget on each item |
| Lines between actions | Start aligned with the label | `style.dividersBetweenItems` and `style.dividerIndent` |
| Interaction states | Existing hover, press and disabled colors | Keep `style.highlightColor` and `style.disabledForegroundColor` unless the reference shows these states. |

Derive the indent from the start inset, tile width and gap. Here that
gives **12 + 28 + 12 = 52**. A fixed indent works because every item
reserves the same leading space. Check for item-level `childrenGap`
overrides or missing tiles if only some titles line up.

The `colorfulStyle` helper below inherits `base.titleStyle` and
`base.titleMaxLines`. If the app's typography differs from the reference,
copy the title style with `fontSize: 17` and `fontWeight: FontWeight.w400`.
Set `titleMaxLines: 1` only if labels must stay on one line. Check the
longest translation for truncation.

For a panel with white labels and matching icons, use
`titleStyle: base.titleStyle.copyWith(color: CupertinoColors.white)` in
`base.copyWith(...)`. Leave the color off ordinary `Icon` widgets so they
follow the item's resolved foreground, including disabled and destructive
states. The colored tiles below set the glyph color explicitly because
the reference keeps every glyph white.

```dart
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

const _inset = 12.0;
const _tileSize = 28.0;
const _gap = 12.0;

SmartContextMenuStyle colorfulStyle(SmartContextMenuStyle base) {
  return base.copyWith(
    borderRadius: const BorderRadius.all(Radius.circular(18)),
    menuShadows: const [
      BoxShadow(
        color: Color(0x33000000),
        blurRadius: 40,
        offset: Offset(0, 16),
      ),
    ],
    backgroundColor: const CupertinoDynamicColor.withBrightness(
      color: Color(0x33000000),
      darkColor: Color(0x66000000),
    ),
    standardStyle: base.standardStyle.copyWith(
      color: const CupertinoDynamicColor.withBrightness(
        color: Color(0xFFFFFFFF),
        darkColor: Color(0xFF1C1C1E),
      ),
      border: BorderSide.none,
      showEdgeHighlight: false,
    ),
    glassStyle: base.glassStyle.copyWith(
      color: const CupertinoDynamicColor.withBrightness(
        color: Color(0xA6F7FAFF),
        darkColor: Color(0xB324252B),
      ),
      blur: SmartContextMenuBlur.none,
    ),
    itemPadding: const EdgeInsets.symmetric(horizontal: _inset, vertical: 10),
    itemChildrenGap: _gap,
    dividersBetweenItems: true,
    dividerIndent: _inset + _tileSize + _gap,
  );
}

Widget iconTile(IconData icon, Color accent) {
  return Container(
    width: _tileSize,
    height: _tileSize,
    decoration: BoxDecoration(
      color: accent,
      borderRadius: const BorderRadius.all(Radius.circular(7)),
    ),
    child: Icon(icon, size: 17, color: CupertinoColors.white),
  );
}
```

Apply the style to the effective config and use the tile in the existing
item list. Here `copyLabel` and `onCopy` come from the app. A `submenu`
accepts the same `leading` and supplies its own chevron.

```dart
final config = base.copyWith(style: colorfulStyle(base.style));
final copyItem = SmartContextMenuItem.simple(
  title: copyLabel,
  leading: iconTile(CupertinoIcons.doc_on_doc, CupertinoColors.systemBlue),
  onTap: onCopy,
);
```

If the app already sets `standardStyle.decoration`, update that decoration
to match the panel. It controls the fill, border and clipping on Standard.
If the design uses an app-specific wrapper or animated effect, see
[custom surfaces](surfaces-and-panels.md#wrap-the-panel-in-a-custom-surface).

## Decide what needs custom work

- Use `leading` or `trailing` for artwork beside a label. Reuse the app's
  icons, logo assets and registered fonts. The example uses glyphs from
  `cupertino_icons`. Substitute an available icon if the app lacks that font.
- Use `customBuilder` when the content layout itself changes, such as
  when a progress bar must span the full width below a title and value.
  Keep the action's accessible title and its existing handler.
- Preserve `isDestructive` and `isDisabled` from the action model. A red
  tile alone says nothing about the action's behavior. A still image
  cannot establish hover or press feedback, blur strength or the other
  brightness palette. Keep existing values where the design is silent.

Open the menu at the reference size. Compare the panel outline, then
the first tile, title and divider start. Check the last item for accumulated
spacing errors. Press and hover an action and inspect a disabled one.
An explicitly white glyph keeps its own color when the label dims.
Supply a disabled tile color from the app if the icon also needs to dim.
