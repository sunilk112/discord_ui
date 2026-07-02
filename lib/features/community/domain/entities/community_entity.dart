import 'package:equatable/equatable.dart';

import 'channel_entity.dart';

/// A community / server. Drives the server rail, the channel list and the
/// discovery grid.
///
/// Colors are stored as ARGB ints so the domain layer stays free of `dart:ui`;
/// the presentation layer converts them to `Color` (see `community_colors_x`).
class CommunityEntity extends Equatable {
  const CommunityEntity({
    required this.id,
    required this.name,
    required this.accentArgb,
    this.description = '',
    this.memberCount = 0,
    this.onlineCount = 0,
    this.bannerArgb,
    this.isJoined = false,
    this.unread = false,
    this.channels = const [],
  });

  final String id;
  final String name;

  /// ARGB value for the server icon / banner accent.
  final int accentArgb;
  final int? bannerArgb;
  final String description;
  final int memberCount;
  final int onlineCount;
  final bool isJoined;
  final bool unread;
  final List<ChannelEntity> channels;

  /// First two letters / acronym used on the round server icon.
  String get iconLabel {
    final words =
        name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      final w = words.first;
      return (w.length >= 2 ? w.substring(0, 2) : w).toUpperCase();
    }
    return words.take(2).map((w) => w[0]).join().toUpperCase();
  }

  CommunityEntity copyWith({bool? isJoined, int? memberCount}) {
    return CommunityEntity(
      id: id,
      name: name,
      accentArgb: accentArgb,
      bannerArgb: bannerArgb,
      description: description,
      memberCount: memberCount ?? this.memberCount,
      onlineCount: onlineCount,
      isJoined: isJoined ?? this.isJoined,
      unread: unread,
      channels: channels,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, accentArgb, memberCount, isJoined, unread];
}
