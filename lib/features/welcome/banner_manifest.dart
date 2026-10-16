class BannerItem {
  const BannerItem({
    required this.id,
    required this.artistId,
    required this.artistName,
    required this.imageUrl,
    required this.placements,
    required this.weight,
  });

  static const allowedImageHost = 'island-image.oss-cn-beijing.aliyuncs.com';

  final String id;
  final String artistId;
  final String artistName;
  final Uri imageUrl;
  final Set<String> placements;
  final double weight;

  factory BannerItem.fromJson(Map<String, dynamic> json) {
    final imageUrl = Uri.parse(json['imageUrl'] as String? ?? '');
    final rawPlacements = json['placements'];
    final weight = (json['weight'] as num?)?.toDouble() ?? 0;
    if ((json['id'] as String? ?? '').isEmpty ||
        (json['artistId'] as String? ?? '').isEmpty ||
        (json['artistName'] as String? ?? '').isEmpty ||
        imageUrl.scheme != 'https' ||
        imageUrl.host != allowedImageHost ||
        rawPlacements is! List ||
        weight <= 0) {
      throw const FormatException('Invalid banner item');
    }
    return BannerItem(
      id: json['id'] as String,
      artistId: json['artistId'] as String,
      artistName: json['artistName'] as String,
      imageUrl: imageUrl,
      placements: rawPlacements.whereType<String>().toSet(),
      weight: weight,
    );
  }
}

class WelcomeBannerManifest {
  const WelcomeBannerManifest({
    required this.campaignId,
    required this.enabled,
    required this.items,
  });

  final String campaignId;
  final bool enabled;
  final List<BannerItem> items;

  factory WelcomeBannerManifest.fromJson(Map<String, dynamic> json) {
    final welcome = json['welcome'];
    final rawItems = json['items'];
    if (welcome is! Map || rawItems is! List) {
      throw const FormatException('Invalid banner manifest');
    }
    final campaignId = welcome['campaignId'] as String? ?? '';
    if (campaignId.isEmpty) {
      throw const FormatException('Missing welcome campaign');
    }

    final items = <BannerItem>[];
    for (final raw in rawItems) {
      if (raw is! Map || raw['enabled'] != true) continue;
      try {
        final item = BannerItem.fromJson(Map<String, dynamic>.from(raw));
        if (item.placements.contains('welcome')) items.add(item);
      } on FormatException {
        // Ignore one damaged entry without disabling the whole campaign.
      }
    }
    return WelcomeBannerManifest(
      campaignId: campaignId,
      enabled: welcome['enabled'] == true,
      items: List.unmodifiable(items),
    );
  }
}

BannerItem selectWeightedBanner(List<BannerItem> items, double unitValue) {
  if (items.isEmpty) throw StateError('No welcome banners');
  final total = items.fold<double>(0, (sum, item) => sum + item.weight);
  var cursor = unitValue.clamp(0, .999999999) * total;
  for (final item in items) {
    cursor -= item.weight;
    if (cursor < 0) return item;
  }
  return items.last;
}
