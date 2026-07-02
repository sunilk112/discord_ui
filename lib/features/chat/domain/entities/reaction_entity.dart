import 'package:equatable/equatable.dart';

/// An emoji reaction aggregated on a message.
class ReactionEntity extends Equatable {
  const ReactionEntity({
    required this.emoji,
    required this.count,
    this.reactedByMe = false,
  });

  final String emoji;
  final int count;
  final bool reactedByMe;

  ReactionEntity copyWith({int? count, bool? reactedByMe}) => ReactionEntity(
        emoji: emoji,
        count: count ?? this.count,
        reactedByMe: reactedByMe ?? this.reactedByMe,
      );

  @override
  List<Object?> get props => [emoji, count, reactedByMe];
}
