import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

enum PageLook { light, dark, rightToLeft, largeText }

const phone = Size(360, 640), tablet = Size(800, 1280);

/// `flutter test --dart-define=PICTURES=true test/views` also saves every look in `build/pictures/`.
const pictures = bool.fromEnvironment('PICTURES');
const _screens = String.fromEnvironment('SCREENS'); // only these, as in s01.s04_empty

/// Opens a page on a small phone (or a tablet, by [size]) in every look: nothing may overflow, be too small to tap, lack a label or be hard to read.
/// [open] pumps the real app at that page; the look comes from the phone settings, as for a user.
/// [rightToLeft]: a right-to-left language of the app, e.g. `Locale('ar')`; leave it out when the app has none.
void checkPage(String name, Future<void> Function(WidgetTester tester) open, {Locale? rightToLeft, Size size = phone}) {
  if (pictures && _screens.isNotEmpty && !_screens.split('.').any((screen) => '${name}_'.startsWith('${screen}_')))
    return;
  for (final look in PageLook.values) {
    if (look == PageLook.rightToLeft && rightToLeft == null)
      continue;
    testWidgets('page_${name}_fits_and_is_usable_${look.name}', (tester) async {
      final settings = tester.platformDispatcher;
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(settings.clearAllTestValues);
      settings.platformBrightnessTestValue = look == PageLook.dark ? Brightness.dark : Brightness.light;
      settings.textScaleFactorTestValue = look == PageLook.largeText ? 2 : 1;
      if (look == PageLook.rightToLeft) {
        settings.localeTestValue = rightToLeft!;
        settings.localesTestValue = [rightToLeft];
      }

      debugDisableShadows = !pictures;
      final semantics = tester.ensureSemantics();
      await open(tester);
      await tester.pumpAndSettle();

      if (pictures)
        await _save(tester, '${name}_${look.name}');
      debugDisableShadows = true;

      expect(tester.takeException(), isNull);
      expect(await tester.runAsync(() => boxedTexts(tester.allRenderObjects)), isEmpty, reason: 'These texts are drawn as boxes: use a text style of the theme (it names the font), or add a font that has these letters.');
      if (look == PageLook.rightToLeft)
        expect(Directionality.of(tester.element(find.byType(Navigator).first)), TextDirection.rtl);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  }
}

Future<void> _save(WidgetTester tester, String name) => tester.runAsync(() async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  final image = await layer.toImage(Offset.zero & tester.view.physicalSize, pixelRatio: 2);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  File('build/pictures/$name.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
  image.dispose();
});

/// Texts without a font name, and letters their font cannot draw: both are boxes in the pictures, so nobody could compare them with the design.
Future<List<String>> boxedTexts(Iterable<RenderObject> objects) async {
  final boxed = <String>{};
  Future<void> visit(InlineSpan? span, TextStyle? parent) async {
    if (span is! TextSpan)
      return;
    final style = parent?.merge(span.style) ?? span.style, text = span.text ?? '';
    if (text.trim().isNotEmpty && style?.fontFamily == null)
      boxed.add('$text: no font');
    else
      for (final letter in text.replaceAll(RegExp(r'[\s\u200B-\u200F\u2060-\u2069\uFE0F]'), '').characters.toSet())
        if (await _isBox(letter, style!))
          boxed.add('$letter: not in ${style.fontFamily}');
    for (final child in span.children ?? const <InlineSpan>[])
      await visit(child, style);
  }

  for (final object in objects.toList())
    await visit(object is RenderParagraph ? object.text : object is RenderEditable ? object.text : null, null);
  return boxed.toList();
}

final _boxes = <String, bool>{};

/// Draws the letter and one that no font has: the same picture means a box.
Future<bool> _isBox(String letter, TextStyle style) async {
  Future<List<int>> draw(String text) async {
    final painter = TextPainter(text: TextSpan(text: text, style: TextStyle(fontFamily: style.fontFamily, fontFamilyFallback: style.fontFamilyFallback, fontSize: 32)), textDirection: TextDirection.ltr)..layout();
    final recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder), Offset.zero);
    final picture = recorder.endRecording(), image = await picture.toImage(64, 64);
    final bytes = (await image.toByteData())!.buffer.asUint8List();
    painter.dispose();
    picture.dispose();
    image.dispose();
    return bytes;
  }

  return _boxes['${style.fontFamily} ${style.fontFamilyFallback} $letter'] ??= listEquals(await draw(letter), await draw('\u{10FFFE}'));
}
