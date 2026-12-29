import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

import 'helpers/web_widget_tests.dart';

/// Fails a widget test that leaves a disposable object undisposed
/// or keeps it after disposal.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  LeakTesting.enable();
  LeakTesting.settings = LeakTesting.settings.withIgnored(
    createdByTestHelpers: true,
  );
  if (kIsWeb) configureWebWidgetTests();
  await testMain();
}
