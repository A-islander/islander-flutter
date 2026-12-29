import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islander_flutter/core/router/app_router.dart';

import 'support/forum_fixture.dart';

void main() {
  const channel = MethodChannel('islander/game');
  for (final failed in [false, true]) {
    testWidgets(
      'song bar closes to home or reports launch failure ($failed)',
      (tester) async {
        final messenger = tester.binding.defaultBinaryMessenger;
        final exit = Completer<void>();
        final calls = <MethodCall>[];
        messenger.setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (failed) throw PlatformException(code: 'launch');
          await exit.future;
          return null;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
        await pumpForum(tester, ForumFixture(), size: const Size(390, 740));
        AppRouter.router.go('/sage');
        await pumpFrames(tester);
        await tester.tap(find.byTooltip('打开导航'));
        await pumpFrames(tester);
        await tester.tap(find.text('海浪之歌'));
        await pumpFrames(tester);
        expect(calls.single.method, 'openSongBar');
        expect(calls.single.arguments, isNull);
        expect(AppRouter.router.state.uri.path, '/sage');
        if (failed) {
          expect(find.textContaining('无法打开海浪之歌'), findsOneWidget);
        } else {
          exit.complete();
          await pumpFrames(tester);
          expect(AppRouter.router.state.uri.path, '/plate/0');
          expect(find.text('海浪之歌'), findsNothing);
          expect(AppRouter.router.canPop(), isFalse);
        }
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }

  testWidgets(
    'external site sidebar has no song bar',
    (tester) async {
      await pumpForum(tester, ForumFixture());
      expect(find.text('海浪之歌'), findsOneWidget);
      AppRouter.router.go('/s/x/plate/0');
      await pumpFrames(tester);
      expect(find.text('海浪之歌'), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
