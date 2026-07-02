import '../../domain/entities/channel_entity.dart';

class ChannelModel extends ChannelEntity {
  const ChannelModel({
    required super.id,
    required super.name,
    required super.type,
    super.category,
    super.unread,
    super.connectedCount,
  });

  factory ChannelModel.fromJson(Map<String, dynamic> json) => ChannelModel(
        id: json['id'] as String,
        name: json['name'] as String,
        type: ChannelType.values.byName(json['type'] as String),
        category: json['category'] as String? ?? 'Text Channels',
        unread: json['unread'] as bool? ?? false,
        connectedCount: json['connectedCount'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'category': category,
        'unread': unread,
        'connectedCount': connectedCount,
      };
}
