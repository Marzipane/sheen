import 'dart:async';

import 'package:alchemist/alchemist.dart';

/// The golden config the apps use: CI goldens only (text as blocks, no shadows), no platform goldens, and none of
/// test/goldens' Roboto.
Future<void> testExecutable(FutureOr<void> Function() testMain) => AlchemistConfig.runWithConfig(
  config: const AlchemistConfig(platformGoldensConfig: PlatformGoldensConfig(enabled: false)),
  run: () async => testMain(),
);
