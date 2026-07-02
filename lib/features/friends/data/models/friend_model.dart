import '../../../../core/domain/presence_status.dart';
import '../../domain/entities/friend_entity.dart';

class FriendModel extends FriendEntity {
  const FriendModel({
    required super.id,
    required super.name,
    required super.status,
    required super.relation,
    super.activity,
    super.mutualServers,
  });

  factory FriendModel.fromJson(Map<String, dynamic> json) => FriendModel(
        id: json['id'] as String,
        name: json['name'] as String,
        status: PresenceStatus.values.byName(json['status'] as String),
        relation: FriendRelation.values.byName(json['relation'] as String),
        activity: json['activity'] as String?,
        mutualServers: json['mutualServers'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'status': status.name,
        'relation': relation.name,
        'activity': activity,
        'mutualServers': mutualServers,
      };

  FriendModel copyWith({FriendRelation? relation}) => FriendModel(
        id: id,
        name: name,
        status: status,
        relation: relation ?? this.relation,
        activity: activity,
        mutualServers: mutualServers,
      );
}
