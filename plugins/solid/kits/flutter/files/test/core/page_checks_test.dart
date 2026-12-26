import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../page_checks.dart';

/// Proves that the check for box letters is alive.
void main() {
  testWidgets('page_check_sees_box_letters', (tester) async {
    Future<List<String>?> boxes(String text, TextStyle style) async {
      await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: Text(text, style: style)));
      return tester.runAsync(() => boxedTexts(tester.allRenderObjects));
    }

    expect(await boxes('Für 5 €, „Ağrı“ − Привет', const TextStyle(fontFamily: 'Roboto')), isEmpty);
    expect(await boxes('a ێ', const TextStyle(fontFamily: 'Roboto')), ['ێ: not in Roboto']);
    expect(await boxes('Save', const TextStyle(fontSize: 14)), ['Save: no font']);
  });
}
