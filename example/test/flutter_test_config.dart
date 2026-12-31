import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  if (kIsWeb) {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    final messenger = binding.defaultBinaryMessenger;
    const platform = SystemChannels.platform;
    setUp(() {
      // The web test engine never replies to the haptic feedback request
      // that the menu awaits before opening.
      messenger.setMockMessageHandler(platform.name, (message) {
        if (platform.codec.decodeMethodCall(message).method ==
            'HapticFeedback.vibrate') {
          return Future.value(platform.codec.encodeSuccessEnvelope(null));
        }
        return messenger.delegate.send(platform.name, message);
      });
    });
  }
  await testMain();
}
