import 'dart:math';

import '../../../resources/assets/app_images.dart';

final class ChatMessage {
  /// `null` for the messages of the user.
  final String? author;
  final String? text;
  final AppImage? image;

  /// Use one labeled cell per row for the hiking plan.
  final bool verticalMenu;

  final int _initialViews;

  /// How many people left each reaction.
  final Map<String, int> reactions;

  ChatMessage({
    this.author,
    this.text,
    this.image,
    this.verticalMenu = false,
    int initialViews = 0,
    Map<String, int>? reactions,
  }) : assert(text != null || image != null),
       _initialViews = initialViews,
       reactions = reactions ?? {};

  bool get isMine => author == null;

  /// Each new reaction in the demo comes from a different viewer.
  int get viewerCount => max(_initialViews, reactionCount);

  int get reactionCount =>
      reactions.values.fold(0, (sum, count) => sum + count);
}
