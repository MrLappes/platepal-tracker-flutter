import 'dart:ui' show Brightness;

/// The ready-made avatars a user can pick for their side of the chat. Each
/// maps to one SVG under `assets/avatars/` and a die-cut variant under
/// `assets/avatars/dark/`.
enum ChatBuddy {
  avocado,
  strawberry,
  lemon,
  carrot,
  blueberry,
  toast,
  egg,
  onigiri,
  broccoli,
  mushroom;

  /// Shown until the user picks a buddy or a picture of their own.
  static const ChatBuddy fallback = ChatBuddy.avocado;

  /// Marks a stored avatar value as a buddy instead of a file path or URL.
  static const String scheme = 'buddy:';

  /// What is stored in the profile's avatar field for this buddy.
  String get avatarValue => '$scheme$name';

  String get lightPath => 'assets/avatars/buddy_$name.svg';
  String get darkPath => 'assets/avatars/dark/buddy_$name.svg';

  String pathFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkPath : lightPath;

  static bool isBuddyValue(String? avatarValue) =>
      avatarValue != null && avatarValue.startsWith(scheme);

  /// The buddy a stored avatar value names. Null for a picture of the user's
  /// own; [fallback] for nothing stored or a buddy this version does not know.
  static ChatBuddy? fromAvatarValue(String? avatarValue) {
    if (avatarValue == null || avatarValue.isEmpty) return fallback;
    if (!avatarValue.startsWith(scheme)) return null;
    final id = avatarValue.substring(scheme.length);
    return ChatBuddy.values.asNameMap()[id] ?? fallback;
  }
}
