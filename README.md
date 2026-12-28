# smart_context_menu

**English** | [Русский](README.ru.md)

[![pub package](https://img.shields.io/pub/v/smart_context_menu.svg)](https://pub.dev/packages/smart_context_menu)
[![pub points](https://img.shields.io/pub/points/smart_context_menu)](https://pub.dev/packages/smart_context_menu/score)
[![likes](https://img.shields.io/pub/likes/smart_context_menu)](https://pub.dev/packages/smart_context_menu/score)
[![CI](https://github.com/BinaryRift/smart_context_menu/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/BinaryRift/smart_context_menu/actions/workflows/ci.yml)
[![license: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![live demo](https://img.shields.io/badge/demo-live-8b5cf6)](https://thenothingworks.dev/demo/smart-context-menu/)

Give your Flutter app a context menu that feels native,
[comes alive under your finger](#animations), and looks exactly the way you want.
Built in pure Flutter for mobile, desktop, and the web.

**Easy to customize, down to the last detail.** You have two surfaces at your disposal
— adaptive [Liquid Glass](#liquid-glass) and classic Standard. Both support theming.
You can [style the entire menu or individual items](#appearance) to match your app.
With [`SmartContextMenuPanel`](#reuse-the-surface-with-smartcontextmenupanel),
you can apply the same styling to any widget of your own,
such as a reactions bar above a message.

**Menus of any complexity.** Mix and match [built-in items](#item-types) with your own widgets
to create just about any menu. From a simple list of actions
or a compact toolbar to a Telegram-style chat menu
with an interactive reactions bar, paginated submenus, and live updates.
You get smooth animations and drag-to-select throughout.

**A simple API and ready-to-use [AI Skills](#ai-skills)** make it quick and easy
to build and style a menu or migrate an existing one. To get started,
just wrap your widget in [`SmartContextMenu`](#getting-started) and add a few actions.
Or ask your AI assistant to do it for you.
We even have a [dedicated skill for chat apps](skills/smart-context-menu-chat/SKILL.md) 😉

**[Get started →](#getting-started)** · [Demo →](https://thenothingworks.dev/demo/smart-context-menu/) · [All features →](#features) · [Contents →](#contents)

Requires Flutter 3.32 or later (Dart 3.8)

❤️ If you like the package, give it a thumbs-up 👍 on [pub.dev](https://pub.dev/packages/smart_context_menu)
and a star ⭐️ on [GitHub](https://github.com/BinaryRift/smart_context_menu).
I’d love to hear your feedback and ideas.
[Bug reports](https://github.com/BinaryRift/smart_context_menu/issues) are always welcome, too!
Sending good vibes your way!

<table>
  <tr>
    <td colspan="2" align="center" valign="top">
      <img src="doc/media/open_and_select_themes.webp" width="600" alt="A file menu opens on light Android and a chat menu with reactions opens on dark iOS. A finger drags across the file action row and down the items in both menus">
      <p><b>Drag-to-select</b></p>
      <p>Drag to an action and release to select it.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/files/ui/files_page.dart#L164-L195">File menu with quick actions&nbsp;↗</a> &ensp; <a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/chat/ui/widgets/message_row.dart#L81-L133">Telegram-style menu with reactions&nbsp;↗</a></p>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="doc/media/vertical_menu.webp" width="260" alt="In the light theme, the reactions bar stays pinned as a long message scrolls to reveal a vertical menu.">
      <p><b>Sticky reactions bar</b></p>
      <p>The preview moves up as the bar collapses.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/chat/ui/widgets/message_row.dart#L102-L133">Source code&nbsp;↗</a></p>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="doc/media/toolbars.webp" width="300" alt="The drawing toolbar opens the Shapes submenu. The formatting toolbar toggles italics and changes text alignment.">
      <p><b>Custom toolbars</b></p>
      <p>Switch tools or format text without closing the menu.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/appearance/domain/row_theme_items.dart#L172-L208">Drawing&nbsp;↗</a> &ensp; <a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/appearance/domain/row_theme_items.dart#L24-L78">Formatting&nbsp;↗</a></p>
    </td>
  </tr>
</table>

## Features

**Interaction and motion**

- **Drag-to-select and hover.** Slide across list items and action rows to pick
  one on release. On desktop and web, items highlight under the pointer.
- **Alive under your finger.** The menu grows slightly when you press it.
  As you drag, it stretches toward your finger and the preview follows.
  Both spring back on release.
- **Swipe back.** Drag a submenu back with your finger while the menu smoothly
  takes the height of its parent.
- **Fluid resizing.** The menu smoothly changes height as submenus open or items
  load. See the [animations](#animations).

**Appearance**

- **[Liquid Glass and Standard](#liquid-glass).** Liquid Glass blurs and
  refracts the backdrop, including [on the web](#liquid-glass-on-the-web)
  with CanvasKit or Skwasm. Choose Standard directly or let the menu switch
  to it automatically when Glass is unavailable.
- **Light and dark themes.** When your app switches themes, the open menu,
  its header panels, and the widget preview update together. If the widget
  changes size or a new capture fails, the menu keeps the previous preview.
- **[SmartContextMenuPanel](#reuse-the-surface-with-smartcontextmenupanel).**
  Give your own widgets the menu’s surface, corners, and shadows. For example,
  place a matching reactions bar above a chat message.
- **[Make it your own](#appearance).** Set colors, corners, blur,
  shadows, text, and icons through a shared theme or per menu. You can also
  style individual items.

**Content**

- **Lists and [action rows](#row).** Arrange actions side by side or stack
  them in a vertical toolbar, with or without labels. Mix rows
  with list items, section titles, and dividers. Actions can be tinted,
  destructive, or disabled.
- **[Submenus](#submenu).** Use static, async and paginated submenus
  to show a fixed list, load it on demand, or fetch more items as you scroll.
- **RTL support.** Submenu transitions, swipe back, navigation chevrons, and the
  order of cells in action rows follow the reading direction.
- **Live and async items.** Use [live items](#listenable-item) to
  update an open menu, or [async items](#async-item) for loading,
  empty, and error states with retry.
- **Lazy lists.** Build items as they scroll into view and start loading async
  items only when needed.
- **Your own widgets.** Use [custom item content](#custom-item-content)
  inside the menu or [header slivers](#header-slivers) above the
  preview, where they can stay pinned as you scroll.

**Positioning and preview**

- **[Automatic positioning](#positioning).** By default, the menu aligns with
  the preview based on the widget’s position on screen. Use `menuAlignment`
  to choose the left edge, center or right edge of the preview.
- **Fits the available space.** The preview stays put
  when there’s room and moves only as far as needed. Long menus scroll within
  the available space, and tall previews can scroll together with the menu.
- **Lifted preview with [Hero support](#hero-widgets).** A tap on the
  preview can run its main action, such as opening a photo with a Hero transition.

**Examples and tools**

- **[Example app](example/).** Try the file and chat menus, explore styles
  in Appearance, or test edge cases in Lab.
- **[AI Skills](#ai-skills).** Choose from six optional skills with instructions
  and Dart examples for your coding assistant. For example, use Chat to add
  reactions to a message or Migration to replace an existing menu.

**[Get started →](#getting-started)**

## Contents

- [Why not `CupertinoContextMenu`?](#why-not-cupertinocontextmenu)
- [Getting started](#getting-started)
- [Usage](#usage)
  - [Message menu](#message-menu)
  - [Widget parameters](#widget-parameters)
- [Liquid Glass](#liquid-glass)
  - [Platform support](#platform-support)
  - [Liquid Glass on the web](#liquid-glass-on-the-web)
  - [Configure Glass and Standard](#configure-glass-and-standard)
  - [Reuse the surface with `SmartContextMenuPanel`](#reuse-the-surface-with-smartcontextmenupanel)
- [AI Skills](#ai-skills)
- [Advanced usage](#advanced-usage)
  - [Gestures and nested menus](#gestures-and-nested-menus)
  - [Browser context menu](#browser-context-menu)
  - [Positioning](#positioning)
  - [Item types](#item-types)
    - [Simple item](#simple-item-and-shared-settings)
    - [Submenu](#submenu)
    - [Async submenu](#async-submenu)
    - [Paginated submenu](#paginated-submenu)
    - [Async item](#async-item)
    - [Listenable item](#listenable-item)
    - [Loading item](#loading-item)
    - [Error item](#error-item)
    - [Empty item](#empty-item)
    - [Separator](#separator)
    - [Row](#row)
  - [Opening from code](#opening-from-code)
  - [Header slivers](#header-slivers)
  - [Hero widgets](#hero-widgets)
  - [Configuration](#configuration)
    - [Theme and config](#theme-and-config)
    - [Localization](#localization)
    - [Apps on `cupertino_ui`](#apps-on-cupertino_ui)
  - [Appearance](#appearance)
    - [Item style](#item-style)
    - [Dividers](#dividers)
    - [Back item style](#back-item-style)
    - [Status style](#status-style)
    - [Row style](#row-style)
    - [Custom item content](#custom-item-content)
  - [Design guidelines](#design-guidelines)
- [Animations](#animations)
- [Coming soon](#coming-soon)
- [Additional information](#additional-information)

## Why not `CupertinoContextMenu`?

`CupertinoContextMenu` from Flutter opens a list of actions on a long press only.
This package keeps the long press and adds what apps usually need:

- A right click, a two-finger click on a trackpad and cursor hover on desktop and the web.
- Submenus: static, async or paginated, with swipe back.
- Rows of compact actions side by side, as in the menus of iOS.
- Drag-to-select across the items.
- A liquid stretch that ties the menu to the preview under your finger.
- Smooth height changes, and the preview gliding up to make room as the menu opens.
- Your own slivers above the widget, such as a reactions bar.
- Opening from a button in the widget or from code.
- Full control over the look: one theme for all menus or a config per menu, a style for
  the colors, text, blur and shadows, styles for items and your own item content.
- Full control over the behavior: the width and height of the menu, its distance to the
  widget and the screen edges, haptics, and closing on a tap outside or with swipe back.

[↑ Back to contents](#contents)

## Getting started

Requires Flutter 3.32 or later (Dart 3.8).

Add the package:

```sh
flutter pub add smart_context_menu
```

Or add it to `pubspec.yaml`:

```yaml
dependencies:
  smart_context_menu: ^1.2.0
```

Import the package, then wrap an existing widget in `SmartContextMenu` to give it an
easy-to-use context menu.

```dart
import 'package:smart_context_menu/smart_context_menu.dart';
```

```dart
SmartContextMenu(
  items: [
    SmartContextMenuItem.simple(
      title: 'Say hello',
      onTap: () => debugPrint('Hello!'),
    ),
  ],
  child: const Text('Open my menu'),
)
```

Open the menu with a long press, a right-click, or a two-finger click on a trackpad.
See [Usage](#usage) for a message menu with actions and a tappable preview.

[↑ Back to contents](#contents)

## Usage

### Message menu

This example puts **Copy** and **Delete** in a message’s menu and uses your app’s own
message widget and callbacks. The preview is a snapshot of the child. Use `onPreviewTap`
to handle a tap on the whole preview and open the message. The menu closes first, then
calls `onPreviewTap` once the preview is back in place. Here [`config`](#configuration)
sets the menu width to 280 logical pixels.

```dart
SmartContextMenu(
  config: const SmartContextMenuConfig(menuWidth: 280),
  onPreviewTap: () => openMessage(message),
  items: [
    SmartContextMenuItem.simple(
      title: 'Copy',
      leading: const Icon(CupertinoIcons.doc_on_doc),
      onTap: () => copyMessage(message),
    ),
    SmartContextMenuItem.simple(
      title: 'Delete',
      leading: const Icon(CupertinoIcons.delete),
      isDestructive: true,
      onTap: () => deleteMessage(message),
    ),
  ],
  child: MessageBubble(message),
)
```

The [chat example](https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/chat/ui/widgets/message_row.dart#L55-L92)
uses `onPreviewTap` to open a photo.

### Widget parameters

| Parameter | What it does |
| --- | --- |
| `child` | The widget that opens the menu on long press and is shown as the preview. |
| `items` | The items of the menu, see [Item types](#item-types). |
| `config` | The settings of this menu, see [Configuration](#configuration). |
| `controller` | Opens and closes the menu from outside the child, see [Opening from code](#opening-from-code). |
| `onPreviewTap` | Runs the main action of the child once the menu has closed after a tap on the preview. |
| `headerSliversBuilder` | Builds your slivers above the widget, see [Header slivers](#header-slivers). |
| `fadeHeaderSlivers` | Whether the slivers fade in and out with the menu, `true` by default. |
| `headerSliversDelay` | Shows the slivers later than the menu, no delay by default. |

Customize the surface in [Liquid Glass](#liquid-glass), or see [Advanced usage](#advanced-usage)
for gestures, item types, and configuration.

[↑ Back to contents](#contents)

## Liquid Glass

Liquid Glass is the default menu surface. It blurs and refracts the backdrop inside
the panel. If the shader is still loading or failed to load, the menu uses
Standard until it closes. The same applies when the anchor requests high contrast
(`MediaQuery.highContrastOf(context)`). The menu checks again on each opening.

<img src="doc/media/surface-comparison.webp" width="600" alt="Liquid Glass on the left and Standard on the right, with the same menu over diagonal stripes. Light theme above, dark theme below">

*The same menu in the light and dark themes. The stripes bend along the rim of Liquid Glass.*

### Platform support

The package requires Flutter 3.32.0 or later. In native apps, Liquid Glass requires
Impeller with shader filter support (`ImageFilter.isShaderFilterSupported`).
The menu uses Standard without that support. The desktop versions in the table
show when Flutter made Impeller the default.
[Flutter's Impeller availability matrix](https://github.com/flutter/flutter/blob/3.50.1/engine/src/flutter/impeller/README.md#availability-matrix) · [Impeller defaults](https://docs.flutter.dev/perf/impeller)

| Surface | iOS | Android | macOS | Windows | Linux | Web |
| --- | --- | --- | --- | --- | --- | --- |
| Liquid Glass | ✅ 3.32+ | ✅ 3.32+ | ✅ 3.47+ | ✅ 3.47+ | ✅ 3.47+ | ✅ CanvasKit / Skwasm |
| Standard | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ CanvasKit / Skwasm |

The example's Glass surface was checked on the iOS Simulator and an Android OpenGLES emulator
with Flutter 3.32.0 and 3.47.7. The Glass prototype was checked on macOS with 3.47.7.
The example built for the web on Flutter 3.32.0 and 3.47.7.

### Liquid Glass on the web

Starting with 1.3.0, menus support Glass on CanvasKit and Skwasm without an extra
wrapper. We recommend **Skwasm** for smoother animation. On CanvasKit, a moving
backdrop can lower the frame rate.

The menu and its header panels share one image of the Flutter page. By default,
the image updates on every Flutter frame (`SmartContextMenuFrameRate.auto`).
To reduce the workload, you can limit the capture rate. This example caps it at 30 fps.

```dart
const config = SmartContextMenuConfig(
  webGlassFrameRate: SmartContextMenuFrameRate.limit(30),
);
```

For a static backdrop, use `SmartContextMenuFrameRate.once` to capture the page
only when the menu opens. The page stays live, but a photo that loads later
appears only outside the glass. This setting leaves the widget preview and menu
animations unchanged.

The page image may omit HTML elements, video or maps drawn with external textures,
and separate entries in the root `Overlay`. Glass refracts the available content.
The menu falls back to Standard if it cannot capture the page or draw the glass.

### Configure Glass and Standard

Set `SmartContextMenuStyle.surface` to `SmartContextMenuSurface.standard` to use Standard
on every opening. Configure the two surfaces independently with `glassStyle` and
`standardStyle`. Set `SmartContextMenuConfig.style` for a single menu or put the config
in `SmartContextMenuTheme` to share it with menus in a subtree.

```dart
const style = SmartContextMenuStyle(
  glassStyle: SmartContextMenuGlassStyle(
    color: Color(0x90E1F5FE),
    blur: SmartContextMenuBlur(5),
    refraction: 1.2,
    edgeHighlight: 0.8,
    border: BorderSide(color: Color(0x90388AA0), width: 1.5),
  ),
  standardStyle: SmartContextMenuStandardStyle(
    color: Color(0xFFE1F5FE),
  ),
);
```

**`SmartContextMenuGlassStyle` parameters**

| Parameter | What it does |
| --- | --- |
| `color` | Glass tint. Its alpha sets the opacity. Defaults to the theme-aware `SmartContextMenuDefaults.glassTint`. |
| `blur` | Blurs the backdrop inside the panel before refraction. Defaults to a sigma of `2` in light mode and `1.8` in dark mode. Use `SmartContextMenuBlur.none` to turn it off. |
| `refraction` | Controls edge displacement and magnification. At the default of `1`, nearby details under the glass appear mirrored just inside the rim. Set `0` to disable refraction and magnification. |
| `edgeHighlight` | Controls the rim highlight and its reflected color. Defaults to `1` in light mode and `0.45` in dark mode. Set `0` to hide the highlight while keeping refraction. |
| `rimWidth` | Width of the rim reflection in logical pixels. Defaults to `4.6`. |
| `bevelWidth` | Maximum width of the refracting bevel in logical pixels. Defaults to `24`. |
| `lightDirection` | Direction towards the light. Defaults to `Offset(-0.6, -0.8)`, towards the upper left. |
| `border` | Optional outline. Use a `BorderSide` to set its color, width and stroke alignment. Defaults to `BorderSide.none`. |

**`SmartContextMenuStandardStyle` parameters**

| Parameter | What it does |
| --- | --- |
| `color` | The panel's fill and the default fill of the pinned Back item. Defaults to the theme-aware `SmartContextMenuDefaults.menuColor`. |
| `border` | Optional outline. Use a `BorderSide` to set its color, width and stroke alignment. Defaults to `BorderSide.none`. |
| `blur` | Blurs the backdrop inside the panel. Defaults to `null`. |
| `showEdgeHighlight` | Draws a directional highlight, `true` by default. It uses the width, stroke alignment and opacity of a visible border. With no visible border, it draws a one-logical-pixel highlight inside the outline. |
| `lightDirection` | Places the bright end of the highlight gradient. Defaults to `Offset(-1, -1)`, towards the upper left. `Offset(1, 0)` lights the right edge. |
| `decoration` | Replaces the built-in fill, border and highlight, and supplies the clip for the panel contents. Defaults to `null`. |

The menu's `borderRadius` sets the corner radius for both built-in surfaces. `backgroundBlur`
blurs the whole screen behind either surface. Try the surface settings in **Lab → Liquid Glass**
in the example app.

`standardStyle` also supplies the look when Glass falls back to Standard. The deprecated
`menuColor`, `borderColor`, `menuDecoration` and `menuBlur` still configure Standard.
Use `standardStyle.color`, `border` (a `BorderSide`), `decoration` and `blur` to migrate.

### Reuse the surface with `SmartContextMenuPanel`

Use `SmartContextMenuPanel` to apply the same surface, corner radius and shadows to a widget.
Pass the style from the example above or omit `style` to use `SmartContextMenuTheme`.
On CanvasKit and Skwasm, a standalone panel outside a menu uses Standard.
In native apps with shader filter support, it can switch from Standard to Glass
as soon as the shader is ready.

```dart
SmartContextMenuPanel(
  style: style,
  child: const Padding(
    padding: EdgeInsets.all(12),
    child: Text('Quick actions'),
  ),
)
```

In a menu header, omit `style` to share the menu's surface, including Liquid Glass
on the web. Pass `header.animation` as the panel's `opacity` and set
`fadeHeaderSlivers: false` on the menu to animate the panel's backdrop effects
with the header.

<table>
  <tr>
    <td width="50%" align="center" valign="middle">
      <img src="doc/media/panel-reactions.webp" width="400" alt="Colored stripes scroll behind the pinned Liquid Glass reactions bar and reveal the menu preview below in the dark theme">
    </td>
    <td width="50%" valign="middle">
      <p><b>Liquid Glass reactions bar</b></p>
      <p>Watch the stripes bend as they pass behind the pinned bar.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/core/ui/reactions_bar.dart#L23-L42">Source code&nbsp;↗</a></p>
    </td>
  </tr>
</table>

In the example app, Lab shows a single row of reactions. In Chat, tap the arrow or swipe down on the row to see
more reactions. Tap the arrow again or swipe up on the row to collapse the panel.

[↑ Back to contents](#contents)

## AI Skills

Starting with `smart_context_menu` 1.3.0, the package includes six optional skills.
Each gives your coding assistant instructions and Dart examples for a specific task.
You can install any skill on its own or use several together.

| Skill | Use it for | Example prompts |
| --- | --- | --- |
| [Setup](skills/smart-context-menu-setup/SKILL.md) | Adding a menu to a widget and [configuring its behavior](#configuration) | Add a menu to the article card. Open it only from the More button and keep long press for selection. |
| [Items](skills/smart-context-menu-items/SKILL.md) | Choosing [item types](#item-types) and grouping actions into rows and submenus | Keep the menu open when I tap Download. Show progress in the same item, then change it to Remove Download.<br><br>Stack Reply, Forward, and Copy in a compact column with each icon above its label. |
| [Styling](skills/smart-context-menu-styling/SKILL.md) | [Themes and surfaces](#appearance) | Match the menu in this screenshot and use my app’s colors in dark mode. |
| [Slivers](skills/smart-context-menu-slivers/SKILL.md) | [Widgets above the preview](#header-slivers) | Pin the toolbar above the photo and let the caption scroll with the photo. |
| [Chat](skills/smart-context-menu-chat/SKILL.md) | [Message menus](#message-menu), reactions, and views | Add a context menu and a reactions bar to a chat message.<br><br>For messages I sent, add an Activity submenu. Show who viewed the message and when. If someone reacted, put their emoji next to their name. |
| [Migration](skills/smart-context-menu-migration/SKILL.md) | Replacing an existing menu | Replace `showMenu` with `smart_context_menu`. Keep the selected value and return `null` on cancellation. |

### Install the skills

After [adding the package](#getting-started), run one of the following commands
from your Flutter app’s root. These examples use Codex.
The [`dart run package@` syntax](https://dart.dev/tools/dart-run#run-an-executable-from-a-remote-package)
requires Dart 3.12 or later.

**All six skills**

```sh
dart run skills@1.1.0 get --agent codex --package smart_context_menu --all
```

**Items only**

```sh
dart run skills@1.1.0 get --agent codex --package smart_context_menu --skill smart-context-menu-items
```

To install a different skill, replace `smart-context-menu-items` with the `name` from
its linked `SKILL.md`. For another assistant, replace `codex` with its
[agent name](https://pub.dev/packages/skills#supported-agents), such as `claude` or `cursor`.
Rerun the same command after upgrading the package to update the skills.

### Try a prompt

Start a new session in your app, point your assistant to the widget, and try a prompt
from the table. You can also name the skill explicitly.

> Use `smart-context-menu-items` in `file_tile.dart`. Add a “Move to” submenu that
> loads folders when it opens and disables the file’s current folder.

[See the “Move to” submenu in action](#async-submenu).

[↑ Back to contents](#contents)

## Advanced usage

### Gestures and nested menus

The child keeps its own taps and drags. A long press opens the menu, including when
you hold the primary mouse button on desktop and web. Haptic feedback is available
on supported mobile devices.

The child's secondary pointer-down handler also runs. A secondary tap handler that
waits for release can be canceled as the menu opens. Use `manual` and open the menu
from the child's handler with `SmartContextMenu.of(context).open()` when you need to
coordinate them.

Menus can be nested, for example a photo with its own menu inside a card with a menu.
A long press or a right click on the photo opens only its menu, and anywhere else
on the card opens the menu of the card.

### Browser context menu

On the web, the browser shows its own context menu on a right click as well. Call
`BrowserContextMenu.disableContextMenu()` in your app to hide it across the whole page,
including on text fields.

```dart
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show BrowserContextMenu;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) await BrowserContextMenu.disableContextMenu();
  runApp(const MyApp());
}
```

[↑ Back to contents](#contents)

### Positioning

<img src="doc/media/positioning.webp" width="600" alt="Menus lined up with the left edge, the center and the right edge of a file, and a file row moved up to fit its menu, in the dark theme">

*In the dark theme, the menu is positioned to the left, center or right of the widget. If the widget is low on the screen, it moves up just enough to fit the menu.*

The menu will be shown directly below the pressed widget, which stays in place.
The widget moves up only if the menu and the widget together take up too much space. The widget is moved up by the smallest distance required to fit the menu. 

By default, the widget's position on the screen determines whether the menu lines up
with the left edge, center or right edge of the preview. To center a narrow menu
under the preview wherever the widget is, set `menuAlignment` in `SmartContextMenuConfig`.

```dart
const config = SmartContextMenuConfig(
  menuWidth: 96,
  menuAlignment: SmartContextMenuAlignment.center,
);
```

Use `SmartContextMenuAlignment.left` or `.right` to choose a physical edge. Only the
menu moves. In every mode the menu shifts inward to respect the safe area and
`screenPadding`, then narrows if it still doesn't fit.

[Header slivers](#header-slivers) will be positioned directly above the widget preview. If there is no room for them, the widget (and its menu) is moved down. If the widget, the menu and the slivers together take up too much space, the widget and the menu have priority and the slivers scroll away at the top of the screen.


- **Shorter menus.** If the menu is shorter than before (for instance when leaving a
  submenu), it won't be moved upward but it will stay under the finger, with the parent
  menu starting where the back item was before. You can configure the menu to move back
  down, but not below the original position of the widget using `moveBackDown: true` in
  the [configuration](#configuration) `SmartContextMenuConfig`.

- **Tall widgets.** If the widget and the menu together, even after being moved, are 
  still too tall to fit on the screen, it is possible to scroll both of them together.
  That way, the full content of both the widget and the menu is always reachable.

- **Long menus.** The height of the menu is restricted to a certain fraction of the
  screen (`SmartContextMenuConfig.menuHeightFactor`, default value: 60%), look at [configuration](#configuration).
  The rest of the menu items that do not fit on the screen are scrolled inside the menu.
  Menu items are lazily created when they appear in the visible area.

The menu [configuration](#configuration) also takes two parameters specifying spacing:
- `screenPadding` specifies the distance to the edges of the screen. This adds to the
  safe area (like the status bar or landscape notch)
- `menuGap` specifies the distance between the widget and the menu.

When the menu opens, it records the widget's position and takes a snapshot for the
preview. Switching between light and dark themes takes a new snapshot, including
any changes to the widget's content. If the widget has changed size or the capture
fails, the previous preview stays in place.

If the screen size changes while the menu is open, for example when the phone
rotates or the window is resized, the menu closes without triggering an action,
just like the system menu on iOS.

[↑ Back to contents](#contents)

### Item types

Create items with the method that matches what the item does:

| Method | What it does | Section |
| --- | --- | --- |
| `SmartContextMenuItem.simple` | Runs `onTap`. | [Simple item](#simple-item-and-shared-settings) |
| `SmartContextMenuItem.submenu` | Opens a submenu with `children`. | [Submenu](#submenu) |
| `SmartContextMenuItem.asyncSubmenu` | Opens a submenu and loads its items. | [Async submenu](#async-submenu) |
| `SmartContextMenuItem.pagingSubmenu` | Opens a submenu and loads its items page by page. | [Paginated submenu](#paginated-submenu) |
| `SmartContextMenuItem.async` | Shows a placeholder and replaces it with a loaded item. | [Async item](#async-item) |
| `SmartContextMenuItem.listenable` | Rebuilds from a `Listenable` while the menu is open. | [Listenable item](#listenable-item) |
| `SmartContextMenuItem.loading` | Shows a loading state of an async item, an async or paginated submenu, or a listenable item. | [Loading item](#loading-item) |
| `SmartContextMenuItem.error` | Shows a failed load; tapping it retries when it is the `error` of an async item or an async or paginated submenu. | [Error item](#error-item) |
| `SmartContextMenuItem.empty` | Shows a submenu without items. | [Empty item](#empty-item) |
| `SmartContextMenuItem.separator` | Separates groups of items. | [Separator](#separator) |
| `SmartContextMenuItem.row` | Shows other items as compact cells side by side in one line. | [Row](#row) |

Async items and async or paginated submenus load their data themselves: the menu calls
the loader, shows the loading and error states, and keeps the result until it closes.
A listenable item shows state that your app owns and updates, and rebuilds whenever it changes.

Each method returns its own subtype of `SmartContextMenuItem`, such as `SmartContextMenuSimpleItem`,
so you can `switch` on an item and read the fields of its type. New item types may be added in minor
versions, so keep a `_` case when you switch on items.

#### Simple item and shared settings

Simple items and submenus share these settings:

| Field | What it does |
| --- | --- |
| `title` | The text of the item, in up to `titleMaxLines` lines of the style. |
| `leading` | A widget before the title, usually an icon. |
| `trailing` | A widget after the title; a submenu shows it before its chevron. Not shown in a [row](#row). |
| `isDestructive` | Tints the item with `destructiveColor` of the style. |
| `tintColor` | Tints the item with its own color, see [Item style](#item-style). |
| `isDisabled` | Dims the item; it ignores taps. |
| `titleStyle`, `padding`, `childrenGap` | Replace the settings of the style for this item, see [Item style](#item-style). |
| `customBuilder` | Replaces the content of the item, see [Custom item content](#custom-item-content). |
| `closeOnTap` | Only for simple items: whether the menu closes on tap, `true` by default. |

Icons in `leading` and `trailing` take the title color unless they set their own;
text there takes the style and the color of the title, such as a count before the chevron.

With `closeOnTap: false`, the menu stays open after `onTap`, for example for a toggle.
A simple item without `onTap` only closes the menu; with `closeOnTap: false` as well,
it does nothing: it is not highlighted and ignores taps, for example a row of your own
buttons in `customBuilder`.

Every item has an `id`, generated when none is given. Loaded submenus and items are cached
by it until the menu closes, so ids you set must be unique across the menu and its submenus.
A failed load is not cached: the item loads again when it shows up again, for example after
returning from a submenu, and the submenu loads again when it opens again.

[↑ Back to contents](#contents)

#### Submenu

<table>
  <tr>
    <td width="50%" align="center" valign="middle">
      <img src="doc/media/submenu.webp" width="260" alt="Share opens a submenu with an async submenu inside, the back item and a swipe right go back, in the dark theme">
    </td>
    <td width="50%" valign="middle">
      <p><b>Nested submenus</b></p>
      <p>Open Messages from Share. Tap Back or swipe right to return.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/files/ui/files_page.dart#L197-L235">Source code&nbsp;↗</a></p>
    </td>
  </tr>
</table>

```dart
SmartContextMenuItem.submenu(
  title: 'Share',
  leading: const Icon(CupertinoIcons.share),
  children: [
    SmartContextMenuItem.simple(title: 'Copy link', onTap: () => copyLink(file)),
    SmartContextMenuItem.asyncSubmenu(
      title: 'Messages',
      asyncChildren: () => loadContacts(file),
    ),
  ],
)
```

Tap the back item at the top of the submenu or swipe right in LTR (left in RTL) to return
to the parent menu.
The submenu follows the finger and slides back in place if the swipe is short.
To turn the swipe off, set `enableSwipeBack: false` in `SmartContextMenuConfig`.

[↑ Back to contents](#contents)

#### Async submenu

<table>
  <tr>
    <td width="50%" align="center" valign="middle">
      <img src="doc/media/async_submenu.webp" width="260" alt="Move to shows a loading indicator, then the folders. Work is disabled and the user selects Photos.">
    </td>
    <td width="50%" valign="middle">
      <p><b>Load folders on open</b></p>
      <p>Move to loads all folders. Work is disabled because the file is already there.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/files/ui/files_page.dart#L237-L255">Source code&nbsp;↗</a></p>
    </td>
  </tr>
</table>

The items are loaded when the submenu opens and cached until the menu closes.
While loading, the submenu shows an activity indicator in the middle; pass a
[loading item](#loading-item) as `loading` to show a row with a title instead.
If loading fails or takes longer than `timeout` (10 seconds by default), the submenu
shows an [error item](#error-item) that retries on tap; pass your own as `error`.
If there are no items, it shows an [empty item](#empty-item); pass your own as `empty`.

```dart
SmartContextMenuItem.asyncSubmenu(
  title: 'Move to',
  leading: const Icon(CupertinoIcons.folder),
  asyncChildren: () async {
    final folders = await repository.folders();
    return [
      for (final folder in folders)
        SmartContextMenuItem.simple(
          title: folder.name,
          isDisabled: folder == file.folder,
          onTap: () => move(file, folder),
        ),
    ];
  },
)
```

[↑ Back to contents](#contents)

#### Paginated submenu

<table>
  <tr>
    <td width="50%" align="center" valign="middle">
      <img src="doc/media/paginated_submenu.webp" width="260" alt="A loading indicator appears at the end of the Reactions list, followed by more names and reactions.">
    </td>
    <td width="50%" valign="middle">
      <p><b>Load more reactions</b></p>
      <p>Scroll to the end of Reactions to load the next page.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/chat/ui/message_menu_items.dart#L87-L135">Source code&nbsp;↗</a></p>
    </td>
  </tr>
</table>

The first page is loaded with `initialMetadata`. The last item of each page, a `simple` item,
a separator or a [row](#row), carries the metadata of the next page in `pagingMetadata`; the next
page is loaded when the user scrolls to the end. Leave it `null` on the last page. A row carries
its own `pagingMetadata`: the metadata of its cells does not describe the next page. While a page loads, the
submenu shows `loading` after the loaded items, as an async submenu does. If a page fails to
load or takes longer than `timeout` (10 seconds by default), the submenu shows `error` after
the loaded items, and tapping it loads the page again. If the first page is empty, the submenu
shows `empty`; an empty next page just ends the list.

```dart
SmartContextMenuItem.pagingSubmenu(
  title: 'Reactions',
  initialMetadata: const SmartContextMenuPagingMetadata(limit: 20),
  asyncPagingChildren: (metadata) async {
    final page = await api.reactions(message.id, metadata.page, metadata.limit);
    return [
      for (final (index, reaction) in page.items.indexed)
        SmartContextMenuItem.simple(
          title: reaction.person.name,
          trailing: Text(reaction.emoji),
          pagingMetadata: index == page.items.length - 1 && page.hasMore
              ? metadata.copyWith(page: metadata.page + 1)
              : null,
        ),
    ];
  },
)
```

`SmartContextMenuPagingMetadata` also has `nextCursor` for cursor-based APIs and
`extra` for custom parameters.

[↑ Back to contents](#contents)

#### Async item

<table>
  <tr>
    <td width="50%" align="center" valign="middle">
      <img src="doc/media/async_item.webp" width="260" alt="Seen by changes to 3/24 reacted with three avatars. Tapping the summary opens a list of viewers with view times and reactions. Scrolling loads more viewers, and Back returns to the summary.">
    </td>
    <td width="50%" valign="middle">
      <p><b>Message activity</b></p>
      <p>Seen by updates automatically. Tap the summary to see view times and reactions.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/chat/ui/message_menu_items.dart#L137-L196">Source code&nbsp;↗</a></p>
    </td>
  </tr>
</table>

The placeholder loads its item as soon as it appears. While loading, it shows `loading`,
a `SmartContextMenuItem.loading` with the loading label by default. If loading fails or takes
longer than `timeout` (10 seconds by default), it shows `error`, a `SmartContextMenuItem.error`,
and tapping it loads the item again, see [error item](#error-item).

The loader returns an item that runs an action or opens a submenu, or a `loading`, `error`
or `empty` item, for example `SmartContextMenuItem.empty` when there is nothing to show.

In the chat example, `asyncItem` loads the summary and returns a
[paginated submenu](#paginated-submenu) (`SmartContextMenuItem.pagingSubmenu`).
The submenu loads the first 20 viewers when you open it and the remaining four
when you scroll to the end. When you go back, the menu shows the cached summary.

For a short list, you can load all the names up front and return a regular submenu.
Tapping the count then shows the list without another request.

```dart
SmartContextMenuItem.async(
  loading: SmartContextMenuItem.loading(title: 'Seen by'),
  asyncItem: () async {
    final readers = await api.readers(message.id);
    // A regular submenu, loaded as the menu opens.
    return SmartContextMenuItem.submenu(
      title: 'Seen by',
      trailing: Text('${readers.length}'),
      children: [
        for (final reader in readers)
          SmartContextMenuItem.simple(title: reader.name),
      ],
    );
  },
)
```

A loader can also return a simple item, for example once it has checked access:

```dart
SmartContextMenuItem.async(
  loading: SmartContextMenuItem.loading(title: 'Checking access'),
  error: SmartContextMenuItem.error(title: 'Could not check access'),
  asyncItem: () async {
    final canEdit = await permissions.canEdit();
    return SmartContextMenuItem.simple(
      title: 'Edit',
      isDisabled: !canEdit,
      onTap: () => edit(),
    );
  },
)
```

[↑ Back to contents](#contents)

#### Listenable item

<table>
  <tr>
    <td width="50%" align="center" valign="middle">
      <img src="doc/media/listenable_item.webp" width="260" alt="Download turns into a progress that grows in the open menu, then into Remove Download, in the dark theme">
    </td>
    <td width="50%" valign="middle">
      <p><b>Download progress</b></p>
      <p>Download shows progress, then changes to Remove Download.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/files/ui/files_page.dart#L279-L307">Source code&nbsp;↗</a></p>
    </td>
  </tr>
</table>

Use it when the state of an item lives in your app and can change while the menu is open:
a toggle that keeps the menu open, a counter, or an action that is already running.
The builder runs again each time `listenable` notifies and returns the item to show.
While the item is loading, return `SmartContextMenuItem.loading`: it shows its title with
an activity indicator, as an async item does, and ignores taps.

```dart
SmartContextMenuItem.listenable(
  listenable: downloads,
  builder: () => switch (downloads.stateOf(file)) {
    DownloadState.running => SmartContextMenuItem.loading(
      title: 'Downloading ${downloads.percentOf(file)}%',
    ),
    DownloadState.done => SmartContextMenuItem.simple(
      title: 'Remove Download',
      isDestructive: true,
      closeOnTap: false,
      onTap: () => downloads.remove(file),
    ),
    DownloadState.none => SmartContextMenuItem.simple(
      title: 'Download',
      closeOnTap: false,
      onTap: () => downloads.start(file),
    ),
  },
)
```

Unlike an async item, the state belongs to your app: the item is not loaded once but built
again on every notification. The builder returns a `SmartContextMenuItem.simple`, whose
`onTap` and `closeOnTap` are used, or a `loading`, `error` or `empty` item, which ignore taps.
To retry a failed load of your app from the item, return a `simple` item:

```dart
SmartContextMenuItem.listenable(
  listenable: views,
  builder: () => switch (views.state) {
    ViewsState.loading => SmartContextMenuItem.loading(title: 'Views'),
    ViewsState.failed => SmartContextMenuItem.simple(
      title: 'Try again',
      trailing: const Icon(SmartContextMenuDefaults.retryIcon),
      closeOnTap: false,
      onTap: views.reload,
    ),
    ViewsState.loaded => SmartContextMenuItem.simple(title: 'Views: ${views.count}'),
  },
)
```

The menu does not dispose `listenable`.

Any `Listenable` works: a `ChangeNotifier`, a `ValueNotifier`, several of them combined
with `Listenable.merge`, or a controller of a state management package that implements
`Listenable`, such as `GetxController`, which notifies on `update()` called without ids.
Widgets such as `Obx` or `BlocBuilder` do not help here: an item is data, not a widget,
and its builder runs outside of them. To rebuild the item from a `Stream`, for example
of a Bloc or of a GetX `Rx`, wrap the stream in a `ChangeNotifier`:

```dart
final class StreamListenable extends ChangeNotifier {
  StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
```

Create the adapter next to the state it listens to and dispose it there as well.

[↑ Back to contents](#contents)

#### Loading item

A loading item shows its `title` (the loading label by default) with `leading` and an activity
indicator, and ignores taps. `trailing` replaces the indicator, and `child` replaces the whole
content; text and icons in it take the color of the item. The menu replaces the item once loading
finishes when it is the `loading` of an async item or an async or paginated submenu, or when
a listenable item returns it. Anywhere else it stays until the menu closes.

Loading, error and empty items look alike: the title in the middle, a sign of the state
after it, and `leading` free for your own icon. They do not respond to taps and are not dimmed.
The [style](#item-style) sets their alignment, icons and loading indicator for all menus.

| Item | Title | After the title |
| --- | --- | --- |
| `loading` | loading label | activity indicator |
| `error` | error label | error icon |
| `error` of an async item or submenu | retry label | retry icon |
| `empty` | empty label | empty icon |

Your own `title`, `leading` and `trailing` replace the defaults, and `child` replaces the row.

While a submenu loads, it shows an activity indicator in the middle by default. A `loading` item
you pass is shown as a row; to center your own indicator, pass it in `child`:

```dart
SmartContextMenuItem.asyncSubmenu(
  title: 'Recent files',
  loading: SmartContextMenuItem.loading(
    child: const Center(child: CircularProgressIndicator()),
  ),
  asyncChildren: () => loadRecentFiles(),
)
```

A listenable item can show a loading item for each step of its own work:

```dart
SmartContextMenuItem.listenable(
  listenable: sync,
  builder: () => switch (sync.state) {
    SyncState.checking => SmartContextMenuItem.loading(title: 'Checking'),
    SyncState.syncing => SmartContextMenuItem.loading(title: 'Syncing'),
    SyncState.idle => SmartContextMenuItem.simple(title: 'Sync now', onTap: sync.start),
  },
)
```

[↑ Back to contents](#contents)

#### Error item

<table>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="doc/media/error_item.webp" width="260" alt="Shared files shows Could not load files. Tapping the row loads three PDFs.">
      <p><b>Retry a failed request</b></p>
      <p>Tap the error in Shared files to try loading the files again.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/lab/domain/lab_items.dart#L158-L185">Source code&nbsp;↗</a></p>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="doc/media/empty_item.webp" width="260" alt="In Archive, the loading indicator gives way to No items.">
      <p><b>An empty result</b></p>
      <p>Archive loads successfully. No items means the folder is empty.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/lab/domain/lab_items.dart#L150-L157">Source code&nbsp;↗</a></p>
    </td>
  </tr>
</table>

An error item shows a failed load: its `title` (the error label by default) with the error icon.
As the `error` of an async item, an async or a paginated submenu, it loads again on tap and shows
the retry label and icon unless it has its own `title` and `trailing`. Anywhere else,
for example from the builder of a listenable item, it ignores taps.

A button in `child` handles its own taps, while the rest of the row still retries:

```dart
SmartContextMenuItem.asyncSubmenu(
  title: 'Shared files',
  error: SmartContextMenuItem.error(
    child: Row(
      children: [
        const Expanded(child: Text('Could not load files')),
        CupertinoButton(onPressed: showDetails, child: const Text('Details')),
        // The child replaces the whole row, so add the retry icon yourself.
        const Icon(SmartContextMenuDefaults.retryIcon),
      ],
    ),
  ),
  asyncChildren: () => loadSharedFiles(),
)
```

An error item is shown for a load that throws. For an error your loader recognizes,
such as missing access, catch it and return an item yourself: an `error` item that ignores taps,
or a `simple` item with its own action.

[↑ Back to contents](#contents)

#### Empty item

The [Archive example](#error-item) shows the default empty item.

An async or a paginated submenu without items shows an empty item: its `title` (the empty label
by default) with the empty icon. Pass your own as `empty` and return no items from the loader.
A paginated submenu shows it only when the first page is empty, and a static submenu without
`children` shows the default one. A listenable item can return it too.

```dart
SmartContextMenuItem.asyncSubmenu(
  title: 'Archive',
  // Without it, the submenu shows the empty label, "No items".
  empty: SmartContextMenuItem.empty(title: 'Archive is empty'),
  asyncChildren: () => loadArchive(),
)
```

[↑ Back to contents](#contents)

#### Separator

<table>
  <tr>
    <td width="50%" align="center" valign="middle">
      <img src="doc/media/dividers-separators.webp" width="260" alt="A light menu with inset dividers between Reply, Copy, and Pin, a band above Share, and a Danger zone heading above Delete">
    </td>
    <td width="50%" valign="middle">
      <p><b>Dividers and groups</b></p>
      <p>Lines separate actions. A band and the Danger zone heading mark groups.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/appearance/domain/style_items.dart#L53-L62">Source code&nbsp;↗</a></p>
    </td>
  </tr>
</table>

A separator splits the items into groups. It has no actions and no press highlight,
and drag-to-select passes over it. By default it is a band set by `separatorThickness`
and `separatorColor` in the style; `child` replaces it, for example with a section title.
The old name `separatorHeight` is deprecated; use `separatorThickness` instead.

A band is shown only between items: not at the start or the end of a menu, and several
bands in a row show as one. A separator with a `child` titles the items after it, so it is
also shown at the start of a menu or a submenu, but not at the end. Of several separators
next to each other, the last one with a `child` is shown, or else the first band. So a menu
whose items depend on the user or the content needs no extra checks:

```dart
[
  if (canReply)
    SmartContextMenuItem.simple(title: 'Reply', onTap: () => reply()),
  SmartContextMenuItem.simple(title: 'Copy', onTap: () => copy()),
  if (isAdmin) SmartContextMenuItem.simple(title: 'Pin', onTap: () => pin()),
  SmartContextMenuItem.separator(),
  // Without Delete, the separator above is not shown.
  if (canDelete)
    SmartContextMenuItem.simple(
      title: 'Delete',
      isDestructive: true,
      onTap: () => delete(),
    ),
]
```

For a thin line instead of a band, set a small `separatorThickness` and the
`dividerColor` as `separatorColor`. To draw lines between all items, see
[Dividers](#dividers).

[↑ Back to contents](#contents)

#### Row

<img src="doc/media/rows.webp" width="800" alt="Quick actions, Only rows, Wide row, and its Shapes submenu on iOS, in the light theme above and the dark theme below">

*The iOS example shows a row above the list, a menu of rows only, seven tools in a wider menu,
and its single-row Shapes submenu. The light theme is above the dark theme. [Code in the example](https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/appearance/domain/row_items.dart#L9-L91).*

A row puts the most used actions side by side, as the compact menus of iOS do. Its cells
are items of the other types: actions, submenus, async and listenable items, loading, error
and empty items, and separators. They keep their actions, colors, ids and rules of closing
the menu; the row only makes them compact. Rows and other items can be mixed, and a menu
can consist of rows only.

```dart
[
  SmartContextMenuItem.row(
    children: [
      SmartContextMenuItem.simple(
        title: 'Copy',
        leading: const Icon(CupertinoIcons.doc_on_doc),
        onTap: () => copy(),
      ),
      SmartContextMenuItem.submenu(
        title: 'Share',
        leading: const Icon(CupertinoIcons.share),
        children: shareItems,
      ),
      SmartContextMenuItem.simple(
        title: 'Delete',
        leading: const Icon(CupertinoIcons.delete),
        isDestructive: true,
        onTap: () => delete(),
      ),
    ],
  ),
  SmartContextMenuItem.simple(
    title: 'Pin',
    leading: const Icon(CupertinoIcons.pin),
    onTap: () => pin(),
  ),
]
```

`size` sets the look of the cells:

- `SmartContextMenuRowSize.medium`, the default, shows the `leading` above the `title`.
- `SmartContextMenuRowSize.small` shows only the `leading`, and the `title` is what a screen
  reader says. A cell without a `leading` shows its `title`, for example `0.5×`, `1×`, `2×`.

A row is one line and does not wrap: for six cells in two lines, make two rows of three.
The Only rows menu of the example has eight small cells in two rows and a row of medium cells:

```dart
[
  SmartContextMenuItem.row(
    size: SmartContextMenuRowSize.small,
    children: [bold, italic, underline, strikethrough],
  ),
  SmartContextMenuItem.row(
    size: SmartContextMenuRowSize.small,
    children: [alignLeft, center, alignRight, justify],
  ),
  SmartContextMenuItem.separator(),
  SmartContextMenuItem.row(children: [cut, copy, paste]),
]
```

For a vertical menu, put one action in each row and set `menuWidth` in the menu config.

<table>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="doc/media/vertical_icons.webp" width="260" alt="A narrow vertical toolbar with four formatting icons above a separator and three clipboard icons below it.">
      <p><b>Icons only</b></p>
      <p>With <code>small</code>, labels stay available to screen readers.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/appearance/domain/row_items.dart#L53-L67">Source code&nbsp;↗</a></p>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="doc/media/vertical_labels.webp" width="260" alt="Reply, Copy, Forward, Pin, Reactions and Delete form a single column below a chat message.">
      <p><b>Icons with labels</b></p>
      <p>With <code>medium</code>, each label appears below its icon.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/chat/ui/message_menu_items.dart#L39-L52">Source code&nbsp;↗</a></p>
    </td>
  </tr>
</table>

Reuse the three clipboard actions from the previous example. Set `showLabels` to
`true` to show the labels and widen the menu to fit them.

```dart
SmartContextMenu(
  config: SmartContextMenuConfig(menuWidth: showLabels ? 96 : 56),
  items: [
    for (final action in [cut, copy, paste])
      SmartContextMenuItem.row(
        size: showLabels
            ? SmartContextMenuRowSize.medium
            : SmartContextMenuRowSize.small,
        children: [action],
      ),
  ],
  child: editor,
)
```

Every kind of item works as a cell:

- A cell that opens a submenu shows a small submenu icon in its top corner. The submenu shows
  its items as usual, and it can have rows of its own.
- Async and listenable cells stay compact while they load and after. Loading, error and empty
  cells show the sign of their state, with short titles from the
  [labels](#localization).
- Disabled, destructive and tinted cells look as they do in the list.
- The `trailing` of a cell is not shown; a [`customBuilder`](#custom-item-content) can draw it.

The width of the row is divided between its cells, equally by default.
`SmartContextMenuRowFlex` gives a cell a larger share, and the id and the action stay on its
`child`. The width of a cell does not change with its content. The row is as tall as its
tallest cell, and each cell is pressed and highlighted over its full share of the width and
the full height of the row. Content wider than its cell is clipped, text gets an ellipsis,
and in RTL the cells go from right to left.

```dart
SmartContextMenuItem.row(
  children: [
    inbox,
    flag,
    // Twice as wide as the other cells.
    SmartContextMenuRowFlex(flex: 2, child: markAsRead),
  ],
)
```

A row with fewer cells than the row above it still divides its whole width, so a single cell
takes the full width of the menu. To keep the cells as wide as in the other row, fill the rest
with empty cells: a simple item without `title`, `leading` and `onTap`, and with
`closeOnTap: false`, is not highlighted and ignores taps. Add one empty cell for each missing
cell rather than one `SmartContextMenuRowFlex`, so that the gaps match too, and turn off the
dividers of the row. If the other row draws dividers, the widths differ by their thickness.
A separator does not work as a spacer: it is not shown at the end of a row.

```dart
[
  SmartContextMenuItem.row(
    size: SmartContextMenuRowSize.small,
    children: [undo, redo, cut, copy],
  ),
  SmartContextMenuItem.row(
    size: SmartContextMenuRowSize.small,
    dividersBetweenChildren: false,
    children: [
      paste,
      for (var i = 0; i < 3; i++)
        SmartContextMenuItem.simple(closeOnTap: false),
    ],
  ),
]
```

As in the list, a separator in a row is a band, vertical here, and the same rules apply: a band
is shown only between cells, a separator with a `child` also at the start of the row, for
example as a label before the cells, and of several separators next to each other only one is
shown. A row without cells, or with separators only, is not shown, so cells shown on condition
need no extra checks.
`dividersBetweenChildren` draws vertical lines between the cells; if it is `null`, it follows
`dividersBetweenItems` of the style. `padding` and `childrenGap` set the space around and between
the cells of this row; the gap belongs to no cell, so a finger over it removes the highlight.
The look of all rows is set by the [row style](#row-style).

<table>
  <tr>
    <td width="50%" align="center" valign="middle">
      <img src="doc/media/row_drag_to_select.webp" width="260" alt="A finger slides across the cells of a row and on into the items of the list below, in the light theme">
    </td>
    <td width="50%" valign="middle">
      <p><b>Drag from a row into a list</b></p>
      <p>Drag across the row and down the list. Release to select the highlighted action.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/appearance/domain/row_items.dart#L9-L28">Source code&nbsp;↗</a></p>
    </td>
  </tr>
</table>

Drag-to-select works across the cells as over other items, and a release selects the cell
under the finger. In a submenu, a horizontal drag that starts on a row selects its cells
instead of going back; with `enableSwipeBack: true`, the drag goes back, as on other items.
Outside the row and on the back item, swipe back always works.

`children` takes `SmartContextMenuRowEntry`: every item type and `SmartContextMenuRowFlex`,
but not a row, so a row cannot contain another row. A helper that returns a cell should
return its own item type, such as `SmartContextMenuSimpleItem` or
`SmartContextMenuAsyncSubmenuItem`, rather than `SmartContextMenuItem`, and a list of cells
built in advance needs its type: `<SmartContextMenuRowEntry>[...]`.

Keep cells wide enough to tap, see [Design guidelines](#design-guidelines).

[↑ Back to contents](#contents)

### Opening from code

A button inside the child opens the menu with `SmartContextMenu.of(context)`. It returns
the controller of the nearest menu around `context`, so the button needs no setup:

```dart
SmartContextMenu(
  items: items,
  child: Row(
    children: [
      const Expanded(child: Text('Report.pdf')),
      Builder(
        builder: (context) => CupertinoButton(
          onPressed: () => SmartContextMenu.of(context).open(),
          child: const Icon(CupertinoIcons.ellipsis_circle),
        ),
      ),
    ],
  ),
)
```

The `Builder` gives the button a `context` inside the menu. A button in a widget of its
own, such as a list row, uses the `context` of that widget. The items of the open menu
are not inside the child, so `of` does not find the menu from them.
`SmartContextMenu.maybeOf(context)` returns `null` where there is no menu.

To open the menu from outside the child, for example on a double tap next to a message,
create a `SmartContextMenuController()` and pass it to the menu:

```dart
final controller = SmartContextMenuController();

SmartContextMenu(
  controller: controller,
  items: items,
  child: child,
);

GestureDetector(
  onDoubleTap: controller.open,
  child: background,
);
```

To open the menu only from code, set the activation mode to `manual`: the long press and
the right click then stay with the child. The menu opens from `SmartContextMenu.of` in the
child or from its controller, so without either of them it never opens.

`SmartContextMenu.of` returns the controller passed to the menu, or the menu's own one.
A controller notifies its listeners when the menu opens or closes, see `isOpen`.
`open()` completes when the menu has closed, so `await controller.open()` waits for it.
Dispose a controller you create when it is no longer needed; the menu disposes its own.

[↑ Back to contents](#contents)

### Header slivers

<table>
  <tr>
    <td width="50%" align="center" valign="middle">
      <img src="doc/media/header_slivers.webp" width="260" alt="A reactions bar stays visible above a photo as the menu scrolls, then a tap on a reaction closes the menu, in the dark theme">
    </td>
    <td width="50%" valign="middle">
      <p><b>Pinned reactions</b></p>
      <p>Scroll the menu. Tap a reaction above the photo to add it and close the menu.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/chat/ui/widgets/message_row.dart#L102-L133">Source code&nbsp;↗</a></p>
    </td>
  </tr>
</table>

To show your own content above the widget while the menu is open, pass `headerSliversBuilder`.
It returns a list of slivers, which fade in and out with the menu and move with the widget
when it is dragged or the menu is stretched. The builder gets `SmartContextMenuHeaderDetails`:

- `alignment` follows the preview, independently of `menuAlignment`. The slivers have
  the same horizontal padding as the widget, so `Align(alignment: header.alignment)` puts
  your content at the edge of the widget.
- `animation` runs from 0 to 1 as the slivers appear and back as they hide, to animate
  your content with the menu.
- `close()` closes the menu. It completes three quarters through the closing, as an item
  does, so the result of the action is seen as the menu closes.

A tap on your widgets in the slivers keeps the menu open; a tap on empty space next to them
closes it, as a tap anywhere outside the menu does.

```dart
SmartContextMenu(
  headerSliversBuilder: (context, header) => [
    SliverToBoxAdapter(
      child: Align(
        alignment: header.alignment,
        child: ReactionsBar(
          onSelected: (reaction) async {
            await header.close();
            react(message, reaction);
          },
        ),
      ),
    ),
    const SliverToBoxAdapter(child: SizedBox(height: 8)),
  ],
  items: items,
  child: MessageBubble(message),
)
```

For example, to scale the bar in from the edge of the widget, wrap it with a transition
driven by `header.animation`. Use `drive` rather than `CurvedAnimation`: the builder runs
on every rebuild, and a `CurvedAnimation` created there is never disposed.

```dart
ScaleTransition(
  scale: header.animation.drive(CurveTween(curve: Curves.easeOutBack)),
  // Grows from the bottom edge, next to the widget.
  alignment: Alignment(header.alignment.x, 1),
  child: ReactionsBar(onSelected: react),
)
```

The fade stays on top of your animation; set `fadeHeaderSlivers: false` to animate
the slivers only your way.

The slivers are direct children of the scroll view of the menu, so a `PinnedHeaderSliver`
stays at the top, right below the status bar, while a tall widget and the menu scroll
under it. It covers them there, so keep it small:

```dart
headerSliversBuilder: (context, header) => [
  PinnedHeaderSliver(
    child: Align(
      alignment: header.alignment,
      child: ReactionsBar(onSelected: react),
    ),
  ),
],
```

When the content scrolls as the menu opens, the slivers wait until the widget is nearly
in place, so the moving widget does not cover a pinned sliver.

To show the slivers later, set `headerSliversDelay`. It counts from the start of the opening,
which takes 300 milliseconds: a shorter delay starts the slivers while the widget moves
into place, a longer one after that.

```dart
SmartContextMenu(
  headerSliversBuilder: (context, header) => [reactionsBar],
  // The bar appears a moment after the menu.
  headerSliversDelay: const Duration(milliseconds: 150),
  items: items,
  child: MessageBubble(message),
)
```

[↑ Back to contents](#contents)

### Hero widgets

<table>
  <tr>
    <td width="50%" align="center" valign="middle">
      <img src="doc/media/hero.webp" width="260" alt="A tap on the preview opens the photo full screen with its own Hero, in the light theme">
    </td>
    <td width="50%" valign="middle">
      <p><b>From preview to full screen</b></p>
      <p>Double-tap next to the photo. Tap its preview to start the <code>Hero</code> animation.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/chat/ui/widgets/message_row.dart#L38-L92">Source code&nbsp;↗</a></p>
    </td>
  </tr>
</table>

The widget can have its own `Hero`, for example a photo in a chat that opens full screen.
The menu flies the preview with a `Hero` too, but never puts it around your widget: it adds
it next to the widget, and only while the menu is open. So there is no `Hero` inside
a `Hero`, and while the menu is open, your widget stays in its place, hidden, with its
state kept.

Open the page from `onPreviewTap`: it is called once the menu has closed and the preview
is back in place, so your `Hero` flies from the place of the widget, as it does after a tap
on the widget itself:

```dart
SmartContextMenu(
  items: items,
  onPreviewTap: () => openPhoto(photo),
  child: GestureDetector(
    onTap: () => openPhoto(photo),
    child: Hero(
      tag: photo.id,
      child: Image.network(photo.url),
    ),
  ),
)
```

Here `openPhoto` pushes a page with a `Hero` of the same tag.

[↑ Back to contents](#contents)

### Configuration

Settings shared by menus live in `SmartContextMenuConfig`. Every field has a default, so set only
what you need:

```dart
const menuConfig = SmartContextMenuConfig(
  menuWidth: 220,
  enableHaptics: false,
  style: menuStyle,
);
```

| Field | What it sets | Default |
| --- | --- | --- |
| `activationMode` | Opens the menu on long press or right click, or only from code, see [Opening from code](#opening-from-code). | `longPress` |
| `enableHaptics` | Plays haptic feedback when the menu opens on long press, an item is highlighted or tapped, the preview is tapped, and a submenu opens or closes. | `true` |
| `barrierDismissible` | Closes the menu on a tap outside the menu, the widget and the [header slivers](#header-slivers). When `false`, the menu closes only from an item, the preview, the header slivers or the controller. | `true` |
| `enableSwipeBack` | Returns from a submenu on a swipe right in LTR or left in RTL, see [Submenu](#submenu). | `true` |
| `menuAlignment` | Horizontal [position](#positioning) of the menu below the preview. Choose `auto`, `left`, `center` or `right`. | `SmartContextMenuAlignment.auto` |
| `menuWidth` | The width of the menu. On a narrower screen, the menu gets narrower. | 250 |
| `menuHeightFactor` | The maximum height of the menu as a part of the screen height, see [Positioning](#positioning). | 0.6 |
| `screenPadding` | The distance to the screen edges, on top of the safe area. | 16 |
| `menuGap` | The distance between the widget and the menu. | 12 |
| `moveBackDown` | Moves the widget back down when the menu gets shorter. | `false` |
| `webGlassFrameRate` | How often [Liquid Glass on the web](#liquid-glass-on-the-web) captures the page. Choose `auto`, `limit(fps)` with `fps > 0`, or `once`. | `SmartContextMenuFrameRate.auto` |
| `labels` | The strings the menu shows itself, see [Localization](#localization). | English |
| `style` | The look of the menu, see [Appearance](#appearance). | |

[↑ Back to contents](#contents)

#### Theme and config

A menu takes its config from the first of:

1. its own `config`;
2. the nearest `SmartContextMenuTheme` above it;
3. the defaults, `const SmartContextMenuConfig()`.

Both the theme and `config` are optional, so pick what fits your app.

**The whole app.** Set the config once with a theme in the `builder` of the app.
Menus need no `config` then:

```dart
MaterialApp(
  builder: (context, child) => SmartContextMenuTheme(
    config: menuConfig,
    child: child!,
  ),
  home: const HomePage(),
);

SmartContextMenu(
  items: items,
  child: child,
);
```

**A part of the app.** Wrap a screen, a list or any other subtree with its own theme.
The nearest theme wins and replaces the outer one as a whole, so start from the outer one
to keep its settings:

```dart
SmartContextMenuTheme(
  config: SmartContextMenuTheme.of(context).copyWith(enableSwipeBack: false),
  child: const ChatScreen(),
)
```

**One menu.** Pass `config` to the menu. It replaces the theme for this menu as a whole:

```dart
SmartContextMenu(
  config: const SmartContextMenuConfig(menuWidth: 220),
  items: items,
  child: child,
)
```

To change a few settings and keep the rest of the theme, start from it with `copyWith`.
`SmartContextMenuStyle` has it too:

```dart
final theme = SmartContextMenuTheme.of(context);

SmartContextMenu(
  config: theme.copyWith(
    activationMode: SmartContextMenuActivationMode.manual,
    style: theme.style.copyWith(
      surface: SmartContextMenuSurface.standard,
      standardStyle: theme.style.standardStyle.copyWith(
        blur: SmartContextMenuBlur.small,
      ),
    ),
  ),
  controller: controller,
  items: items,
  child: child,
)
```

`SmartContextMenuTheme.of(context)` reads the theme above `context`. If the theme is created
in the same `build` method, wrap the menu in a `Builder` to read it.

[↑ Back to contents](#contents)

#### Localization

The menu shows a few strings itself: the back item, the retry label and the titles of loading,
error and empty items without their own title. Override them with `SmartContextMenuLabels`,
for example in the config of a [theme](#theme-and-config) to localize all menus at once:

```dart
SmartContextMenuConfig(
  labels: SmartContextMenuLabels(
    back: l10n.back,
    retry: l10n.retry,
    loading: l10n.loading,
    error: l10n.couldNotLoad,
    empty: l10n.noItems,
    rowLoading: l10n.loadingShort,
    rowError: l10n.error,
    rowRetry: l10n.retryShort,
    rowEmpty: l10n.noItems,
  ),
)
```

Cells of a [row](#row) are narrow, so loading, error and empty cells use short titles of their
own: `rowLoading`, `rowError`, `rowRetry` and `rowEmpty`.

[↑ Back to contents](#contents)

#### Apps on `cupertino_ui`

Since Flutter 3.50, `flutter/cupertino.dart` is deprecated in favor of the
[`cupertino_ui`](https://pub.dev/packages/cupertino_ui) package. Until 2.0.0, the menu uses
`flutter/cupertino.dart`, so it does not see the theme and the localizations of a
`CupertinoApp` from `cupertino_ui`: it follows the system brightness, and the screen reader
label of its barrier is in English. Put `CupertinoUiCompatibilityBridge` of `cupertino_ui` in
the `builder` of the app. The menu opens over the whole app, so a bridge around one screen or
widget does not change its theme.

```dart
CupertinoApp(
  theme: const CupertinoThemeData(brightness: Brightness.dark),
  builder: (context, child) => CupertinoUiCompatibilityBridge(child: child!),
  home: const HomePage(),
)
```

The menu resolves only the `CupertinoDynamicColor`s of `flutter/cupertino.dart`, such as its
defaults. A `CupertinoDynamicColor` of `cupertino_ui` in the style keeps its light color, so
resolve it in the `builder`, where the theme of the app is known:

```dart
builder: (context, child) => CupertinoUiCompatibilityBridge(
  child: SmartContextMenuTheme(
    config: SmartContextMenuConfig(
      style: SmartContextMenuStyle(
        surface: SmartContextMenuSurface.standard,
        standardStyle: SmartContextMenuStandardStyle(
          color: CupertinoDynamicColor.resolve(brandMenuColor, context),
        ),
      ),
    ),
    child: child!,
  ),
),
```

The bridge is marked deprecated as a temporary migration utility, so the analyzer reports its
use. Version 2.0.0 of this package moves to `cupertino_ui`, and the bridge will not be needed.

[↑ Back to contents](#contents)

### Appearance

<img src="doc/media/custom_content.webp" width="800" alt="Default, a reactions bar above a photo preview, Custom content, and Styled rows on iOS. Light theme above, dark theme below">

*The iOS example shows the default style, a reactions bar above a photo preview, items with custom
content, and styled rows with a badge and color choices. The light theme is above the dark theme.*

<img src="doc/media/themes.webp" width="800" alt="Eight iOS menus in alternating dark and light themes, with Terminal, Compact, Glow, and Editing rows above Paper, Colorful, Brand, and Drawing toolbar">

*Eight iOS presets in alternating dark and light themes. The top row shows monospaced
Terminal, a narrow Compact menu, cyan Glow, and Editing rows with formatting and clipboard
actions. Below are Paper with a serif font on the Standard surface, Colorful with icons in
colored squares, indigo Brand, and Drawing toolbar with seven tools. [Code in the
example](https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/appearance/ui/appearance_page.dart).*

The look of the menu is set by `SmartContextMenuStyle`, the `style` of the config. See
[Liquid Glass](#liquid-glass) for the two surfaces and their controls.
The Back item, the loading, error and empty items, and rows have their own parts of it:
[`backButtonStyle`](#back-item-style), [`statusStyle`](#status-style) and
[`rowStyle`](#row-style). All fields have defaults:

```dart
const menuStyle = SmartContextMenuStyle(
  surface: SmartContextMenuSurface.standard,
  standardStyle: SmartContextMenuStandardStyle(blur: SmartContextMenuBlur.small),
  backgroundColor: CupertinoDynamicColor.withBrightness(
    color: Color(0x21000000),
    darkColor: Color(0x33000000),
  ),
  backgroundBlur: SmartContextMenuBlur(1.15),
  borderRadius: BorderRadius.all(Radius.circular(20)),
  menuShadows: [BoxShadow(color: Color(0x33000000), blurRadius: 20)],
);
```

By default, `backgroundColor` dims the screen and `backgroundBlur` is `null`. The example
above uses the backdrop settings from the Lab's **Half dimming + blur** preset. Set
`backgroundBlur: SmartContextMenuBlur.medium` to use the same blur as in 1.1.x.

Liquid Glass panels have no shadow by default. Standard panels use two shadows on native
platforms and a lighter shadow drawn with `Canvas.drawShadow` on the web. These Standard
defaults also apply when Liquid Glass falls back to Standard.

An explicit `menuShadows` list applies to both surfaces. Pass your own `BoxShadow` values,
use `menuShadows: SmartContextMenuDefaults.menuShadows` for the two original shadows,
or set `menuShadows: []` to disable shadows even during fallback.

`standardStyle.decoration` replaces the standard panel's default fill, border and edge highlight.
It also clips the panel contents. The pinned Back item has its own style. On Standard, its
default fill is `standardStyle.color` and its shape comes from
`backButtonStyle.borderRadius`. Use `backButtonStyle.decoration` to give it a custom shape and
background. That shape also clips its blur. A transparent decoration lets the menu gradient
and blurred scrolling items show through.

```dart
const style = SmartContextMenuStyle(
  surface: SmartContextMenuSurface.standard,
  standardStyle: SmartContextMenuStandardStyle(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF3634A3), Color(0xFF18165F)],
      ),
    ),
  ),
  backButtonStyle: SmartContextMenuBackButtonStyle(
    decoration: BoxDecoration(
      color: Color(0x00000000),
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
  ),
);
```

The Back item does not copy the gradient; it shows the menu behind it. Give the decoration a
translucent color if the scrolling items show through too strongly. Its border radius controls
the clip; the `borderRadius` of `backButtonStyle` applies only without a `decoration`.

[↑ Back to contents](#contents)

#### Item style

`SmartContextMenuStyle` also sets the text, colors, icons and spacing of items, so the menu
can match the app theme:

```dart
const style = SmartContextMenuStyle(
  titleStyle: TextStyle(
    fontFamily: 'Montserrat',
    fontSize: 17,
    color: Color(0xFFFFFFFF),
  ),
  disabledForegroundColor: Color(0x99FFFFFF),
  destructiveColor: Color(0xFFFF453A),
  highlightColor: Color(0x1FFFFFFF),
  dividerColor: Color(0x999E9E9E),
  submenuIcon: Icons.arrow_forward_ios,
  itemPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
  itemChildrenGap: 10,
);
```

The color of `titleStyle` is used for enabled items that are not destructive; disabled
and destructive items use `disabledForegroundColor` and `destructiveColor`. A pressed item
is highlighted with a translucent title color, or with `highlightColor` if it is set.
The style also sets the number of title lines; the Back item and the loading, error and empty
items have their own [Back item style](#back-item-style) and [Status style](#status-style). See
[`SmartContextMenuStyle`](https://pub.dev/documentation/smart_context_menu/latest/smart_context_menu/SmartContextMenuStyle-class.html)
for all fields.

**Settings of an item take precedence over the style.** The style sets the look of
all items, and an item changes it only for itself:

```dart
// The style: padding and text of all items.
const style = SmartContextMenuStyle(
  itemPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
  titleStyle: TextStyle(fontSize: 17),
);

// This item uses its own padding and text style instead.
SmartContextMenuItem.simple(
  title: 'Open in new window',
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  titleStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
  onTap: () => openInNewWindow(),
)
```

The same goes for `childrenGap` over `itemChildrenGap`.

To give one item its own color, set its `tintColor`. The item is tinted like a destructive
one: the title and icons take the color, and the background a translucent shade of it.
A disabled tinted item keeps only the dimmed color of the title and icons.
`tintColor` takes precedence over `destructiveColor` and the `titleStyle` color.

```dart
SmartContextMenuItem.simple(
  title: 'Approve',
  leading: const Icon(CupertinoIcons.checkmark),
  tintColor: CupertinoColors.systemGreen,
  onTap: () => approve(),
)
```

Color fields may be `CupertinoDynamicColor`s: they follow the light and dark theme.
A plain `Color` is used as is in both themes. The default values are available
in `SmartContextMenuDefaults`.

[↑ Back to contents](#contents)

#### Dividers

Dividers are thin lines between items, as in iOS. They are off by default; set
`dividersBetweenItems: true` in the style to draw a line between every two items.
No line is drawn next to a separator, so groups stay split by separators only.
The style also sets the look of the lines: `dividerColor`, `dividerThickness`, and
the space before and after them with `dividerIndent` and `dividerEndIndent`.

```dart
const style = SmartContextMenuStyle(
  dividersBetweenItems: true,
  dividerThickness: 1,
  // Lines up with the title after a leading icon.
  dividerIndent: 52,
);
```

To split items into groups, use a [separator](#separator). The screenshot in that section
shows dividers with `dividerIndent: 52` alongside both kinds of separator.

[↑ Back to contents](#contents)

#### Back item style

`SmartContextMenuBackButtonStyle`, the `backButtonStyle` of the style, sets the look of the
Back item pinned to the top of a submenu:

| Field | What it does | Default |
| --- | --- | --- |
| `decoration` | Overrides `backgroundColor` and `borderRadius`. Its shape also clips the blur. | `null` |
| `backgroundColor` | The Back item's fill, with the alpha you supply. | `null`, fill from the surface |
| `blur` | The blur of the submenu items that scroll under the Back item; `null` turns it off. | `SmartContextMenuBlur.strong` |
| `borderRadius` | The corners of the default background; ignored with a `decoration`. | 16 px at the top |
| `foregroundColor` | The color of the title and the icon. | `null`: the colors of the menu |
| `titleStyle` | The style of the title, merged over the `titleStyle` of the menu. | semibold |
| `icon` | The icon before the title. The default one points the other way in right-to-left text. | `CupertinoIcons.chevron_back` |

The padding, the press highlight and the icon size come from the menu style, and a line is
always drawn below the Back item.

The automatic fill uses `standardStyle.color` on Standard and the glass tint at 14% opacity on Liquid
Glass. Setting just `backgroundColor` keeps the row's usual shape, divider and blur, including
the scroll-driven blur animation on Glass. Passing `null` to `copyWith` keeps the current color.
Create a new `SmartContextMenuBackButtonStyle` without `backgroundColor` to return to the automatic fill.

```dart
const style = SmartContextMenuStyle(
  backButtonStyle: SmartContextMenuBackButtonStyle(
    backgroundColor: Color(0x330A84FF),
    foregroundColor: Color(0xFF0A84FF),
    icon: Icons.arrow_back_ios_new,
  ),
);
```

Before 1.1.0, these fields were in the style itself: `backButtonBlur`, `backButtonColor`,
`backIcon` and others. The old names still work until 2.0.0 and are deprecated; pass either
`backButtonStyle` or the old names, not both.

[↑ Back to contents](#contents)

#### Status style

`SmartContextMenuStatusStyle`, the `statusStyle` of the style, sets the look of the
[loading](#loading-item), [error](#error-item) and [empty](#empty-item) items, and of the
indicator of a loading submenu or page:

| Field | What it does | Default |
| --- | --- | --- |
| `titleAlign` | The alignment of the title between the leading and the trailing. | `TextAlign.center` |
| `errorIcon` | The icon after the title of an error item. | `CupertinoIcons.exclamationmark_triangle` |
| `retryIcon` | The icon of an error item that retries a failed load. | `CupertinoIcons.refresh` |
| `emptyIcon` | The icon after the title of an empty item. | `CupertinoIcons.tray` |
| `loadingIndicator` | The indicator of loading items and of a loading submenu or page, shown at its own size. | `null`: `CupertinoActivityIndicator` |
| `loaderVerticalPadding` | The space above and below the indicator of a loading submenu or page. | `12` |

The own `trailing` of an item replaces its icon or indicator. Size `loadingIndicator` to fit an
item row. The Status items menu of the example puts the titles at the start and uses a Material
indicator and other icons ([code in the
example](https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/appearance/ui/appearance_styles.dart#L48-L66)):

```dart
const style = SmartContextMenuStyle(
  statusStyle: SmartContextMenuStatusStyle(
    loadingIndicator: SizedBox.square(
      dimension: 18,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: CupertinoColors.systemOrange,
      ),
    ),
    errorIcon: CupertinoIcons.wifi_exclamationmark,
    retryIcon: CupertinoIcons.arrow_clockwise,
    emptyIcon: CupertinoIcons.tray,
    titleAlign: TextAlign.start,
  ),
);
```

Before 1.1.0, these fields were in the style itself, and `titleAlign` was called
`statusTitleAlign`. The old names still work until 2.0.0 and are deprecated; pass either
`statusStyle` or the old names, not both.

[↑ Back to contents](#contents)

#### Row style

`SmartContextMenuRowStyle`, the `rowStyle` of the style, sets the look of all [rows](#row):

| Field | What it does | Default |
| --- | --- | --- |
| `padding` | The padding around the cells of a row. | `EdgeInsets.zero` |
| `childrenGap` | The gap between the cells; it belongs to no cell. | `0` |
| `smallItemPadding` | The padding of small cells. The whole cell is pressed and highlighted. | 4 horizontal, 14 vertical |
| `mediumItemPadding` | The padding of medium cells. | 4 horizontal, 10 vertical |
| `itemChildrenGap` | The gap between the leading and the title of medium cells. | `4` |
| `titleStyle` | The style of the titles of the cells, merged over the title style of the item or of the menu. | 12 px |
| `dividerIndent` | The space above the vertical dividers between the cells. | `0` |
| `dividerEndIndent` | The space below the vertical dividers. | `0` |

The own `padding` and `childrenGap` of a row, and the `padding` and `childrenGap` of an item
in a cell, take precedence. Colors, icons, `titleMaxLines`, separators and dividers of rows
come from the menu style. The Styled rows menu of the example sets bolder titles, gaps between
the cells and dividers that stop short of the edges ([code in the
example](https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/appearance/ui/appearance_styles.dart#L68-L75)):

```dart
const style = SmartContextMenuStyle(
  dividersBetweenItems: true,
  rowStyle: SmartContextMenuRowStyle(
    // Replaces the default, so it sets the size too.
    titleStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    childrenGap: 4,
    dividerIndent: 12,
    dividerEndIndent: 12,
  ),
);
```

[↑ Back to contents](#contents)

#### Custom item content

`customBuilder` replaces the content of an item. The item padding and press highlight
are kept, and taps work as usual. Interactive widgets inside, such as
buttons, handle their own taps: the item is not triggered over them. The builder
receives the item state, including `foregroundColor`: the color of the title and icons
for the current state and theme. `isPressed` and `isHovered` tell a press from cursor
hover, so the content can react to each in its own way.

```dart
SmartContextMenuItem.simple(
  onTap: () => reply(),
  customBuilder: (context, state) => Row(
    children: [
      Icon(CupertinoIcons.reply, color: state.foregroundColor),
      const SizedBox(width: 12),
      Text('Reply', style: TextStyle(color: state.foregroundColor)),
    ],
  ),
)
```

In a [row](#row), `state.rowSize` is the size of the cell, and `null` in the list, so one
builder can fit both. The cell keeps its padding and highlight, but only the built-in content
is centered in it: align your own content yourself. In a small cell, also label it with
`Semantics`, as the built-in content is labeled with the `title`. For example, an icon with
a badge, as Inbox in the Styled rows menu of the example ([code in the
example](https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/appearance/ui/widgets/inbox_item_content.dart#L8-L76)):

```dart
SmartContextMenuItem.simple(
  title: 'Inbox',
  onTap: () => openInbox(),
  customBuilder: (context, state) {
    final color = state.foregroundColor;
    final icon = Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(CupertinoIcons.tray, color: color),
        const PositionedDirectional(
          top: -6,
          start: 14,
          child: CountBadge(count: 3),
        ),
      ],
    );
    return switch (state.rowSize) {
      null => Row(
        children: [
          icon,
          const SizedBox(width: 12),
          Text('Inbox', style: TextStyle(color: color)),
        ],
      ),
      SmartContextMenuRowSize.small => Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: Semantics(label: 'Inbox', child: icon),
      ),
      SmartContextMenuRowSize.medium => Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(height: 4),
            Text('Inbox', style: TextStyle(fontSize: 12, color: color)),
          ],
        ),
      ),
    };
  },
)
```

[↑ Back to contents](#contents)

### Design guidelines

The defaults follow the menus of iOS, such as the menu width of 250. A few choices stay
with you:

- **Cells wide enough to tap.** The Apple Human Interface Guidelines ask for touch targets of
  at least 44 × 44 points, and Material Design for 48 × 48. A [row](#row) divides the width of
  the menu between its cells, so at the default width use up to five cells, 50 points each.
  For more, widen the menu with `menuWidth`: the Wide row menu of the example fits seven cells
  of 48 into 336. On a screen narrower than the menu and its `screenPadding`, the menu gets
  narrower, so check it on the narrowest phone you support. With a mouse, narrower cells are
  easy to hit too.
- **A title for every cell.** Give each cell a `title` and a `leading`: a small cell shows only
  the icon, and its title is what a screen reader says. Keep small cells for icons people know
  without a label, such as text formatting, and use medium cells for the rest.
- **The most used actions first.** A row at the top of the menu keeps them a short reach away,
  and the rest of the actions stay in the list below.

[↑ Back to contents](#contents)

## Animations

<table>
  <tr>
    <td width="50%" align="center" valign="middle">
      <img src="doc/media/liquid_stretch.webp" width="400" alt="Close-up of the menu of a chat message that stretches towards the finger while the message and the reactions bar drift after it, in the light theme">
    </td>
    <td width="50%" valign="middle">
      <p><b>Liquid stretch</b></p>
      <p>Drag past the edge. The menu stretches and the message follows.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/chat/ui/widgets/message_row.dart#L81-L133">Source code&nbsp;↗</a></p>
    </td>
  </tr>
</table>

The menu and the preview move as one. Nothing appears, resizes or moves without an animation,
and while a finger is on the menu, both respond to every movement of it.

- **Lift.** When the menu opens, the background dims, the preview lifts, and the menu
  scales in. The animation reverses on closing. Set [`backgroundBlur`](#appearance) to
  blur the whole screen behind the menu.
- **Liquid stretch.** Slide a finger over the items, and the menu stretches towards it like
  liquid while the preview and the [header slivers](#header-slivers) drift after it. Release,
  and everything settles back. With a mouse, it works while the button is held.
- **Smooth height.** Submenus, loading, errors and listenable items change the height
  of the menu, and it always animates instead of jumping.
- **A preview that makes room.** When the menu grows past the bottom of the screen,
  the preview and the menu glide up together, only as far as needed; with `moveBackDown`,
  they glide back down as the menu gets shorter (see [Positioning](#positioning)).
- **Layered submenus.** A submenu slides in over the menu while the menu moves half its width
  aside and fades; the back item plays it in reverse.
- **Swipe back.** Drag a submenu to the right in LTR or to the left in RTL. It follows
  your finger, revealing the parent menu under it. The height flows from the submenu
  to the parent with each movement of your finger. Let go past the middle or with a flick
  to finish the swipe smoothly. Let go early, and the submenu slides back in place.

<table>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="doc/media/make_room.webp" width="260" alt="A file low on the screen glides up with its menu to make room, then a submenu and the back item resize the menu smoothly, in the dark theme">
      <p><b>Make room for the menu</b></p>
      <p>Backup.zip slides up to fit the menu. Opening Share changes its height.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/files/ui/files_page.dart#L146-L162">Source code&nbsp;↗</a></p>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="doc/media/swipe_back.webp" width="260" alt="The Messages submenu follows a swipe right while the height of the menu flows towards Share, in the light theme">
      <p><b>Swipe back</b></p>
      <p>A short swipe keeps Messages open. Swipe past the midpoint to return to Share.</p>
      <p><a href="https://github.com/BinaryRift/smart_context_menu/blob/v1.3.0/example/lib/pages/files/ui/files_page.dart#L197-L235">Source code&nbsp;↗</a></p>
    </td>
  </tr>
</table>

In debug builds, the first openings and transitions may stutter while the code is
compiled. Check animation smoothness in a release build on a physical device or on
macOS. The iOS Simulator runs debug builds only.

[↑ Back to contents](#contents)

## Coming soon

Planned for the next versions:

- A full accessibility pass with VoiceOver and TalkBack: opening the menu, every item type,
  rows and submenus, and announcements of loading and errors.
- `SmartContextMenuItem.listenableSubmenu`: a submenu that rebuilds from the state of your app
  while it is open, for example the people who liked a post, updated as new likes come in.

`listenableSubmenu` will be a new item type. Keep a `_` case when you switch on items,
as described in [Item types](#item-types).

[↑ Back to contents](#contents)

## Additional information

**[Try the live demo in your browser →](https://thenothingworks.dev/demo/smart-context-menu/)**

See the [changelog](CHANGELOG.md) for the changes in each version and the
[API reference](https://pub.dev/documentation/smart_context_menu/latest/) for all classes
and their settings.

Found a bug or have a feature request? Open an issue on
[GitHub](https://github.com/BinaryRift/smart_context_menu/issues).

❤️ If the package helps you, a 👍 like on pub.dev and a ⭐ star on GitHub help others find it:

[![Like on pub.dev](https://img.shields.io/badge/Like_on-pub.dev-0175C2?logo=dart&logoColor=white)](https://pub.dev/packages/smart_context_menu)
[![Star on GitHub](https://img.shields.io/badge/Star_on-GitHub-181717?logo=github&logoColor=white)](https://github.com/BinaryRift/smart_context_menu)

Licensed under the [MIT License](LICENSE).

Made by [The NothingWorks](https://thenothingworks.dev).

[↑ Back to contents](#contents)
