import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
      expect(await faintParts(tester), isEmpty);
      expect(closeSizes(tester), isEmpty, reason: 'Text sizes that look nearly the same: make them one.');
      expect(crowded(tester), isEmpty, reason: 'At least 8 between two buttons.');
      expect(longLines(tester), isEmpty, reason: 'Keep the page narrower in a wide window.');
      semantics.dispose();
    });
  }
}

/// Buttons that stand closer together than 8, so a finger hits the wrong one (WCAG 2.5.8). Only the part one sees counts; the rows of a menu lie close on purpose.
List<String> crowded(WidgetTester tester) {
  final boxes = [
    for (final element in find.byWidgetPredicate((widget) => widget is ButtonStyleButton).hitTestable().evaluate())
      if (element.findAncestorWidgetOfExactType<InputDecorator>() == null && element.findAncestorWidgetOfExactType<MenuItemButton>() == null && !_inSegments(element)) tester.getRect(find.descendant(of: find.byElementPredicate((one) => one == element), matching: find.byType(Material)).first),
  ];
  return [
    for (var i = 0; i < boxes.length; i++)
      for (final other in boxes.skip(i + 1))
        if (math.max(math.max(other.left - boxes[i].right, boxes[i].left - other.right), math.max(other.top - boxes[i].bottom, boxes[i].top - other.bottom)) < 7.995) 'buttons at ${boxes[i].topLeft} and ${other.topLeft}',
  ];
}

bool _inSegments(Element element) {
  var inside = false;
  element.visitAncestorElements((one) => !(inside = one.widget is SegmentedButton));
  return inside;
}

/// Running text whose lines are too long to read (more than about 75 letters; 90 leaves room for narrow letters).
List<String> longLines(WidgetTester tester) => [
      for (final text in tester.renderObjectList<RenderParagraph>(find.byType(RichText)))
        if (text.text.toPlainText() case final words when words.length > 90)
          if (words.length * text.text.style!.fontSize! * 0.5 > text.size.width && text.size.width / (text.text.style!.fontSize! * 0.5) > 90) '"${words.substring(0, 30)}…" is ${text.size.width.round()} wide',
    ];

/// Text sizes on the page that nobody can tell apart (each step at least a tenth larger than the one before).
/// Left out: single signs, which are drawn to fit, and the label inside a field, which Flutter shrinks.
List<String> closeSizes(WidgetTester tester) {
  final sizes = <double>{};
  void visit(InlineSpan? span, TextStyle? parent) {
    if (span is! TextSpan)
      return;
    final style = parent?.merge(span.style) ?? span.style;
    if (style?.fontSize != null && RegExp(r'\p{L}{2}', unicode: true).hasMatch(span.text ?? '') && !(style!.fontFamily ?? '').contains('Icons'))
      sizes.add(style.fontSize!);
    for (final child in span.children ?? const <InlineSpan>[])
      visit(child, style);
  }

  for (final element in find.byType(RichText).evaluate())
    if (element.findAncestorWidgetOfExactType<InputDecorator>() == null)
      visit((element.widget as RichText).text, null);
  final list = sizes.toList()..sort();
  return [for (var i = 1; i < list.length; i++) if (list[i] / list[i - 1] < 1.095) '${list[i - 1]} and ${list[i]}'];
}

