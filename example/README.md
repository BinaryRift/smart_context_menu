# smart_context_menu example

## A minimal menu

Long press the bubble to open its menu. `Share` opens a submenu.

```dart
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

void main() => runApp(
  CupertinoApp(
    builder: (context, child) => SmartContextMenuTheme(
      brightness: CupertinoTheme.brightnessOf(context),
      colorResolver: CupertinoDynamicColor.resolve,
      child: child!,
    ),
    home: const MessagePage(),
  ),
);

class MessagePage extends StatelessWidget {
  const MessagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: Center(
        child: SmartContextMenu(
          items: [
            SmartContextMenuItem.simple(
              title: 'Copy',
              leading: const Icon(CupertinoIcons.doc_on_doc),
              onTap: () => debugPrint('Copy'),
            ),
            SmartContextMenuItem.submenu(
              title: 'Share',
              leading: const Icon(CupertinoIcons.share),
              children: [
                SmartContextMenuItem.simple(
                  title: 'Messages',
                  onTap: () => debugPrint('Share to Messages'),
                ),
                SmartContextMenuItem.simple(
                  title: 'Mail',
                  onTap: () => debugPrint('Share to Mail'),
                ),
              ],
            ),
            SmartContextMenuItem.separator(),
            SmartContextMenuItem.simple(
              title: 'Delete',
              leading: const Icon(CupertinoIcons.delete),
              isDestructive: true,
              onTap: () => debugPrint('Delete'),
            ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: CupertinoColors.activeBlue,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'Long press me',
              style: TextStyle(color: CupertinoColors.white),
            ),
          ),
        ),
      ),
    );
  }
}
```

## The example app

The app in this folder shows every feature of the package on four tabs. Run it with
`flutter run` in this folder. Loads and item taps are logged with `debugPrint`, so you can
see, for example, that a paginated submenu loads its pages only on scroll.

The gear in the navigation bar opens settings for the app theme, menu surface,
haptics, swipe back, preview movement and slow animations.

### How the app shares menu settings

[main.dart](lib/main.dart) reads the brightness inside `CupertinoApp.builder` and
wraps the navigator with `SmartContextMenuTheme.fromData`. The app can switch
themes independently of the system. An open menu and its preview follow along.

- [The shared theme](lib/resources/app_theme/menu_theme.dart) passes
  `CupertinoDynamicColor.resolve` as its `colorResolver`. The Terminal preset
  uses this for its [Glass tint](lib/pages/appearance/ui/theme_styles.dart).
- [Brand](lib/pages/appearance/ui/appearance_styles.dart) uses
  `SmartContextMenuDynamicColor` for the tint, border and backdrop. The menu
  selects these colors itself. In [Lab](lib/pages/lab/ui/surface_settings_sheet.dart),
  the opacity slider updates both variants with `withValues(alpha: …)`.
- [Appearance](lib/pages/appearance/ui/appearance_page.dart) sets `style` and
  `labels` independently of `config`. Try **Localized** for Russian menu text
  and the screen reader action “Закрыть”.

Choose **Settings → Surface → Custom** to try the
[gradient surface](lib/resources/app_theme/gradient_surface.dart).
Open **Share** in Files to see one surface resize across levels. In Chat,
expand the reactions bar to see the same builder style a second panel.
The builder returns `null` in high contrast so each panel uses Standard.
Paper keeps its Standard surface and Lab → Liquid Glass has its own selector.

### Files

Basic menus on files in a grid and a list ([files_page.dart](lib/pages/files/ui/files_page.dart)).

- The grid shows where the menu goes for a widget on the left, in the middle and on the right;
  it fits as many files in a row as the width allows.
- `Open` and a tap on the preview open the file: an item can open a page.
- `Share` is a submenu with `Messages` inside that loads the contacts; `Move to` loads the folders.
- `Add to Favorites` is a listenable item: it shows saving and then the new title without closing the menu.
- `Download` is a listenable item too: it shows the progress in the open menu, and the download
  keeps running after the menu closes.
- `Rename` is disabled in read-only files; `Delete` is destructive, after a separator.
- The `⋯` button in a row opens the same menu from code with `SmartContextMenuController`.

### Chat

The [chat page](lib/pages/chat/ui/chat_page.dart) shows messages of different sizes
on both sides. See [MessageRow](lib/pages/chat/ui/widgets/message_row.dart) for the
menu and reactions bar and [MessageMenuItems](lib/pages/chat/ui/message_menu_items.dart)
for the actions and submenus.

- A reactions bar above every message, pinned to the top while a tall photo and its menu scroll.
- Scroll to Anna’s hiking plan at the start of the chat. `menuAlignment` centers the
  narrow menu below the preview. Each action has its own row with an icon above its
  label. Scroll the preview to see the pinned reactions bar.
- `Forward` loads the chats; `Pin` is a listenable item.
- Open `Reactions` on the lake photo to scroll through 240 people.
- On your own messages, `Seen by` loads the view count. If anyone reacted, it shows the
  fraction who reacted and up to three avatars. Open the submenu to see each viewer's
  name and viewing time, with people who reacted first and their emoji on the right.
- A double tap next to a message opens its menu from code.
- Tap a photo or its preview to open it with a [Hero transition](lib/pages/chat/ui/chat_photo.dart).
- The last message is near the bottom edge, so the menu moves it up.

### Appearance

Each card has its own theme. The [presets](lib/pages/appearance/ui/appearance_styles.dart)
show brand colors, dividers, Russian labels and custom status indicators.
Try the [compact and opaque menus](lib/pages/appearance/ui/theme_styles.dart)
to compare spacing and surface styles.

Under Rows, open `Vertical toolbar` for the icon-only version. Each small row contains
one formatting or clipboard action.

### Lab

Under Rendering, open `Liquid Glass` to compare menu surfaces. On the web and on devices
that support shader filters, open `Shader test` to move and scale the glass over a fixed grid.

Menus for checking edge cases ([lab_page.dart](lib/pages/lab/ui/lab_page.dart)): every kind of submenu,
menus opened from code, listenable and status items, levels of different heights, a tall widget
and a widget near the bottom edge. Options on the page add header slivers, pin them, delay them,
add dividers and make every other load fail.
