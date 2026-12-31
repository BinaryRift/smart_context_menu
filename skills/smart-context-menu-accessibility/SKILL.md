---
name: smart-context-menu-accessibility
description: >-
  Use when auditing or fixing accessibility in Flutter apps using
  smart_context_menu, or writing semantics tests for their menus.
  Diagnose missing or repeated VoiceOver and TalkBack labels, merged
  reactions, focus order, inaccessible actions, large text and contrast.
---

# Smart Context Menu — Accessibility

Find the affected `SmartContextMenu` in the app. Follow its trigger, item
builders, labels and theme back to the code that owns them. Check the
resolved package in `.dart_tool/package_config.json`. The behavior below
describes 2.0.0. A path or Git dependency may expose different APIs under
the same version number.

For a specific symptom, reproduce the shortest failing interaction. For
an audit, follow the user from the original widget through selection or
cancellation and back. Include a second menu instance if a shared wrapper
appears to be the cause. For a review, report findings with locations,
impact and a proposed fix. When asked to fix, preserve the app's gestures,
callbacks, visible content and dismissal rules.

## Find the source of the problem

Inspect the semantics tree at the failing step. Compare the node's label,
value, hint, role, enabled state and actions with what the user can do.
One node can contain several lines of text. Count independent actions
and try each one before deciding that a row is accessible.

| Symptom | What to check |
| --- | --- |
| The card opens the wrong action | In `automatic` mode with items, the menu supplies long press and the child keeps tap. Check for an extra tap handler on a wrapper. In `manual` mode the app must expose its own accessible trigger, such as a labeled More button that calls `open()`. |
| A reaction is silent or read twice | Use one item per cell of `.row()`. A `small` cell with `leading` still uses `title` as its label. Remove a duplicate `Icon.semanticLabel` or wrap just the decorative emoji in `ExcludeSemantics`. Check for a surrounding `MergeSemantics`. |
| A custom action has no name | `customBuilder` replaces the default content. Supply text or a semantic label in the builder. The menu supplies the button role and tap for an actionable item. Give independent controls their own nodes. |
| The preview or toolbar repeats the card | The snapshot is skipped unless `onPreviewTap` is set. Label that single action with `previewSemanticLabel`. Put interactive controls in `headerSliversBuilder` and label them individually. |
| The wrong level receives focus | Check the root name, the opening item's `title` and the current level's actions during transitions. Back precedes the list in both text directions. Check for extra route semantics added by an app wrapper. |
| A retry is silent or starts the wrong request | Loading and error items are live regions. The default retry combines error and action. Label custom status content. A standalone `.error()` is passive. Let a retryable loader throw and verify the requested page and retained items. |

### Preserve independent actions

For example, the app may offer a Details button inside a download item.
Keep the item's own name in the builder and give the nested control its
own boundary. Here the app supplies both translated labels and callbacks.

```dart
import 'package:flutter/widgets.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

SmartContextMenuSimpleItem downloadItem({
  required String downloadLabel,
  required String detailsLabel,
  required VoidCallback download,
  required VoidCallback showDetails,
}) {
  return SmartContextMenuItem.simple(
    onTap: download,
    customBuilder: (_, _) => Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [
        Text(downloadLabel),
        Semantics(
          container: true,
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: showDetails,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              child: Center(widthFactor: 1, child: Text(detailsLabel)),
            ),
          ),
        ),
      ],
    ),
  );
}
```

`Wrap` lets Details move to a new line when text grows. Activate Details
and check that Download never fires. Then activate Download and check that
only its callback runs. If the nested control already exposes a separate
labeled button, keep its existing semantics.

## Trace unexpected English labels

Inspect `labels` on the menu and the nearest `SmartContextMenuTheme` that
provides them. An explicit `SmartContextMenuLabels` replaces the group.
Use `copyWith` on the effective labels for a partial change. Omitted
translations default to English. The app supplies its own action titles.

- `showMenuHint` describes the automatic long press. TalkBack supports this
  hint. VoiceOver on iOS ignores it. Keep the child's tap available.
- `menu` names the root. `submenu` and `preview` supply fallbacks for a
  missing or blank submenu title and tappable preview label respectively.
- Check `submenuHint` and `destructiveHint` together on destructive submenus.
  Check `barrierDismissLabel` when outside dismissal is enabled.
- Check `back` and the loading, error, retry and empty strings. Cells use
  `rowLoading`, `rowError`, `rowRetry` and `rowEmpty` even in icon-only rows.

## Verify the change

For widget tests, adapt [the runnable Flutter tests](references/menu_semantics_test.dart)
to the app's widget and locale. Put the file under `test/` in a Flutter app
with `flutter_test` and run `flutter test test/menu_semantics_test.dart`.
The fixture uses the public package API and disables haptics for the test.

- `testWidgets` enables semantics by default. To simulate enabling a screen
  reader mid-session, use `semanticsEnabled: false`, call `tester.ensureSemantics()`
  after opening, pump a frame and dispose the handle in `finally`.
- Check nodes with `matchesSemantics`. Use `tester.semantics.tap`, `longPress`
  and `dismiss` to exercise real callbacks. Check the selected record, call
  count and resulting level. Inspect `simulatedAccessibilityTraversal()`
  for order, separate cells and stale actions during transitions.
- Dismissing an item or status returns one submenu level, then closes the
  root. Test this even when `barrierDismissible` and `enableSwipeBack` are
  false. Dismissing an enabled barrier or calling `controller.close()`
  closes all levels.
- The snapshot needs real time. Allow bounded `runAsync` waits between
  frames. Use controlled futures and finite pumps while a spinner animates.
  For page failures, verify requests for pages 1, 2, 2 and a single copy
  of each earlier item.

For VoiceOver, TalkBack, large text, contrast or touch targets, follow the
[device checks](references/device-checks.md). Report automated results
separately from observed speech and focus. Identify any untested platforms
and give the shortest remaining reproduction steps.
