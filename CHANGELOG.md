## 2.0.0 (unreleased)

* Add the [Accessibility skill](skills/smart-context-menu-accessibility/SKILL.md)
  for auditing and fixing menus in Flutter apps. It includes runnable
  semantics tests and a guide to checking menus with VoiceOver and TalkBack.
* Add a localized long press hint in automatic mode and remove the extra
  tap action from the screen reader controls. The child keeps its own tap
  action and hint. Set `SmartContextMenuLabels.showMenuHint` to translate
  “Show menu”. VoiceOver on iOS ignores this hint.
* Expose the menu and its submenus as named screens to screen readers.
  Translate `SmartContextMenuLabels.menu`, `submenu` and `preview`. Set
  `previewSemanticLabel` alongside `onPreviewTap` to name the preview action.
  Screen readers skip passive snapshots and items on outgoing levels.
  They reach Back before the submenu items in both text directions.
* Mark loading and error items as live regions for screen readers. Label
  the default submenu spinner and announce failed loads with the retry action.
* System Back now returns one submenu level at a time and closes the menu
  at the root. Screen readers can dismiss the current level from an item.
  Translate the submenu hint with `SmartContextMenuLabels.submenuHint`.
* Expose menu actions and individual row cells as buttons to screen readers.
  Disabled buttons have no tap action. Translate the hint for destructive
  actions with `SmartContextMenuLabels.destructiveHint`.
* Build menus with Flutter widgets, without importing Cupertino or Material.
  The minimum remains Flutter 3.32 and Dart 3.8.
* **Breaking change.** Move `style` and `labels` out of `SmartContextMenuConfig`
  and its `copyWith`. Set them alongside `config` on `SmartContextMenuTheme`
  or `SmartContextMenu`. The three groups inherit independently.
  `SmartContextMenuTheme.of` and `maybeOf` now return `SmartContextMenuThemeData`
  and `SmartContextMenuThemeData?`. Read `.config` for behavior and layout.
  Use `SmartContextMenuTheme.fromData` to replace the entire theme.
* **Breaking change.** Follow system brightness by default. Pass the app’s
  brightness to the menu theme if the app overrides it. Use
  `SmartContextMenuDynamicColor` or supply a `colorResolver` for other
  color types, such as `CupertinoDynamicColor.resolve` for Cupertino colors.
  Open menus follow brightness and local inherited themes while retaining
  their surface, config, style and labels.
* **Breaking change.** Translate the barrier action through
  `SmartContextMenuLabels.barrierDismissLabel` (default `Dismiss`).
  The menu no longer reads Cupertino localizations.
