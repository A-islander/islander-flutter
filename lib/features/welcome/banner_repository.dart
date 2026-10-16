import 'package:dio/dio.dart';
import 'banner_manifest.dart';

class BannerRepository {
  BannerRepository({Dio? client})
    : _client =
          client ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(milliseconds: 1200),
              receiveTimeout: const Duration(milliseconds: 1200),
            ),
          ),
      _ownsClient = client == null;

  static const manifestUrl =
      'https://island-image.oss-cn-beijing.aliyuncs.com/banner/manifest.json';

  final Dio _client;
  final bool _ownsClient;

  Future<WelcomeBannerManifest> load() async {
    final response = await _client.get<Map<String, dynamic>>(manifestUrl);
    final data = response.data;
    if (data == null) throw const FormatException('Empty banner manifest');
    return WelcomeBannerManifest.fromJson(data);
  }

  void dispose() {
    if (_ownsClient) _client.close(force: true);
  }
}
