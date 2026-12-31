# Upgrade from 1.x to 2.0.0

## Separate behavior, appearance and translations

Start with shared settings, wrappers and helper return types. Move `style`
and `labels` out of the `SmartContextMenuConfig` constructor and its
`copyWith`. Pass the three groups separately to `SmartContextMenu` or
`SmartContextMenuTheme`. Use `SmartContextMenuThemeData` for stored
presets containing several groups.

| 1.x | 2.0.0 |
| --- | --- |
| `SmartContextMenuTheme.of(context)` as a config | `SmartContextMenuTheme.of(context).config` |
| `SmartContextMenuTheme.maybeOf(context)` as a nullable config | `SmartContextMenuTheme.maybeOf(context)?.config` |
| `theme.copyWith(menuWidth: 280)` | `theme.config.copyWith(menuWidth: 280)` |
| `theme.style`, `theme.labels` after a theme lookup | Keep both reads on the returned theme data |

The theme widget now delegates inheritance to an internal widget. Use
`of` or `maybeOf` for lookups. A local config used to replace the style
and translations too. Check whether each caller intended that reset.
For example, keep the inherited gestures and change the
width, surface and dismissal label in a build method. Here `l10n` provides
the app's translations.

```dart
final theme = SmartContextMenuTheme.of(context);
return SmartContextMenu(
  config: theme.config.copyWith(menuWidth: 280),
  style: theme.style.copyWith(surface: SmartContextMenuSurface.standard),
  labels: theme.labels.copyWith(barrierDismissLabel: l10n.dismissMenu),
  items: items,
  child: child,
);
```

Each supplied group replaces that group. For an intentional reset, pass
`const SmartContextMenuStyle()` or `const SmartContextMenuLabels()`.
The default theme constructor also inherits omitted brightness and
color resolver settings. Use `SmartContextMenuTheme.fromData(data: preset,
child: child)` for a complete replacement. Null arguments to the data's
`copyWith` keep existing values.

## Connect the app theme and locale

The package still supports Flutter 3.32 and Dart 3.8. Keep the app's UI
imports. Remove `CupertinoUiCompatibilityBridge` only if no other consumer
needs it. Preserve any existing app builder and navigator.

- A plain `WidgetsApp` can use system brightness. In a Material app with
  a theme switch, use `brightness: Theme.brightnessOf(context)` inside
  the app builder. Read screen-specific overrides below the local theme.
- For Cupertino apps, take both brightness and the resolver from the
  app's own Cupertino library. Here `l10n` is the current localization
  and `labels` contains the existing menu translations.

```dart
return SmartContextMenuTheme(
  brightness: CupertinoTheme.brightnessOf(context),
  colorResolver: CupertinoDynamicColor.resolve,
  labels: labels.copyWith(barrierDismissLabel: l10n.dismissMenu),
  child: child!,
);
```

- The barrier action defaults to `Dismiss` regardless of locale. Translate
  it explicitly. It is available when `barrierDismissible` is true.
- Translate `showMenuHint` for the long press in automatic mode. TalkBack
  supports it. VoiceOver on iOS ignores it.
- Translate `submenuHint` and `destructiveHint` for screen readers.
  System Back now leaves one submenu at a time, as does dismissing a
  focused menu item. Use `controller.close()` to close all levels at once.
- Translate `menu`, `submenu` and `preview` on `SmartContextMenuLabels`.
  A submenu uses its item's title when available. For a tappable snapshot,
  name the action with `previewSemanticLabel` alongside `onPreviewTap`.
- Loading and error items are live regions. Give custom status children
  accessible labels. Update semantics tests for the default retry button
  to expect both the error and the action, including in row cells.
- For two variants, replace `CupertinoDynamicColor.withBrightness` with
  `SmartContextMenuDynamicColor(color: light, darkColor: dark)`.
  Its `withValues(alpha: …)` changes both variants. Keep the app resolver
  for other colors, including platform colors with additional variants.
  In custom widgets use `SmartContextMenuTheme.resolveColor(context, color)`
  with the builder's context. Direct channel reads use the light variant.
- Switch brightness in an open submenu. Check the preview, header, colors
  and scroll position. Reopen after changing config, surface, style or
  translations. The menu keeps those choices for the current opening.

## Check custom widgets and tests

The overlay provides a `DefaultTextStyle` with a platform font. Check
line breaks and heights if the app used Material 2 or customized
`bodyMedium`. Set the desired font in `style.titleStyle` and style header
and custom text locally. A widget that needs a Material ancestor can
supply one inside its builder.

```dart
return Material(
  type: MaterialType.transparency,
  child: InkWell(onTap: showDetails, child: const Text('Details')),
);
```

The built-in spinner replaces `CupertinoActivityIndicator`. Check loading
states through user-visible content or a keyed custom indicator. Keep
existing `statusStyle.loadingIndicator` overrides. Update tests that locate
the old overlay by its Material ancestor or expect an automatic barrier
translation.

