# Upgrade from 1.x to 2.0.0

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
