import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/app_router.dart';
import '../../main.dart';
import '../forum/forum_theme.dart';
import 'banner_manifest.dart';
import 'banner_repository.dart';

class StartupGreetingHost extends ConsumerStatefulWidget {
  const StartupGreetingHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<StartupGreetingHost> createState() =>
      _StartupGreetingHostState();
}

class _StartupGreetingHostState extends ConsumerState<StartupGreetingHost> {
  static const _budget = Duration(milliseconds: 1500);
  late final BannerRepository _repository;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _repository = BannerRepository();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryShow());
  }

  Future<void> _tryShow() async {
    if (_started) return;
    _started = true;
    final stopwatch = Stopwatch()..start();
    try {
      final manifest = await _repository.load().timeout(_budget);
      final storage = ref.read(storageServiceProvider);
      if (!manifest.enabled ||
          manifest.items.isEmpty ||
          storage.hasSeenWelcomeCampaign(manifest.campaignId)) {
        return;
      }

      final banner = selectWeightedBanner(
        manifest.items,
        Random().nextDouble(),
      );
      final context = rootNavigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      final remaining = _budget - stopwatch.elapsed;
      if (remaining <= Duration.zero) return;
      final provider = NetworkImage(banner.imageUrl.toString());
      await _warmImage(provider, context).timeout(remaining);
      if (!context.mounted || rootNavigatorKey.currentContext == null) return;

      await storage.markWelcomeCampaignSeen(manifest.campaignId);
      final dialogContext = rootNavigatorKey.currentContext;
      if (dialogContext == null || !dialogContext.mounted) return;
      unawaited(
        showDialog<void>(
          context: dialogContext,
          barrierColor: Colors.black.withValues(alpha: .62),
          builder: (_) => _GreetingDialog(banner: banner, image: provider),
        ),
      );
    } catch (_) {
      // Startup and offline use must never wait for campaign content.
    }
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

Future<void> _warmImage(ImageProvider provider, BuildContext context) {
  final result = Completer<void>();
  final stream = provider.resolve(createLocalImageConfiguration(context));
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (_, _) {
      if (!result.isCompleted) result.complete();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        stream.removeListener(listener);
      });
    },
    onError: (Object error, StackTrace? stackTrace) {
      stream.removeListener(listener);
      if (!result.isCompleted) result.completeError(error, stackTrace);
    },
  );
  stream.addListener(listener);
  return result.future;
}

class _GreetingDialog extends StatelessWidget {
  const _GreetingDialog({required this.banner, required this.image});

  final BannerItem banner;
  final ImageProvider image;

  @override
  Widget build(BuildContext context) {
    final palette = ForumPalette.of(context);
    final screen = MediaQuery.sizeOf(context);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 440,
          maxHeight: screen.height - 56,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 3, color: palette.accent),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 10, 10),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    color: palette.soft,
                    child: Text(
                      '?',
                      style: TextStyle(
                        color: palette.accent,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '岛民娘向你问好',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '关闭',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Flexible(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 18),
                color: palette.soft,
                alignment: Alignment.center,
                child: Image(
                  image: image,
                  fit: BoxFit.contain,
                  semanticLabel: '${banner.artistName} 绘制的岛民娘',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
              child: Text(
                '绘制：${banner.artistName}',
                textAlign: TextAlign.right,
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: palette.muted),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('进岛看看'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
