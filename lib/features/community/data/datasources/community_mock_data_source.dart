import '../../domain/entities/channel_entity.dart';
import '../models/channel_model.dart';
import '../models/community_model.dart';

/// In-memory mock data source. Returns data-layer [CommunityModel]s (not raw
/// entities); the repository maps them up to the domain. Swappable for a remote
/// (HTTP/WS) source without touching the repository contract.
abstract class CommunityMockDataSource {
  Future<List<CommunityModel>> joinedCommunities();
  Future<List<CommunityModel>> discoverCommunities();
}

class CommunityMockDataSourceImpl implements CommunityMockDataSource {
  static const _channels = [
    ChannelModel(
      id: 'c1',
      name: 'welcome',
      type: ChannelType.announcement,
      category: 'Information',
    ),
    ChannelModel(id: 'c2', name: 'rules', type: ChannelType.text, category: 'Information'),
    ChannelModel(
      id: 'c3',
      name: 'general',
      type: ChannelType.text,
      category: 'Text Channels',
      unread: true,
    ),
    ChannelModel(id: 'c4', name: 'memes', type: ChannelType.text, category: 'Text Channels'),
    ChannelModel(id: 'c5', name: 'off-topic', type: ChannelType.text, category: 'Text Channels'),
    ChannelModel(
      id: 'c6',
      name: 'Lounge',
      type: ChannelType.voice,
      category: 'Voice Channels',
      connectedCount: 3,
    ),
    ChannelModel(
      id: 'c7',
      name: 'Gaming',
      type: ChannelType.voice,
      category: 'Voice Channels',
      connectedCount: 0,
    ),
  ];

  static const _joined = <CommunityModel>[
    CommunityModel(
      id: 's1',
      name: 'Flutter Devs',
      accentArgb: 0xFF5865F2,
      bannerArgb: 0xFF404EED,
      description: 'The largest community for Flutter & Dart developers.',
      memberCount: 128400,
      onlineCount: 12030,
      isJoined: true,
      unread: true,
      channels: _channels,
    ),
    CommunityModel(
      id: 's2',
      name: 'Design Hub',
      accentArgb: 0xFFEB459E,
      bannerArgb: 0xFFC03AC0,
      description: 'UI/UX designers sharing work, feedback and resources.',
      memberCount: 56200,
      onlineCount: 4300,
      isJoined: true,
      channels: _channels,
    ),
    CommunityModel(
      id: 's3',
      name: 'Indie Gamers',
      accentArgb: 0xFF57F287,
      bannerArgb: 0xFF2FA866,
      description: 'Play, build and talk about indie games.',
      memberCount: 89100,
      onlineCount: 9800,
      isJoined: true,
      channels: _channels,
    ),
  ];

  static const _discover = <CommunityModel>[
    CommunityModel(
      id: 'd1',
      name: 'AI Builders',
      accentArgb: 0xFF00A8FC,
      bannerArgb: 0xFF0077C2,
      description: 'Builders shipping with LLMs, agents and ML.',
      memberCount: 240500,
      onlineCount: 31200,
    ),
    CommunityModel(
      id: 'd2',
      name: 'Music Lounge',
      accentArgb: 0xFFF0B232,
      bannerArgb: 0xFFC78E1E,
      description: 'Share tracks, jam together and discover new artists.',
      memberCount: 71300,
      onlineCount: 6700,
    ),
    CommunityModel(
      id: 'd3',
      name: 'Crypto & Web3',
      accentArgb: 0xFF9B59B6,
      bannerArgb: 0xFF7D3C98,
      description: 'On-chain builders and traders.',
      memberCount: 153900,
      onlineCount: 18400,
    ),
    CommunityModel(
      id: 'd4',
      name: 'Photography',
      accentArgb: 0xFF1ABC9C,
      bannerArgb: 0xFF148F77,
      description: 'Show your shots and learn the craft.',
      memberCount: 42800,
      onlineCount: 3100,
    ),
    CommunityModel(
      id: 'd5',
      name: 'Startup Founders',
      accentArgb: 0xFFED4245,
      bannerArgb: 0xFFB83436,
      description: 'Founders helping founders go from 0 to 1.',
      memberCount: 98700,
      onlineCount: 8900,
    ),
  ];

  @override
  Future<List<CommunityModel>> joinedCommunities() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _joined;
  }

  @override
  Future<List<CommunityModel>> discoverCommunities() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return _discover;
  }
}
