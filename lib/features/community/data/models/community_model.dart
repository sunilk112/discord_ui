import '../../domain/entities/community_entity.dart';
import 'channel_model.dart';

class CommunityModel extends CommunityEntity {
  const CommunityModel({
    required super.id,
    required super.name,
    required super.accentArgb,
    super.description,
    super.memberCount,
    super.onlineCount,
    super.bannerArgb,
    super.isJoined,
    super.unread,
    super.channels,
  });

  factory CommunityModel.fromJson(Map<String, dynamic> json) => CommunityModel(
        id: json['id'] as String,
        name: json['name'] as String,
        accentArgb: json['accentArgb'] as int,
        description: json['description'] as String? ?? '',
        memberCount: json['memberCount'] as int? ?? 0,
        onlineCount: json['onlineCount'] as int? ?? 0,
        bannerArgb: json['bannerArgb'] as int?,
        isJoined: json['isJoined'] as bool? ?? false,
        unread: json['unread'] as bool? ?? false,
        channels: (json['channels'] as List<dynamic>?)
                ?.map((e) => ChannelModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'accentArgb': accentArgb,
        'description': description,
        'memberCount': memberCount,
        'onlineCount': onlineCount,
        'bannerArgb': bannerArgb,
        'isJoined': isJoined,
        'unread': unread,
        'channels':
            channels.whereType<ChannelModel>().map((c) => c.toJson()).toList(),
      };
}
