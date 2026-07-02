/// Online-presence state for a user. Pure Dart — lives in the domain space so
/// entities can reference it without depending on Flutter/UI.
enum PresenceStatus { online, idle, dnd, offline }