* **Breaking change.** Replace the transparent Material in the overlay with
  a platform-aware `DefaultTextStyle`. Specify custom fonts explicitly and
  wrap an `InkWell` in a local `Material`. See [migration examples](README.md#migrating-to-200).
* Use a built-in loading indicator. Custom `statusStyle.loadingIndicator`
  widgets continue to work.

* Wrap the contents of a menu or panel with `SmartContextMenuSurface.custom`.
  The builder receives the panel's corner radius, animation, explicit shadows
  and style. Return `null` to use Standard for that panel.
* **Breaking change.** `SmartContextMenuSurface` is now a class. Keep
  `.glass` and `.standard`, replace enum lookups (`values`, `index`, `name`)
  and handle custom surfaces in exhaustive switches.
* Add the [Upgrade skill](skills/smart-context-menu-upgrade/SKILL.md) for
  updating existing apps, with a guide for moving from 1.x to 2.0.0.
* **Breaking change.** Rename `SmartContextMenuActivationMode.longPress` to
  `automatic`. The default mode still opens the menu on long press, secondary
  click or from code. The `manual` mode still opens it only from code.
* **Breaking change.** Rename `SmartContextMenuHeaderDetails.alignment` to
  `previewAlignment`. It still follows the preview independently of `menuAlignment`.
* **Breaking change.** Rename `SmartContextMenuPanel.opacity` to `animation`.
  In a menu header, pass `animation: header.animation` to the panel.
* **Breaking change.** Remove the deprecated Back and status fields from the
  `SmartContextMenuStyle` constructor, getters and `copyWith`. Use `backButtonStyle`
  and `statusStyle` instead. Both have been available since 1.1.0.
  * Move `backButtonBlur`, `backButtonBorderRadius`, `backButtonColor`,
    `backButtonTitleStyle` and `backIcon` to `SmartContextMenuBackButtonStyle`
    as `blur`, `borderRadius`, `foregroundColor`, `titleStyle` and `icon`, respectively.
  * Move `statusTitleAlign` to `SmartContextMenuStatusStyle.titleAlign`.
    Move `errorIcon`, `retryIcon`, `emptyIcon`, `loadingIndicator` and
    `loaderVerticalPadding` to the same style without renaming them.
* **Breaking change.** Remove the deprecated `separatorHeight` alias from
  `SmartContextMenuStyle` and `SmartContextMenuDefaults`. Use `separatorThickness` instead.
* **Breaking change.** Remove `menuColor`, `borderColor`, `menuDecoration` and `menuBlur`
  from `SmartContextMenuStyle`. Use `standardStyle.color`, `border` (a `BorderSide`),
  `decoration` and `blur` instead.

## 1.3.1

* Bundle a custom icon font for the default submenu and Back arrows and the error,
  retry and empty icons. Both arrows follow the text direction.
* Dispose the menu route if the navigator throws before accepting it.
* Refresh the introduction in both READMEs, document the impact on Android APK
  size and link to the relevant AI Skills throughout the guides.
* Reduce file sizes and fix WebP compression artifacts in the README animations
  for drag-to-select and the sticky reactions bar.

## 1.3.0

* Remove the default shadow from Liquid Glass panels on all platforms. Standard
  panels, including those shown when Glass is unavailable, keep both shadows on
  native platforms and use `Canvas.drawShadow` for a lighter shadow on the web.
  Both surfaces honor explicit `menuShadows` lists. Pass
  `SmartContextMenuDefaults.menuShadows` to restore the original two shadows.
* Set `SmartContextMenuConfig.menuAlignment` to `SmartContextMenuAlignment.left`,
  `.center` or `.right` to align the menu under the preview without moving the
  preview or its header. The default `auto` keeps the existing positioning.
* Keep the preview and menu steady while header slivers expand or collapse.
  The preview moves down only when the header runs out of space above it.
* Reflect the preview's colors along the top edge of a nearby Liquid Glass menu,
  with or without header slivers. The colored highlight stays thin and fades
  gradually around the corners.
* Support Liquid Glass on CanvasKit and Skwasm for menus and their header panels.
  Standalone panels on the web use Standard. Set `SmartContextMenuConfig.webGlassFrameRate`
  to capture the page on each Flutter frame (the default), cap the rate with
  `SmartContextMenuFrameRate.limit(30)`, or capture once per opening with
  `SmartContextMenuFrameRate.once`.
* Update the open menu, its header panels and the widget preview when switching
  between light and dark themes. Keep the previous preview if the widget changes
  size or the new capture fails.
* Add six optional AI Skills for coding assistants. Setup, Items, Styling, Slivers,
  Chat and Migration each include instructions and Dart examples. Install them
  individually or together. See the [README](README.md#agent-skills) for installation
  commands and example prompts.
* The Liquid Glass rim picks up colors from nearby objects outside the panel and beneath
  the glass. The default `glassStyle.rimWidth` is now 4.6 logical pixels, down from 5.8.
* The glass bevel mirrors nearby backdrop details just inside the rim. Set
  `glassStyle.edgeHighlight` to 0 to hide the rim highlight while keeping the inner
  reflection, or `glassStyle.refraction` to 0 to turn off refraction and magnification.
* On both Glass and Standard, pressing an open menu enlarges it slightly until the pointer
  is released or the gesture is canceled. Dragging stretches the menu in the direction of
  the drag and compresses it along the other axis.
* Allow the menu to open again after a failed opening attempt. Release the preview snapshot
  if pushing the menu route fails.
* Link each entry in the item types table to its section in both READMEs.

## 1.2.0

* `SmartContextMenuStyle.surface` selects the surface of the menu. The default,
  `SmartContextMenuSurface.glass`, blurs and refracts the backdrop inside the menu on Impeller
  renderers with shader filter support. The default glass blur uses a sigma of 2 in light mode
  and 1.8 in dark mode. Set `SmartContextMenuGlassStyle.blur` to `SmartContextMenuBlur.none`
  to turn off the glass blur.
  The menu opens as `SmartContextMenuSurface.standard` while the shader loads, if loading
  fails, if shader filters are unsupported, or if high contrast is enabled at the anchor.
  The selected surface stays in place until the menu closes.
* Configure the two surfaces independently with `glassStyle` and `standardStyle`. Both have
  `color`, `border` and `blur`. Set a `BorderSide` to control the border color, width and
  stroke alignment. `standardStyle.decoration` replaces the built-in standard finish.
* Tune the glass rim reflection, refracting bevel and direction of the light with
  `glassStyle.rimWidth`, `glassStyle.bevelWidth` and `glassStyle.lightDirection`.
* Deprecate `SmartContextMenuStyle.menuColor`, `borderColor`, `menuDecoration` and `menuBlur`
  in favor of `standardStyle`. The getters and arguments still configure or expose Standard,
  including during fallback.
* Default dark glass uses a more transparent tint and a softer edge highlight.
  Dark glass reflections inherit some of the glass tint.
* Keep the backdrop steady when a Liquid Glass menu moves or stretches.
* Fix Impeller validation errors when animating Liquid Glass shadows.
* Set `SmartContextMenuBackButtonStyle.highlightColor` to style the pressed and hovered Back
  row independently.
* Set `SmartContextMenuBackButtonStyle.backgroundColor` to customize the pinned Back row's fill.
* Make the default hover highlight more visible in dark mode.
* Standard draws a directional edge highlight by default and its border defaults to
  `BorderSide.none`. Set `standardStyle.border` to add a border, `standardStyle.lightDirection`
  to aim the highlight, or `showEdgeHighlight: false` to switch it off.
* `SmartContextMenuPanel` applies the menu's Glass and Standard surfaces to any widget.
  It can use an explicit style or inherit `SmartContextMenuTheme`. A standalone panel set to
  Glass switches from Standard once the shader is ready. A panel in a menu header can share
  the menu's selected surface, as the example app's reactions bar does.
* `SmartContextMenuStyle.backgroundBlur` is `null` by default. To restore the full-screen
  blur from 1.1.x, set `backgroundBlur: SmartContextMenuBlur.medium`.
* Fix the preview jump and the flash of header content when opening a menu that needs to scroll.

## 1.1.0

* `SmartContextMenuItem.row` shows items side by side as compact cells in one line, as in the
  compact menus of iOS. The cells are items of the other types and keep their actions, states
  and colors. `SmartContextMenuRowSize.medium`, the default, shows the icon above the title,
  and `SmartContextMenuRowSize.small` the icon only. `SmartContextMenuRowFlex` gives a cell a
  larger share of the width. Drag-to-select and cursor hover work across the cells. In a
  submenu, a horizontal drag that starts on a row selects its cells unless `enableSwipeBack`
  is set. A row returned by a page loader carries its own `pagingMetadata`. This is a new item
  type, so keep a `_` case when you switch on items.
* `SmartContextMenuRowStyle`, the `rowStyle` of the style, sets the padding, the gaps, the title
  style and the divider indents of rows. `dividersBetweenChildren` of a row draws vertical
  lines between its cells.
* `SmartContextMenuItemState.rowSize` lets a `customBuilder` fit its content to a cell.
* `SmartContextMenuLabels` has short titles for loading, error and empty cells: `rowLoading`,
  `rowError`, `rowRetry` and `rowEmpty`.
* The menu opens on a right click or a two-finger click on a trackpad in the default
  `longPress` activation mode. Of nested menus, only the innermost one opens. A secondary
  pointer-down handler on the child also runs; a secondary tap handler waiting for release
  can be canceled as the menu opens.
* Menu items highlight on cursor hover on desktop and web, without selecting an action. The
  highlight follows the item under a stationary cursor as the menu scrolls, switches levels
  or resizes. Items are selected with the primary mouse button only.
  `SmartContextMenuItemState.isHovered` tells hover from a press in `customBuilder`.
* `SmartContextMenu.of(context)` opens the menu from its child, for example from a "⋯" button
  in a list row, without a controller. It returns the controller passed to the menu or the
  menu's own one; `SmartContextMenu.maybeOf(context)` returns `null` outside a menu. The
  `manual` activation mode no longer requires a controller.
* `SmartContextMenuBackButtonStyle`, the `backButtonStyle` of the style, sets the look of the
  pinned Back item. Its new `decoration` sets the background and clips the blur to the
  decoration's shape, and `foregroundColor` colors the title and the icon. The fields
  `backButtonBlur`, `backButtonBorderRadius`, `backButtonColor`, `backButtonTitleStyle` and
  `backIcon` of the style remain as deprecated aliases until 2.0.0.
* `SmartContextMenuStatusStyle`, the `statusStyle` of the style, sets the look of loading, error
  and empty items: `titleAlign`, `errorIcon`, `retryIcon`, `emptyIcon`, `loadingIndicator` and
  `loaderVerticalPadding`. The same fields of the style, with `statusTitleAlign` for
  `titleAlign`, remain as deprecated aliases until 2.0.0. A group and its deprecated fields
  cannot be set together.
* `separatorThickness` sets the thickness of a separator band. The old `separatorHeight` name
  remains as a deprecated alias until 2.0.0, in the style and in `SmartContextMenuDefaults`.
* Dynamic colors in `menuShadows` now follow the theme.
* Fixed nested menus: a press on the inner menu no longer shrinks the outer widget too.
* Fixed section titles: a separator with a `child` at the start of a menu, a submenu or a row
  is now shown, since it titles the items after it. Of several separators next to each other,
  the last one with a `child` is shown instead of the first separator. Bands without a `child`
  are shown as before.
* Fixed a controller passed to another menu: it no longer stops working when the menu it
  was passed to before is removed or rebuilt without it.

## 1.0.4

* Fixed static analysis on Flutter 3.50: the package no longer reports the deprecated
  `package:flutter/material.dart` and `package:flutter/cupertino.dart` libraries. Flutter 3.32
  and `CupertinoDynamicColor`s from `package:flutter/cupertino.dart` are still supported.
* The page below the menu no longer plays its exit transition when it was pushed with a plain
  `PageRoute`, such as `PageRouteBuilder` or custom routes of navigation packages.
* The animated GIF is now the first image on pub.dev.

## 1.0.3

* Shortened the package description to fit pub.dev's recommended length and updated
  the displayed package version in the web demo.

## 1.0.2

* Improved the example app with hints for opening menus, tap-to-open files, and visible feedback
  for demo actions and chat reactions.
* Refreshed the pub.dev screenshots and package description to show the light and dark themes,
  drag-to-select, and a reactions bar above a chat message.
* Raised the example app's minimum deployment targets to iOS 15 and macOS 12.

## 1.0.1

* The default menu width is now 250 instead of 280, matching the iOS context menu on iPhone.
  Set `menuWidth: 280` to keep the previous width.
* The web demo now shows Russian instructions and a Russian loading screen with `?lang=ru`.
* Improved the READMEs and API documentation, and added a minimal pub.dev example.
* In RTL, submenus now enter from the left, swipe back moves left, and the default navigation
  chevrons point in the matching direction. The example app has an RTL layout switch.

## 1.0.0

* Initial release: an iOS-style context menu for Flutter.
* Opening: a lifted preview above a blurred background, drag-to-select, opening and closing
  from code with `SmartContextMenuController`, and support for your own `Hero` widgets.
* Positioning: the widget stays in place and moves only as far as needed; long menus scroll
  inside, and tall widgets scroll together with the menu.
* Motion: a liquid stretch under the finger, smooth changes of height, a preview that glides up
  to make room and a swipe back that follows the finger.
* Items: actions, separators, dividers and custom content; static, async and paginated submenus;
  async and listenable items; loading, error and empty states with retry.
* Header slivers above the widget, such as a reactions bar.
* Appearance: light and dark themes, `SmartContextMenuTheme` for the whole app,
  `SmartContextMenuStyle` for colors, text, icons, blur and shadows, and
  `SmartContextMenuLabels` for the strings.