## Opening and headers

- Rename `longPress` to `automatic` on `SmartContextMenuActivationMode`,
  including switch cases. Check persisted enum names if the app saves
  `.name`. The default supports long press, secondary click and opening
  from code. Keep `manual` for code-only opening.
- In `headerSliversBuilder`, change `header.alignment` to
  `header.previewAlignment`, including reads of `.x` for animation origins.
  Keep Flutter's `Align(alignment: ...)` argument. The header follows the
  preview even when `menuAlignment` moves the menu to another edge.
- On `SmartContextMenuPanel`, rename the `opacity` argument and property
  to `animation`. For example, pass `animation: header.animation` and
  keep `fadeHeaderSlivers: false` on the menu. Flutter's `FadeTransition`
  still takes `opacity`.

## Menu surfaces

`SmartContextMenuSurface` is now a class. Keep existing uses of
`SmartContextMenuSurface.glass` and `SmartContextMenuSurface.standard`.

- Replace `SmartContextMenuSurface.values` with an explicit list of the
  surfaces the app offers.
- If the app persisted `.index` or `.name`, map `0` or `'glass'` to
  `.glass` and `1` or `'standard'` to `.standard`. Use stable app-defined
  keys for new choices and reconstruct custom builders in the app.
- Add a default branch to switches over the two constants to handle
  `SmartContextMenuSurface.custom(builder: ...)`. The builder can return
  `null` to use the current `standardStyle` for one panel.

## Style fields

Only move fields that belong to `SmartContextMenuStyle`. Use the paths
below for reads. For constructor arguments, group settings in one
`SmartContextMenuStandardStyle`, `SmartContextMenuBackButtonStyle` or
`SmartContextMenuStatusStyle` per group.

| 1.x | 2.0.0 |
| --- | --- |
| `menuColor` | `standardStyle.color` |
| `borderColor` | `standardStyle.border.color` |
| `menuDecoration` | `standardStyle.decoration` |
| `menuBlur` | `standardStyle.blur` |
| `backButtonBlur` | `backButtonStyle.blur` |
| `backButtonBorderRadius` | `backButtonStyle.borderRadius` |
| `backButtonColor` | `backButtonStyle.foregroundColor` |
| `backButtonTitleStyle` | `backButtonStyle.titleStyle` |
| `backIcon` | `backButtonStyle.icon` |
| `statusTitleAlign` | `statusStyle.titleAlign` |
| `errorIcon` | `statusStyle.errorIcon` |
| `retryIcon` | `statusStyle.retryIcon` |
| `emptyIcon` | `statusStyle.emptyIcon` |
| `loadingIndicator` | `statusStyle.loadingIndicator` |
| `loaderVerticalPadding` | `statusStyle.loaderVerticalPadding` |
| `separatorHeight` | `separatorThickness` |

Rename `SmartContextMenuDefaults.separatorHeight` to
`SmartContextMenuDefaults.separatorThickness` too. Keep other constants
such as `SmartContextMenuDefaults.menuColor` and `.backIcon`. If both
separator names were supplied, the old precedence was
`separatorThickness ?? separatorHeight`.

## Preserve overrides

An explicit `backButtonBlur: null` in a constructor becomes
`SmartContextMenuBackButtonStyle(blur: null)`. Omitting it enables blur.
In `copyWith`, null keeps the current value. Update each existing group
once so a local change preserves the rest of the theme.

For example, given a `SmartContextMenuStyle` named `style` with a
configured border and a `Color` named `color`, update the border and
Back foreground together.

```dart
final updated = style.copyWith(
  standardStyle: style.standardStyle.copyWith(
    border: style.standardStyle.border.copyWith(color: color),
  ),
  backButtonStyle: style.backButtonStyle.copyWith(foregroundColor: color),
);
```

Copying a border preserves its width, stroke alignment and disabled
state. When the old `borderColor` **created** a border, use
`border: BorderSide(color: color)` instead. For a nullable constructor
color, pass `null` when absent. In 2.0.0 both an omitted border and an
explicit `BorderSide.none` read back as `BorderSide.none`. Check where
the style was created before choosing how to update it.

## Check the affected menus

- Keep the selected surface. Standard settings also apply when Glass
  falls back to Standard. Check both paths if the app uses Glass.
- For apps coming from before 1.2.0, check the switch to Glass by default.
  To retain the earlier appearance, consider `SmartContextMenuSurface.standard`,
  `backgroundBlur: SmartContextMenuBlur.medium` and a Standard style with
  `border: BorderSide(color: SmartContextMenuDefaults.borderColor)` and
  `showEdgeHighlight: false`.
  Preserve explicit app choices. For 1.2.x, check Glass shadows, which
  became opt-in in 1.3.0.
- Exercise the original triggers and check header placement with a
  different menu alignment. Open a submenu and verify Back, separators
  and any customized loading, empty and error states.
