# Menu surfaces and standalone panels

Use `SmartContextMenu` for a menu that opens from an anchor. Use
`SmartContextMenuPanel` to give an existing widget the same surface.
The app still owns the standalone panel's placement, content and interactions.

## Choose the surface

`SmartContextMenuStyle.surface` requests a surface. The default is
`SmartContextMenuSurface.glass`. Set `SmartContextMenuSurface.standard`
for a consistent Standard appearance while keeping both styles available.
Use `standardStyle.decoration` for a custom fill or border with Standard's
blur, shadows and animation. From 2.0.0, use `SmartContextMenuSurface.custom`
when the app needs its own widget around the panel or its own animation.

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

## Wrap the panel in a custom surface

The `SmartContextMenuSurfaceBuilder` receives one `child` for the entire
stack of menu levels. The package keeps control of width, placement,
gestures and submenu transitions. Wrap `child` once. Returning it unchanged
gives a bare panel. Returning `null` selects Standard for this panel with
the current `standardStyle`, including its decoration and built-in animation.

This example fades a solid panel and its contents together. The app
chooses Standard in high contrast and supplies its usual shadow when
the menu has no explicit shadow setting.

```dart
import 'package:flutter/widgets.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

SmartContextMenuStyle withSolidSurface(
  SmartContextMenuStyle base, {
  required Color fill,
  required BoxShadow shadow,
}) {
  final surface = SmartContextMenuSurface.custom(
    builder: (context, details, child) {
      if (MediaQuery.maybeHighContrastOf(context) ?? false) return null;
      return FadeTransition(
        opacity: details.animation,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: SmartContextMenuTheme.resolveColor(context, fill),
            borderRadius: details.borderRadius,
            boxShadow: [
              for (final s in details.shadows ?? [shadow])
                s.copyWith(color: SmartContextMenuTheme.resolveColor(context, s.color)),
            ],
          ),
          child: ClipRRect(borderRadius: details.borderRadius, child: child),
        ),
      );
    },
  );
  return base.copyWith(surface: surface);
}
```

Use `SmartContextMenuSurfaceDetails` for the current panel.

- `details.style` is the effective style. Use `details.borderRadius` for
  both painting and clipping so a panel's radius override takes effect.
  Keep the shadow outside the clip.
- `details.shadows` carries explicit `menuShadows`. A null value lets the
  surface choose its defaults. An empty list turns shadows off.
- `details.animation` runs from 0 to 1 on opening and back to 0 on closing.
  A standalone panel defaults to a constant 1. Custom output gets no
  automatic panel fade. The builder controls both the effect and the content.

For a third-party glass widget, check effect availability and high contrast
in the builder. Custom surfaces don't start the built-in Glass shader or
web page capture. To vary refraction separately from content opacity, use
an `AnimatedBuilder` with `animation: details.animation` and pass the menu
through its `child` parameter. Read the value inside the animated builder.

## Configure Glass on the web

Starting with 1.3.0, menus on CanvasKit and Skwasm can use Glass even
when `ImageFilter.isShaderFilterSupported` is false. Let the package
select the rendering path. Avoid forcing Standard based on `kIsWeb`.

The menu and its header panels share an image of the underlying Flutter
page. Set `webGlassFrameRate` on the menu config. Preserve the app's other
settings when changing the capture rate. Here `base` is the menu’s local
config or `SmartContextMenuTheme.of(context).config`.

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

## Style both built-in surfaces

Start from the menu's effective style. Pass a translucent tint for Glass
and a readable, opaque fill for Standard from the app's current palette.
This example softens the refraction and removes the Standard edge highlight.
Omit `surface` to preserve the app's selection.

```dart
import 'package:flutter/widgets.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

SmartContextMenuStyle menuSurfaces(
  SmartContextMenuStyle style, {
  required Color glassTint,
  required Color panelFill,
  SmartContextMenuSurface? surface,
}) {
  return style.copyWith(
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
To match a menu with a local style, pass the same `SmartContextMenuStyle`
to the panel's `style`.

In a menu header, omit `style` to share the surface selected for that
opening. A panel with its own style can still use the menu's web backdrop
when Web Glass is active.
Each header panel invokes the custom builder independently. Pass
`animation: header.animation` to animate it on the header's schedule.
If the surface already fades its content, set `fadeHeaderSlivers: false`
on the menu and animate any other header slivers separately.

## Check the result

For a custom surface, open a submenu and go Back. Check the clip as the
panel resizes and the Back button's contrast against the fill. Its
background defaults to `standardStyle.color` on custom surfaces. Use
`backButtonStyle` to override it. Exercise the builder's fallback and
check the first and last frames of the menu and any header panels.

Force Standard first, then request Glass over a patterned backdrop on a
supported renderer. Reopen after loading. Enable high contrast and reopen
to check the fallback fill, text and icons. For a standalone toolbar, also
check that the buttons still work and wrap within the available width.
