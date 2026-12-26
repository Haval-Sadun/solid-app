import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

/// Every widget test fails when app code forgets to dispose a controller, focus node, ticker or notifier.
/// Never add `withIgnored(createdByTestHelpers: true)`: it also hides leaks of pages opened by a helper such as `checkPage`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  WidgetController.hitTestWarningShouldBeFatal = true;
  LeakTesting.enable();
  LeakTracking.warnForUnsupportedPlatforms = false;
  WidgetsApp.debugAllowBannerOverride = false;
  await _loadFonts();
  await testMain();
}

/// Without this, tests draw every letter as a box: wrong widths, false contrast. Android's own Roboto, as in the design pages.
Future<void> _loadFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final family in (jsonDecode(await rootBundle.loadString('FontManifest.json')) as List).cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font in (family['fonts'] as List).cast<Map<String, dynamic>>())
      loader.addFont(rootBundle.load(font['asset'] as String));
    await loader.load();
  }
  final roboto = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold', 'Black'])
    roboto.addFont(File('../design/fonts/Roboto-$weight.ttf').readAsBytes().then(ByteData.sublistView));
  await roboto.load();
}
