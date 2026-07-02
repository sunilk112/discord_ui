import 'package:equatable/equatable.dart';

/// Pure domain representation of an authenticated user. No serialization or
/// framework concerns live here — the data layer maps to/from this.
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.username,
    required this.email,
    this.avatarUrl,
    this.tag = '0001',
  });

  final String id;
  final String username;
  final String email;
  final String? avatarUrl;

  /// Discord-style 4-digit discriminator shown as `name#1234`.
  final String tag;

  String get handle => '$username#$tag';

  @override
  List<Object?> get props => [id, username, email, avatarUrl, tag];
}
