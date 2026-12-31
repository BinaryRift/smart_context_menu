# Check a menu on a device

Record the app screen, menu trigger, OS, locale, text size, theme and
screen reader. Use a disposable record or a test callback for actions
that change data. For a specific bug, repeat the reported interaction
first. Run the relevant checks below on the platforms in scope.

## VoiceOver on iPhone and TalkBack on Android

1. Focus the original widget. Verify that normal activation performs its
   usual action once. Open the menu using the screen reader's long press
   gesture or the app's explicit button. In manual mode use the app's
   trigger. On iOS verify that the action works independently of whether
   a custom long press hint is spoken.
2. Move forward and backward one control at a time. Listen for the menu
   name. Check the app's header controls, the preview if actionable and
   the menu items. Try the preview on a separate pass. It should invoke
   the intended action once after closing. A passive snapshot adds no stop.
3. Visit a disabled action, a destructive action and a row of reactions.
   The disabled item has no activation. Confirm that each reaction has a
   distinct name and activates the matching choice. Check that the emoji
   does not repeat the label. Try any independent nested button separately.
4. Enter two submenu levels. Listen for each current name. Check that
   Back appears once before the list, including in an RTL locale. Scroll
   a long list and try Back. Confirm the parent actions return and those
   from the previous level disappear.
5. Reopen the deepest level. With focus on a menu action, try the two-finger
   scrub with VoiceOver or system Back with TalkBack. Record which level
   remains after each gesture. Expect one level per dismissal and closure
   at the root. Repeat with outside dismissal and swipe back disabled
   if the app uses those settings. Dismissing an enabled background or
   calling `controller.close()` closes the whole menu.
6. Delay a load, fail it, then retry. Check the loading announcement,
   the error and the available retry action. Repeat with an empty result.
   For paging, stay on an earlier item as a page arrives and check where
   focus lands. Verify the app can still activate the intended item.
7. Cancel and reopen. Check that the original trigger is reachable, no
   action ran on cancellation and no old menu controls remain in traversal.

## Text size, contrast and targets

- Try the narrowest supported screen with large system text and a long
  translation. Check actions, Back, retry, header controls and nested
  buttons. Look for overflow, clipping and indistinguishable truncated
  labels. Check the entire action through the screen reader too.
- Measure each actionable node after layout. The available width may be
  smaller than `menuWidth`. Account for row padding, gaps, dividers and
  unequal cell widths. Check the smallest target with Flutter's
  `androidTapTargetGuideline` or `iOSTapTargetGuideline` where applicable.
  Consider fewer cells per row or a list before reducing text size.
- Compare light and dark themes on a busy background. Check disabled,
  destructive and highlighted states. Reopen with high contrast enabled.
  Built-in Glass falls back to Standard. A custom surface decides its
  own fallback and can return `null` to use Standard. Check the final
  foreground against the rendered background, including the pinned Back
  button while content scrolls underneath it.

Record the expected and observed behavior, including the spoken words,
focus destination or callback that differed. Repeat the failing path
after a fix. Mark checks that require an unavailable device as pending.
