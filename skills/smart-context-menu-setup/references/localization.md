# Localize menu labels

Read the app's translations in `build` under the intended locale. Use
`SmartContextMenuLabels` for the text the package supplies. Pass localized
titles to the app's actions, submenus and custom content separately.

## Apply the translations

Here `l10n` is the app's localization object and `child` is the section
that shares these labels. Substitute the app's string getters. Keep row
labels short enough for the narrowest cell.

```dart
final labels = SmartContextMenuLabels(
  showMenuHint: l10n.showMenu,
  menu: l10n.contextMenu,
  submenu: l10n.submenu,
  preview: l10n.preview,
  barrierDismissLabel: l10n.dismissMenu,
  destructiveHint: l10n.destructiveAction,
  submenuHint: l10n.opensSubmenu,
  back: l10n.back,
  retry: l10n.retry,
  loading: l10n.loading,
  error: l10n.couldNotLoad,
  empty: l10n.noItems,
  rowLoading: l10n.loadingShort,
  rowError: l10n.errorShort,
  rowRetry: l10n.retryShort,
  rowEmpty: l10n.emptyShort,
);
return SmartContextMenuTheme(
  labels: labels,
  child: child,
);
```

Set `labels` on an existing theme or directly on one menu. A local
`config` or `style` still inherits these translations. An explicit
`labels` replaces the whole group and omitted fields default to English.
To change one translation use the existing labels, for example
`SmartContextMenuTheme.of(context).labels.copyWith(back: l10n.back)`.

## Check which string appears

- In automatic mode, check `showMenuHint` on the long press with TalkBack.
  VoiceOver on iOS ignores this hint. The target uses `menu` if it has
  no label or value.
- Screen readers use `menu` for the root and the opening item's `title`
  for a submenu. A missing or blank title falls back to `submenu`.
- Give a tappable preview a localized `previewSemanticLabel` next to
  `onPreviewTap`. A missing or blank label falls back to `preview`.
  Without a tap handler the snapshot is skipped.
- Enter a submenu to see `back`. A status without its own title uses
  `loading`, `error` or `empty`. A failed load that offers a tap to retry
  uses `retry`. A standalone `.error()` has no retry action.
- Repeat in a medium row to check `rowLoading`, `rowError`, `rowEmpty`
  and `rowRetry`. Small cells show only the icon or indicator.
- Check the screen reader label of the default submenu spinner (`loading`)
  and retry button (`error` followed by `retry`). Cells use `rowLoading`,
  `rowError` and `rowRetry`, including in small rows.
- If a status still uses the old language, check its explicit `title`
  or custom `child`. These take precedence over the default text.
- Check the screen reader action for dismissing the overlay. It uses
  `barrierDismissLabel` (default `Dismiss`) when `barrierDismissible` is
  true. The package does not read the app's Cupertino localizations.
- Check `submenuHint` on items that open submenus and `destructiveHint`
  on destructive actions. A destructive submenu uses both hints.
- Switch the app's locale and reopen the menu. The menu captures its
  configuration when it opens. Check that the gesture, width and style
  stayed the same.
