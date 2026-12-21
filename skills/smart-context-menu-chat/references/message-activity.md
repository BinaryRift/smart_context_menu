# Combine views and reactions

Use one activity submenu when the user wants to see **everyone who
viewed a message**, including people who didn't react. For a list of
reactions alone, use [Reactions](message-reactions.md).

## Add the item to the existing menu

Adapt [message_activity.dart](message_activity.dart) to the app's models.
Call `messageActivityItem` when building the message's actions. Store the
result in `activity` and include `?activity` in the `items` list. The example
returns null for incoming messages or when the app denies access to
viewer details. Keep the reaction picker independent of this permission.

Pass the effective menu style, localized labels and a builder for a
small, noninteractive circular avatar. Bind both loaders to the same
stable message ID. Pass functions so no request starts for a hidden item.

## Choose when to load

- With a ready `summary`, the item is a `.pagingSubmenu()` immediately.
- With only `loadSummary`, `.async()` fetches the totals when the item
  appears and returns the same `.pagingSubmenu()`. A failed request
  can be retried. With neither input the item is omitted.
- Both paths wait until the user enters the submenu to call `loadViewers`.
  The first cursor is null. Return only the new viewers and pass a null
  `nextCursor` at the end. Let page failures propagate for in-place retry.

## Keep the counts and list consistent

Count distinct viewers and the subset who reacted. For three viewers
with no reactions, show “Seen by” with 3 on the right. If one person
left two reactions, `reactedLabel(1, 3)` should still read “1/3 reacted”.
Supply a few reactor IDs with the summary for up to three overlapping
avatars. Leave the list empty if the summary contains only counts.

Return one entry per viewer. Order people who reacted first **before**
paginating, with a stable tie-breaker such as user ID. Sorting each
page separately can put a reactor below people who only viewed the
message. Use the same snapshot for totals and pages if the API supports it.

## Render the details

“Seen by” uses the standard submenu layout. With reactions, the parent's
`customBuilder` replaces that layout, including the chevron, to leave
room for the label and avatars. The menu still handles taps and padding.

`MessageViewerTile` uses `customBuilder` for the name and a second line
with the app's localized viewing date and time. The heart indicates a
reaction. The timestamp still refers to the view. Pass one representative
emoji per person or null. Entries are read-only by default.

Check zero views, views without reactions and several reactors. Try long
names and large text. Verify that opening a different message changes the
summary and that retrying a page keeps each viewer in the list once.
