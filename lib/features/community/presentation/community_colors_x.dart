import 'package:flutter/widgets.dart';

import '../domain/entities/community_entity.dart';

/// Presentation-layer bridge: converts the domain entity's ARGB ints into
/// Flutter [Color]s. Keeps `dart:ui` out of the domain layer.
extension CommunityColorsX on CommunityEntity {
  Color get accentColor => Color(accentArgb);

  /// Banner falls back to the accent when not set.
  Color get bannerColor => Color(bannerArgb ?? accentArgb);
}
