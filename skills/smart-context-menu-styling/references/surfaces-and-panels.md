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
| `MediaQuery.highContrastOf(context)` is true at the menu anchor or standalone panel | Standard, even with a ready shader |
| Shader loading fails | Standard. A later opening can retry the load. |
| The shader is still loading when the menu opens | Standard until the menu closes. Reopen to use a ready shader. |
| A native app lacks shader filter support | Standard for menus and standalone panels |
| A native standalone panel supports shader filters and the shader is loading | Standard initially. The panel switches to Glass when ready. |
| A standalone panel outside a menu uses CanvasKit or Skwasm | Standard |
| A web menu cannot capture the page or compose the glass | Standard for the rest of that opening |
| The shader and backdrop are available and high contrast is off | Glass |

## Configure Glass on the web

Starting with 1.3.0, menus on CanvasKit and Skwasm can use Glass even
when `ImageFilter.isShaderFilterSupported` is false. Let the package
select the rendering path. Avoid forcing Standard based on `kIsWeb`.

The menu and its header panels share an image of the underlying Flutter
page. Set `webGlassFrameRate` on the menu config. Preserve the app's other
settings when changing the capture rate.

```dart
final config = base.copyWith(
  webGlassFrameRate: const SmartContextMenuFrameRate.limit(30),
);
```

Use `SmartContextMenuFrameRate.auto` (the default) for each Flutter frame,
`limit(fps)` with a positive integer for a cap, or `once` for one capture
per opening. With `once`, later changes to the page only appear outside
the glass. The setting leaves menu animations and the widget preview alone.
Prefer Skwasm for animated backdrops. CanvasKit can be slower when the page moves.

HTML elements, external video or map textures and separate root overlay
entries may be missing from the image. Glass still uses the available
pixels. If matching those elements matters, offer Standard for that menu.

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
- If Standard ignores the fill, inspect `standardStyle.decoration`. It
  replaces the built-in fill, border and highlight and clips the content.
  Edit that decoration or construct a new `SmartContextMenuStandardStyle`
  with the settings to retain. Passing `decoration: null` to `copyWith`
  keeps the existing decoration.

## Tune the edges and lighting

Check which surface is visible first. On Glass, use a translucent tint
over a patterned background to see how each adjustment affects the edge.

| Design change | Setting |
| --- | --- |
| Dim the bright edge on Glass | Lower `glassStyle.edgeHighlight`. An explicit value replaces the automatic light and dark strengths. |
| Narrow the reflected strip on Glass | Reduce `glassStyle.rimWidth` in logical pixels. Zero hides the rim reflection. |
| Confine distortion to a thinner edge | Reduce `glassStyle.bevelWidth` in logical pixels. The panel geometry limits its actual width. At zero, the center can still magnify. |
| Flatten the whole pane | Set `glassStyle.refraction` to 0 to remove displacement and magnification. Blur and edge highlights have separate controls. |
| Move the light source | Set `lightDirection` separately on `glassStyle` and `standardStyle`. For light from the upper right, use `const Offset(1, -1)`. |

On Standard, the direction affects the built-in edge highlight. The
example above turns it off. To see the effect, set `showEdgeHighlight`
to true and check that a custom `decoration` isn't replacing the edge.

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
opening. A panel with its own style can still use the menu's web backdrop
when Web Glass is active.
For an animated header, pass `animation: header.animation` to the panel
and set `fadeHeaderSlivers: false` on the menu to avoid fading it twice.

## Check the result

Force Standard first, then request Glass over a patterned backdrop on a
supported renderer. Reopen after loading. Enable high contrast and reopen
to check the fallback fill, text and icons. For a standalone toolbar, also
check that the buttons still work and wrap within the available width.