/// Parts on screen whose edge or chosen state is hard to see (WCAG 1.4.11, 3:1), measured on the real pixels: text fields, icons, and segmented buttons without a tick.
Future<List<String>> faintParts(WidgetTester tester) async {
  final size = tester.view.physicalSize / tester.view.devicePixelRatio, width = size.width.toInt(), height = size.height.toInt();
  final bytes = (await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & tester.view.physicalSize, pixelRatio: 1 / tester.view.devicePixelRatio);
    final data = await image.toByteData();
    image.dispose();
    return data!;
  }))!;
  Color at(double x, double y) {
    final place = (y.toInt().clamp(0, height - 1) * width + x.toInt().clamp(0, width - 1)) * 4;
    return Color.fromARGB(255, bytes.getUint8(place), bytes.getUint8(place + 1), bytes.getUint8(place + 2));
  }

  double apart(Color one, Color two) {
    final (a, b) = (one.computeLuminance(), two.computeLuminance());
    return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
  }

  final faint = <String>[];
  for (final edge in find.byWidgetPredicate((widget) => widget.runtimeType.toString() == '_BorderContainer').evaluate()) {
    final field = edge.findAncestorWidgetOfExactType<InputDecorator>();
    if (field == null || !field.decoration.enabled || find.byWidget(field).hitTestable().evaluate().isEmpty)
      continue;
    final box = tester.getRect(find.byElementPredicate((element) => element == edge));
    final best = [
      for (var i = -2; i <= 3; i++) ...[apart(at(box.left + i, box.center.dy), at(box.left - 3, box.center.dy)), if (box.bottom + 4 < height) apart(at(box.center.dx, box.bottom - i), at(box.center.dx, box.bottom + 3))],
    ].reduce(math.max);
    if (best < 2.995)
      faint.add('text field at ${box.topLeft}: its edge has a contrast of ${best.toStringAsFixed(1)}, at least 3');
  }

  Color ground(Rect box) {
    final seen = <Color, int>{};
    for (var y = box.top; y < box.bottom; y += 2)
      for (var x = box.left; x < box.right; x += 2)
        seen.update(at(x, y), (count) => count + 1, ifAbsent: () => 1);
    return seen.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  for (final group in find.byWidgetPredicate((widget) => widget is SegmentedButton).evaluate()) {
    final widget = group.widget as SegmentedButton;
    final buttons = find.descendant(of: find.byElementPredicate((element) => element == group), matching: find.byType(TextButton));
    final chosen = widget.segments.indexWhere((segment) => widget.selected.contains(segment.value)), other = widget.segments.indexWhere((segment) => !widget.selected.contains(segment.value));
    if (chosen < 0 || other < 0 || buttons.at(chosen).hitTestable().evaluate().isEmpty || buttons.at(other).hitTestable().evaluate().isEmpty || tester.widget<TextButton>(buttons.at(chosen)).onPressed == null)
      continue;
    int signs(int button) => find.descendant(of: buttons.at(button), matching: find.byType(Icon)).evaluate().length;
    final best = apart(ground(tester.getRect(buttons.at(chosen))), ground(tester.getRect(buttons.at(other))));
    if (best < 2.995 && signs(chosen) <= signs(other))
      faint.add('segmented button at ${tester.getTopLeft(buttons.at(chosen))}: the chosen one has a contrast of ${best.toStringAsFixed(1)} to the others, at least 3, or a tick');
  }
  // The ground is what most of the line around the icon shows; on a picture or gradient it can't be judged.
  for (final element in find.byType(Icon).hitTestable().evaluate()) {
    final off = element.findAncestorWidgetOfExactType<IconButton>()?.onPressed == null && element.findAncestorWidgetOfExactType<IconButton>() != null;
    final glyph = find.descendant(of: find.byElementPredicate((one) => one == element), matching: find.byType(RichText)).evaluate().firstOrNull?.widget as RichText?;
    final ink = glyph?.text.style?.color, box = tester.getRect(find.byElementPredicate((one) => one == element)), seen = <Color, int>{};
    if (off || ink == null || ink.a < 1 || element.findAncestorWidgetOfExactType<Opacity>() != null)
      continue;
    for (var i = 0.0; i < 1; i += 0.05)
      for (final place in [Offset(box.left + i * box.width, box.top), Offset(box.left + i * box.width, box.bottom), Offset(box.left, box.top + i * box.height), Offset(box.right, box.top + i * box.height)])
        seen.update(at(place.dx, place.dy), (count) => count + 1, ifAbsent: () => 1);
    final most = seen.entries.reduce((a, b) => a.value >= b.value ? a : b);
    if (most.value >= 40 && apart(ink, most.key) < 2.995)
      faint.add('icon at ${box.topLeft}: contrast ${apart(ink, most.key).toStringAsFixed(1)}, at least 3');
  }
  return faint;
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
