import '../../../resources/assets/app_images.dart';
import 'chat_message.dart';

/// The messages of the chat, oldest first.
List<ChatMessage> demoMessages() => [
  ChatMessage(
    author: 'Anna',
    verticalMenu: true,
    text:
        'Saturday hike 🥾\n'
        'Lake trail · 12 km · 450 m climb\n\n'
        '08:00  Meet for coffee\n'
        '08:15  Train to Pine Valley\n'
        '09:00  Follow the river trail\n'
        '11:30  Photos at the lookout\n'
        '12:30  Lunch by the waterfall\n'
        '14:00  Walk back via the lake\n'
        '16:20  Train home\n\n'
        'What to bring\n'
        '• Hiking boots and a rain jacket\n'
        '• Water and a packed lunch\n'
        '• A warm layer for the summit\n'
        '• A hat and sunscreen\n'
        '• A spare pair of socks\n'
        '• Your train pass\n\n'
        'I’ll bring a paper map. Download the route before we leave, '
        'as there’s no signal past the bridge.',
    reactions: {'👍': 5, '❤️': 2},
  ),
  ChatMessage(author: 'Anna', text: 'Who is coming on Saturday?'),
  ChatMessage(
    text: 'Me! Where do we meet?',
    initialViews: 24,
    reactions: {'👍': 2, '❤️': 1},
  ),
  ChatMessage(
    author: 'Boris',
    text: 'At the station at 8. This is where we are going:',
  ),
  ChatMessage(
    author: 'Boris',
    image: AppImages.lake,
    reactions: {'👍': 180, '❤️': 60},
  ),
  ChatMessage(
    author: 'Chris',
    text:
        'Last time we took the trail along the river, and it was muddy '
        'after the rain, so bring proper boots. The view from the top is '
        'worth it, and on the way down there is a waterfall where we can '
        'stop for lunch.',
  ),
  ChatMessage(
    author: 'Chris',
    image: AppImages.waterfall,
    reactions: {'😮': 12},
  ),
  ChatMessage(
    text: 'I am in. I will bring snacks for everyone',
    initialViews: 4,
  ),
];

/// The chats a message can be forwarded to.
const chats = ['Family', 'Work', 'Running club', 'Anna', 'Boris'];

/// The demo assigns each reaction to a different viewer, reactions first.
String viewerName(int index) {
  if (index < _firstNames.length) return _firstNames[index];
  return personName(index);
}

/// Views and reactions in the demo are one minute apart, newest first.
String activityTime(int index) {
  final hour = (10 - index ~/ 60).toString().padLeft(2, '0');
  final minute = (59 - index % 60).toString().padLeft(2, '0');
  return 'Today at $hour:$minute';
}

const _firstNames = ['Anna', 'Boris', 'Chris', 'Diana', 'Emma', 'Felix'];
const _lastNames = ['Adams', 'Brown', 'Clark', 'Davis', 'Evans', 'Ford'];

/// The name of the [index]-th person who reacted to a message.
String personName(int index) {
  final first = _firstNames[index % _firstNames.length];
  final last = _lastNames[index ~/ _firstNames.length % _lastNames.length];
  return '$first $last';
}

/// The reaction of the [index]-th person who reacted to [message].
String reactionAt(ChatMessage message, int index) {
  var rest = index;
  for (final MapEntry(key: reaction, value: count)
      in message.reactions.entries) {
    if (rest < count) return reaction;
    rest -= count;
  }
  throw RangeError.index(index, message.reactions);
}
