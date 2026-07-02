import 'package:equatable/equatable.dart';

enum ChannelType { text, voice, announcement }

/// A channel within a community (server).
class ChannelEntity extends Equatable {
  const ChannelEntity({
    required this.id,
    required this.name,
    required this.type,
    this.category = 'Text Channels',
    this.unread = false,
    this.connectedCount = 0,
  });

  final String id;
  final String name;
  final ChannelType type;
  final String category;
  final bool unread;

  /// Number of members currently connected (voice channels).
  final int connectedCount;

  @override
  List<Object?> get props => [id, name, type, category, unread, connectedCount];
}
