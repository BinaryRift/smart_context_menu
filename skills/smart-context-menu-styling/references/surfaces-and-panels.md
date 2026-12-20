# Glass, Standard and standalone panels

Use `SmartContextMenu` for a menu that opens from an anchor. Use
`SmartContextMenuPanel` to give an existing widget the same surface,
corners and shadows. The app still owns the panel's placement, content
and interactions.

## Choose the surface

`SmartContextMenuStyle.surface` requests a surface. The default is
`SmartContextMenuSurface.glass`. Set `SmartContextMenuSurface.standard`
for a consistent Standard appearance while keeping both styles available.

| With Glass requested | What appears |
| --- | --- |
| High contrast is enabled at the menu anchor or standalone panel | Standard, even with a ready shader |
| Shader filters are unsupported or loading fails | Standard. A later opening can retry a failed load. |
| The shader is still loading when the menu opens | Standard until the menu closes. Reopen to use a ready shader. |
| The shader is still loading for a standalone panel | Standard initially. The panel switches to Glass when ready. |
| Shader filters are supported, the shader is ready and high contrast is off | Glass |

On Web, expect Standard where `ImageFilter.isShaderFilterSupported` is
false. Let the package check renderer support. A platform check such as
`kIsWeb` cannot tell whether the shader is ready or high contrast is on.

## Style both paths

Start from the menu's effective config. Pass a translucent tint for Glass
and a readable, opaque fill for Standard from the app's current palette.
This example softens the refraction and removes the Standard edge highlight.
Omit `surface` to preserve the app's selection.

```dart
import 'package:flutter/widgets.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

SmartContextMenuConfig menuSurfaces(
  SmartContextMenuConfig base, {
  required Color glassTint,
  required Color panelFill,
  SmartContextMenuSurface? surface,
}) {
  final style = base.style;
  return base.copyWith(
    style: style.copyWith(
      surface: surface,
      glassStyle: style.glassStyle.copyWith(
        color: glassTint,
        blur: SmartContextMenuBlur.small,
        refraction: 0.7,
      ),
      standardStyle: style.standardStyle.copyWith(
        color: panelFill,
        showEdgeHighlight: false,
      ),
    ),
  );
}
```

- For a softer backdrop **inside** the panel, adjust `glassStyle.blur`
  or `standardStyle.blur`. To blur the **screen behind the menu**, use
  `style.backgroundBlur`. A standalone panel has no screen overlay.
- To reduce the bright rim on Glass, adjust `glassStyle.edgeHighlight`.
  To reduce distortion, adjust `glassStyle.refraction`. An opaque tint
  can hide backdrop details even when Glass is active.
- If Standard ignores the fill, inspect `standardStyle.decoration`. It
  replaces the built-in fill, border and highlight and clips the content.
  Edit that decoration or construct a new `SmartContextMenuStandardStyle`
  with the settings to retain. Passing `decoration: null` to `copyWith`
  keeps the existing decoration.

## Reuse the theme for a floating selection toolbar

Place this widget under the same `SmartContextMenuTheme` as the menus.
Pass the app's existing action buttons so they keep their callbacks,
labels and disabled states.

```dart
Widget selectionToolbar(List<Widget> actions) {
  return SmartContextMenuPanel(
    borderRadius: BorderRadius.circular(24),
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: Wrap(spacing: 4, children: actions),
    ),
  );
}
```

The panel sizes to its child within the parent's constraints. Use
`Center` or `Align` if a tight parent stretches it. Set `width` on the
panel for a specific width. It does not read `config.menuWidth`.
To match a menu with a local config outside the shared theme, pass
`style: config.style` to the panel.

In a menu header, omit `style` to share the surface selected for that
opening. An explicit style makes the panel resolve its surface independently.
For an animated header, pass `opacity: header.animation` to the panel
and set `fadeHeaderSlivers: false` on the menu to avoid fading it twice.

## Check the result

Force Standard first, then request Glass over a patterned backdrop on a
supported renderer. Reopen after loading. Enable high contrast and reopen
to check the fallback fill, text and icons. For a standalone toolbar, also
check that the buttons still work and wrap within the available width.
