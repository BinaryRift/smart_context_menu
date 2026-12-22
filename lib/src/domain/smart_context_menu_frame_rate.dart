import 'package:flutter/foundation.dart' show immutable;

/// How often Web Glass updates the page image shared by the menu panels.
///
/// Set [SmartContextMenuConfig.webGlassFrameRate] to [auto], [once] or
/// a positive [limit] in frames per second.
@immutable
final class SmartContextMenuFrameRate {
  /// Follow Flutter frames without imposing a fixed frame rate.
  static const auto = SmartContextMenuFrameRate._(null);

  /// Keep the page image captured when the menu opens.
  ///
  /// Later changes, including images that finish loading, remain visible
  /// outside the glass but do not appear in the captured page.
  static const once = SmartContextMenuFrameRate._(0);

  /// The maximum updates per second, zero for [once] or null for [auto].
  final int? maxFramesPerSecond;

  const SmartContextMenuFrameRate._(this.maxFramesPerSecond);

  /// Limit page captures to [framesPerSecond], which must be positive.
  ///
  /// A limit above Flutter's frame rate does not create extra frames.
  const SmartContextMenuFrameRate.limit(int framesPerSecond)
    : assert(framesPerSecond > 0, 'The frame rate must be positive.'),
      maxFramesPerSecond = framesPerSecond;

  @override
  bool operator ==(Object other) =>
      other is SmartContextMenuFrameRate &&
      maxFramesPerSecond == other.maxFramesPerSecond;

  @override
  int get hashCode => maxFramesPerSecond.hashCode;
}
