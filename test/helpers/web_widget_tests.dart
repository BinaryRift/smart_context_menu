import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

void configureWebWidgetTests() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  const platform = SystemChannels.platform;
  setUp(() {
    // The web test engine ignores platform messages. A long press awaits
    // this reply before opening the menu.
    messenger.setMockMessageHandler(platform.name, (message) {
      if (platform.codec.decodeMethodCall(message).method ==
          'HapticFeedback.vibrate') {
        return Future.value(platform.codec.encodeSuccessEnvelope(null));
      }
      return messenger.delegate.send(platform.name, message);
    });
  });

  _trackSceneCaptures();
}

void _trackSceneCaptures() {
  // Match individual scene captures, never an entire class of leaks.
  final unpaired = <(String, int)>{};
  setUp(() {
    final images = <ui.Image>[];
    void onAllocation(ObjectEvent event) {
      if (event is! ObjectCreated) return;
      final object = event.object;
      if (object is! ui.Image && object is! ui.Picture) return;
      final stack = StackTrace.current.toString();
      // CanvasKit reports Dart source paths. Skwasm reports function names.
      final canvasKit = stack.contains(
        '/engine/layer/layer_scene_builder.dart',
      );
      final skwasm = stack.contains('LayerScene.toImage');
      if (!canvasKit && !skwasm) return;
      if (object is ui.Image) {
        images.add(object);
      } else if ((canvasKit &&
              stack.contains('/engine/layer/layer_tree.dart')) ||
          (skwasm && stack.contains('LayerTree.flatten'))) {
        // LayerScene.toImage flattens the scene into a temporary picture.
        // The engine owns it and sends no corresponding disposal event.
        unpaired.add((object.runtimeType.toString(), identityHashCode(object)));
      }
    }

    FlutterMemoryAllocations.instance.addListener(onAllocation);
    addTearDown(() {
      FlutterMemoryAllocations.instance.removeListener(onAllocation);
      // The engine reports creation on the original image, but disposal
      // on its last clone. Verify that every handle has been released.
      for (final image in images) {
        if (image.debugDisposed &&
            image.debugGetOpenHandleStackTraces()?.isEmpty == true) {
          unpaired.add(('EngineImage', identityHashCode(image)));
        }
      }
    });
  });
  final report = LeakTesting.collectedLeaksReporter;
  LeakTesting.collectedLeaksReporter = (leaks) {
    report(
      Leaks({
        ...leaks.byType,
        LeakType.notDisposed: [
          for (final leak in leaks.notDisposed)
            if (!unpaired.contains((leak.type, leak.code))) leak,
        ],
      }),
    );
  };
}
