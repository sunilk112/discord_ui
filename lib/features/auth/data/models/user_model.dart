import '../../domain/entities/user_entity.dart';

/// Data-layer model: knows how to (de)serialize and maps to the domain entity.
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.username,
    required super.email,
    super.avatarUrl,
    super.tag,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      tag: json['tag'] as String? ?? '0001',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'avatarUrl': avatarUrl,
        'tag': tag,
      };

  factory UserModel.fromEntity(UserEntity e) => UserModel(
        id: e.id,
        username: e.username,
        email: e.email,
        avatarUrl: e.avatarUrl,
        tag: e.tag,
      );
}
