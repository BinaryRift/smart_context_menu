# Position the menu and preview

## Check the anchor first

The menu measures the wrapped widget when it opens. A button can open
the menu for a whole card. Right-clicking either end of that card uses
the same bounds. The controller takes no pointer coordinates.

By default the widget's center determines whether the menu lines up with its left
edge, center or right edge. If a right-aligned bubble gets a centered
menu, check for a full-width row inside `child`. Put the menu around the
bubble inside the row. Near a screen edge the panel can shift inward.

To align only the menu, set `menuAlignment` on `SmartContextMenuConfig`.
For example, `base.copyWith(menuAlignment: SmartContextMenuAlignment.center)`
centers a narrow menu under the preview. Use `SmartContextMenuAlignment.left`
or `SmartContextMenuAlignment.right` for a physical edge, or
`SmartContextMenuAlignment.auto` to restore automatic positioning.
The preview and `header.previewAlignment` keep following the widget.

## Change the spacing or size

Use the existing `SmartContextMenuConfig` as `base`, or read
`SmartContextMenuTheme.of(context).config` when the menu inherits its config.
Pass the result to that menu's `config`. Distances are in logical pixels.

| Request | Setting |
| --- | --- |
| Bring the actions closer to the preview | Reduce `menuGap` (default 12). Padding inside `child` appears in the snapshot too. |
| Leave more room at the screen edges | Adjust `screenPadding` (default 16 on each side). It adds to the safe area. |
| Widen the panel | Increase `menuWidth` (default 250). The panel narrows to fit between the side insets. |
| Limit a long list | Set `menuHeightFactor` (default 0.6). It caps the panel at a fraction of the screen height. Short menus keep their natural height. |

For example, leave 8 pixels below the preview and let the panel occupy
up to half the screen.

```dart
final config = base.copyWith(menuGap: 8, menuHeightFactor: 0.5);
```

## Explain movement and scrolling

The panel opens below the preview. Near the bottom of the screen the
preview moves up just enough to make room. A header above the preview
can also push it down near the top.

When a tall submenu closes, the shorter parent stays under the finger
by default. Use `base.copyWith(moveBackDown: true)` to let the preview
return toward the original widget as the panel shrinks. This applies
when the combined content fits without scrolling.

- **Long list.** Excess actions scroll inside the panel. Lowering
  `menuHeightFactor` makes fewer actions visible at once.
- **Tall preview.** If the header, preview, gap and panel together
  exceed the available height, they share an outer scroll view. The
  menu scrolls into view on opening. Drag down on the preview to
  reveal content above it. A pinned header can stay visible.

Open the same menu near both edges of a narrow screen. Check the gap
and width, enter a long submenu, scroll to the last action and return.
Compare the preview position before and after returning. Repeat with
a tall preview to check that both the top of the preview and the last
action are reachable.
