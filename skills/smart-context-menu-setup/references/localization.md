# Localize menu labels

Read the app's translations in `build` under the intended locale. Use
`SmartContextMenuLabels` for the text the package supplies. Pass localized
titles to the app's actions, submenus and custom content separately.

## Apply the translations

Here `l10n` is the app's localization object and `child` is the section
that shares these labels. Substitute the app's string getters. Keep row
labels short enough for the narrowest cell.

```dart
final base = SmartContextMenuTheme.of(context);
final labels = SmartContextMenuLabels(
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
  config: base.copyWith(labels: labels),
  child: child,
);
```

If a theme already covers the intended menus, update its config there.
An explicit menu `config` replaces the inherited config. Apply
`copyWith(labels: labels)` to that local config too if it should follow
the locale. Replacing `labels` replaces all nine strings. Omitted fields
use English defaults, so preserve existing translations when changing
just one.

## Check which string appears

- Enter a submenu to see `back`. A status without its own title uses
  `loading`, `error` or `empty`. A failed load that offers a tap to retry
  uses `retry`. A standalone `.error()` has no retry action.
- Repeat in a medium row to check `rowLoading`, `rowError`, `rowEmpty`
  and `rowRetry`. Small cells show only the icon or indicator.
- If a status still uses the old language, check its explicit `title`
  or custom `child`. These take precedence over the default text.
  The screen reader label for dismissing the overlay comes from
  `CupertinoLocalizations`, with an English fallback.
- Switch the app's locale and reopen the menu. The menu captures its
  configuration when it opens. Check that the gesture, width and style
  stayed the same.
