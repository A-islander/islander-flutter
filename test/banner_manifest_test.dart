import 'package:flutter_test/flutter_test.dart';
import 'package:islander_flutter/features/welcome/banner_manifest.dart';

void main() {
  Map<String, dynamic> item({
    String id = 'one',
    String host = BannerItem.allowedImageHost,
    num weight = 1,
    bool enabled = true,
  }) => {
    'id': id,
    'artistId': 'k4zb5Iu',
    'artistName': '岛民 k4zb5Iu',
    'imageUrl': 'https://$host/banner/$id.png',
    'placements': ['sidebar', 'welcome'],
    'weight': weight,
    'enabled': enabled,
  };

  test('manifest keeps valid enabled welcome artwork', () {
    final manifest = WelcomeBannerManifest.fromJson({
      'welcome': {'enabled': true, 'campaignId': 'welcome-202610'},
      'items': [
        item(),
        item(id: 'disabled', enabled: false),
        item(id: 'foreign', host: 'example.com'),
      ],
    });

    expect(manifest.enabled, isTrue);
    expect(manifest.campaignId, 'welcome-202610');
    expect(manifest.items.map((value) => value.id), ['one']);
  });

  test('weighted selection respects item boundaries', () {
    final items = [
      BannerItem.fromJson(item(id: 'one', weight: 1)),
      BannerItem.fromJson(item(id: 'two', weight: 3)),
    ];

    expect(selectWeightedBanner(items, 0).id, 'one');
    expect(selectWeightedBanner(items, .249).id, 'one');
    expect(selectWeightedBanner(items, .25).id, 'two');
    expect(selectWeightedBanner(items, .99).id, 'two');
  });
}
