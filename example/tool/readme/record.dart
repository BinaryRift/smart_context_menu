// Separate entry point for the README recordings. See capture.py.
import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show debugPrintSynchronously;
// ignore: deprecated_member_use
import 'package:flutter/material.dart' show ThemeMode;
import 'package:smart_context_menu_example/core/settings/settings_scope.dart';
import 'package:smart_context_menu_example/main.dart';
import 'package:smart_context_menu_example/pages/chat/ui/widgets/message_bubble.dart';
import 'package:smart_context_menu_example/pages/files/ui/widgets/file_row.dart';
import 'package:smart_context_menu_example/pages/files/ui/widgets/file_tile.dart';
import 'package:smart_context_menu_example/resources/assets/app_images.dart';

final binding = WidgetsFlutterBinding.ensureInitialized();
final clock = Stopwatch()..start();

Future<void> pause(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

File get signal => File('${Directory.systemTemp.path}/scm-video.txt');

void mark(String message) {
  if (Platform.isIOS) signal.writeAsStringSync(message);
  debugPrintSynchronously('README $message');
}

Future<void> main() async {
  final id = Platform.isIOS
      ? signal.readAsStringSync().trim()
      : binding.platformDispatcher.defaultRouteName.split('/').last;
  try {
    runApp(const ExampleApp());
    await binding.endOfFrame;
    final settings = find((w) => w is SettingsScope).widget as SettingsScope;
    settings.notifier!
      ..themeMode = const {'V2', 'V4', 'V5', 'V8', 'V10'}.contains(id)
          ? ThemeMode.dark
          : ThemeMode.light
      ..showTouches = true;
    await binding.waitUntilFirstFrameRasterized;
    await pause(750);
    final target = await prepare(id);
    if (id != 'V10') await rehearse(id, target);
    await pause(900);
    mark('READY $id ${target.dx},${target.dy}');
    await pause(2000);
    if (id == 'V11') {
      await openPhotoFromPreview(target);
    } else {
      await tap(target, hold: 800);
      await pause(460);
      if (Platform.isAndroid) await waitFor('Delete');
      await perform(id);
    }
    if (id == 'V4' || id == 'V5') {
      // Keep a clean edit point before the closing animation.
      await pause(1000);
      await dismiss(id);
    }
    await pause(1250);
    mark('DONE $id');
  } catch (error, stack) {
    mark('FAILED $id $error\n$stack');
  }
}

String menuMarker(String id) => switch (id) {
  'V4' => 'Shapes',
  'V5' => 'Italic',
  _ => 'Delete',
};

Future<void> dismiss(String id) async {
  // Outside the Appearance crops and the pinned Chat reactions.
  final outside = switch (id) {
    'V12' => const Offset(364, 236),
    _ => Platform.isIOS ? const Offset(388, 164) : const Offset(35, 91),
  };
  await tap(outside);
  await pause(850);
  if (lookup(label(menuMarker(id))) != null) {
    throw StateError('Menu still open');
  }
}

bool isLake(Widget w) =>
    w is MessageBubble && w.message.image == AppImages.lake;

// The double tap belongs to the row outside the photo. Let the first
// touch fade before the second one, then tap the preview itself.
Future<void> openPhotoFromPreview(Offset photo) async {
  final bubble = find(isLake);
  final right = photo.dx + bubble.size!.width / 2;
  final beside = Offset(
    (right + MediaQuery.sizeOf(bubble).width) / 2,
    photo.dy,
  );
  await tap(beside, hold: 60);
  await pause(245);
  await tap(beside.translate(5, 1), hold: 112);
  await waitFor('Delete');
  await pause(1160);
  await tap(photo, hold: 140);
  await waitFor('Photo');
}

// Warm up glass and the gestures that load extra UI before recording.
Future<void> rehearse(String id, Offset target) async {
  await pause(600);
  if (id == 'V11') {
    await openPhotoFromPreview(target);
    await pause(1000);
    Navigator.of(find(label('Photo'))).pop();
    await pause(1000);
    await waitFor('Hiking club');
    return;
  }
  await tap(target, hold: 900);
  await waitFor(menuMarker(id));
  await pause(1100);
  switch (id) {
    case 'V3':
      await press('More reactions', 420);
      await press('Collapse reactions', 420);
    case 'V4':
      await press('Shapes', 560);
      await press('Back', 480);
    case 'V5':
      // This sequence restores Bold and Align Left before it returns.
      await perform(id);
    case 'V9':
      await perform(id);
      await press('Back', 560);
    case 'V12':
      await press('Reactions', 1400);
      await waitFor('Anna Adams');
      await press('Back', 560);
  }
  await waitFor(menuMarker(id));
  await dismiss(id);
}

// Locate controls from the live example, including icon-only toolbar cells.
Element? lookup(bool Function(Widget) match, [Element? root]) {
  Element? result;
  void visit(Element e) {
    if (result != null) return;
    if (e.widget case Offstage(offstage: true) || Visibility(visible: false)) {
      return;
    }
    if (match(e.widget)) {
      result = e;
    } else {
      e.visitChildren(visit);
    }
  }

  visit(root ?? binding.rootElement!);
  return result;
}

Element find(bool Function(Widget) match) =>
    lookup(match) ?? (throw StateError('Widget missing'));

bool Function(Widget) label(String value) =>
    (w) =>
        w is Text && w.data == value ||
        w is Icon && w.semanticLabel == value ||
        w is Semantics && w.properties.label == value;

Future<void> waitFor(String name) async {
  for (var i = 0; i < 80; i++) {
    if (lookup(label(name)) != null) return;
    await pause(80);
  }
  throw StateError('Timed out waiting for $name');
}

Offset center(Element element) {
  final box = element.findRenderObject()! as RenderBox;
  return box.localToGlobal(box.size.center(Offset.zero));
}

Offset point(String name) {
  final e = lookup(label(name));
  if (e == null) throw StateError('Missing "$name"');
  return center(e);
}

// Navigate and position the anchor before the camera starts. Scroll in
// steps so lazy lists build the target, including the reversed chat list.
Future<Offset> position(bool Function(Widget) match, double y) async {
  final scroll = find(
    (w) =>
        w is Scrollable &&
        axisDirectionToAxis(w.axisDirection) == Axis.vertical,
  );
  final state = (scroll as StatefulElement).state as ScrollableState;
  final p = state.position;
  for (var i = 0; i < 16; i++) {
    final item = lookup(match, scroll);
    if (item != null) {
      final delta = center(item).dy - y;
      final dest =
          p.pixels + (p.axisDirection == AxisDirection.up ? -delta : delta);
      p.jumpTo(dest.clamp(p.minScrollExtent, p.maxScrollExtent));
      await binding.endOfFrame;
      return center(find(match));
    }
    p.jumpTo((p.pixels + 360).clamp(p.minScrollExtent, p.maxScrollExtent));
    await binding.endOfFrame;
  }
  throw StateError('Cannot position anchor');
}

Future<Offset> prepare(String id) async {
  final view = binding.platformDispatcher.views.first;
  final size = view.physicalSize / view.devicePixelRatio;
  final tab = switch (id) {
    'V1' || 'V8' || 'V9' => 0,
    'V2' || 'V3' || 'V6' || 'V7' || 'V11' || 'V12' => 1,
    'V4' || 'V5' => 2,
    'V10' => 3,
    _ => throw ArgumentError(id),
  };
  if (tab != 0) {
    final title = ['', 'Chat', 'Appearance', 'Lab'][tab];
    await tap(point(title).translate(0, -12));
    await waitFor(['', 'Hiking club', 'Default', 'Tall'][tab]);
    await pause(500);
  }
  switch (id) {
    case 'V11':
      return position(isLake, 395);
    case 'V12':
      return position(isLake, 165);
    case 'V1':
      return center(
        find((w) => w is FileTile && w.file.name == 'Contract.pdf'),
      );
    case 'V8':
    case 'V9':
      final backup = id == 'V8';
      return position(
        (w) =>
            w is FileRow &&
            w.file.name == (backup ? 'Backup.zip' : 'Notes.txt'),
        size.height - (backup ? 135 : 200),
      );
    case 'V4':
    case 'V5':
      return position(
        label(id == 'V4' ? 'Drawing toolbar' : 'Editing rows'),
        315,
      );
    case 'V10':
      await tap(point('Tall'));
      await pause(430);
      for (final name in ['Use menu surface', 'Pinned header']) {
        await tap(Offset(size.width - 58, point(name).dy));
        await pause(320);
      }
      if (lookup((w) => w is CupertinoSwitch && w.value) == null) {
        throw StateError('Header switches are off');
      }
      return position(label('Long root, short submenu'), 455);
    default:
      final prefix = switch (id) {
        'V2' => 'At the station',
        'V3' => 'Saturday hike',
        _ => 'Me! Where',
      };
      return position(
        (w) => w is Text && (w.data?.startsWith(prefix) ?? false),
        id == 'V3' ? 350 : 263,
      );
  }
}

int pointer = 0;
late Offset finger;
void down(Offset at) {
  finger = at;
  binding.handlePointerEvent(
    PointerDownEvent(
      pointer: ++pointer,
      position: at,
      timeStamp: clock.elapsed,
    ),
  );
}

void up() => binding.handlePointerEvent(
  PointerUpEvent(pointer: pointer, position: finger, timeStamp: clock.elapsed),
);

Future<void> tap(Offset at, {int hold = 105}) async {
  down(at);
  await pause(hold);
  up();
}

Future<void> move(Offset to, int ms, {bool flick = false}) async {
  final from = finger;
  final watch = Stopwatch()..start();
  while (true) {
    await binding.endOfFrame;
    final t = watch.elapsedMicroseconds / (ms * 1000);
    // Keep the release velocity even when the last frame arrives late.
    final next = Offset.lerp(
      from,
      to,
      flick ? t : Curves.easeInOutSine.transform(t.clamp(0.0, 1.0)),
    )!;
    binding.handlePointerEvent(
      PointerMoveEvent(
        pointer: pointer,
        position: next,
        delta: next - finger,
        timeStamp: clock.elapsed,
      ),
    );
    finger = next;
    if (t >= 1) break;
  }
}

Future<void> drag(Offset from, Offset to, int ms) async {
  down(from);
  await move(to, ms);
  await pause(100);
  up();
}

Future<void> press(String name, int after) async {
  await tap(point(name));
  await pause(after);
}

void checkSelection(String name, bool selected) {
  if (lookup(
        (w) =>
            w is Semantics &&
            w.properties.label == name &&
            w.properties.selected == selected,
      ) ==
      null) {
    throw StateError('Unexpected selection for $name');
  }
}

// Measure the outer scroll view through the pinned arrow. The expanded
// picker has a scroll view of its own, so start both drags on the message.
Future<void> scrollHike({required bool downwards}) async {
  final arrow = find(
    label(downwards ? 'Collapse reactions' : 'More reactions'),
  );
  final p = Scrollable.of(arrow).position;
  final distance = downwards ? p.extentBefore : p.extentAfter;
  if (distance < 1) throw StateError('No room to scroll the hike');
  final from = Offset(225, downwards ? 306 : 556);
  final delta = (distance + 30) * (downwards ? 1 : -1);
  await drag(from, from.translate(0, delta), downwards ? 1270 : 990);
  await pause(600);
  if ((downwards ? p.extentBefore : p.extentAfter) > 1) {
    throw StateError('Hike did not reach the edge');
  }
}

Future<void> perform(String id) async {
  switch (id) {
    case 'V1':
    case 'V2':
      final file = id == 'V1';
      final end = point('Delete');
      down(file ? point('Open').translate(0, -10) : point('Reply'));
      await pause(155);
      if (file) {
        await move(point('Rename').translate(0, -10), 680);
      }
      await move(
        Offset(file ? end.dx + 70 : end.dx + 45, end.dy),
        file ? 1020 : 1700,
      );
      await pause(210);
      up();
      await pause(420);
    case 'V3':
      await press('More reactions', 660);
      await scrollHike(downwards: true);
      await press('Collapse reactions', 760);
      await scrollHike(downwards: false);
    case 'V4':
      checkSelection('Brush', true);
      await press('Pen', 590);
      await press('Shapes', 1240);
      point('Star');
      await press('Back', 420);
      checkSelection('Pen', true);
    case 'V5':
      await press('Italic', 450);
      await press('Center', 1000);
      checkSelection('Italic', true);
      checkSelection('Center', true);
      await press('Align Left', 450);
      await press('Italic', 350);
      checkSelection('Bold', true);
      checkSelection('Italic', false);
      checkSelection('Align Left', true);
    case 'V6':
      await waitFor('3/24 reacted');
      await pause(770);
      await press('3/24 reacted', 1680);
      point('Today at 10:59');
      for (var i = 0; i < 4; i++) {
        await drag(const Offset(264, 706), const Offset(264, 244), 690);
        await pause(i == 1 ? 1050 : 510);
        final last = lookup(label('Today at 10:36'));
        if (last != null && center(last).dy < 790) break;
      }
      await pause(920);
      point('Today at 10:36');
      await press('Back', 470);
      point('3/24 reacted');
    case 'V7':
      await waitFor('3/24 reacted');
      await pause(770);
      down(point('Reply'));
      await pause(400);
      await move(point('Pin'), 750);
      await move(Offset(20, point('Delete').dy + 55), 780);
      await pause(220);
      up();
      await pause(550);
      point('3/24 reacted');
    case 'V8':
      await press('Share', 1080);
      await press('Back', 1000);
      await tap(const Offset(65, 196));
      await pause(560);
    case 'V9':
      await press('Share', 690);
      await press('Messages', 1500);
      final start = point('Chris');
      await drag(start, start.translate(79, 0), 650);
      await pause(720);
      point('Chris');
      await drag(start, start.translate(183, 0), 930);
      await pause(500);
      point('Messages');
    case 'V10':
      // A tall menu opens scrolled to its bottom. Reveal the stripes first.
      await drag(const Offset(306, 208), const Offset(306, 414), 1050);
      await pause(520);
      await drag(const Offset(306, 408), const Offset(306, 185), 2160);
      await pause(510);
      await drag(const Offset(306, 185), const Offset(306, 408), 1900);
      await pause(330);
    case 'V12':
      await pause(480);
      point('240');
      await press('Reactions', 1550);
      point('Anna Adams');
      const start = Offset(203, 720);
      // Release while moving so the first flick reaches the page loader.
      down(start);
      await move(const Offset(203, 220), 235, flick: true);
      up();
      await waitFor('Chris Davis');
      await pause(600);
      await drag(start, const Offset(203, 430), 710);
      await pause(450);
      point('Today at 10:39');
  }
}
