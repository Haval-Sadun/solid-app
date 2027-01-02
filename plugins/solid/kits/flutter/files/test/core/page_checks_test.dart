import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../page_checks.dart';

/// Proves that the checks for box letters, faint parts and text sizes are alive.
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

  testWidgets('page_check_sees_faint_edges_and_choices', (tester) async {
    Future<List<String>> faint(Color edge, {required bool tick, Color chosen = const Color(0xFFDCE9FB)}) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(scaffoldBackgroundColor: Colors.white),
        home: Scaffold(
          body: Column(children: [
            Padding(padding: const EdgeInsets.all(16), child: TextField(decoration: InputDecoration(enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: edge))))),
            SegmentedButton<int>(showSelectedIcon: tick, style: SegmentedButton.styleFrom(selectedBackgroundColor: chosen), segments: const [ButtonSegment(value: 1, label: Text('One')), ButtonSegment(value: 2, label: Text('Two'))], selected: const {1}, onSelectionChanged: (_) {}),
          ]),
        ),
      ));
      await tester.pumpAndSettle();
      return faintParts(tester);
    }

    expect(await faint(const Color(0xFFD9D3C8), tick: false), [startsWith('text field'), startsWith('segmented button')]);
    expect(await faint(const Color(0xFF767676), tick: true), isEmpty);
    expect(await faint(const Color(0xFF767676), tick: false, chosen: const Color(0xFF1565C0)), isEmpty);
  });

  testWidgets('page_check_sees_faint_icons', (tester) async {
    Future<List<String>> faint(Color color) async {
      await tester.pumpWidget(MaterialApp(home: Scaffold(backgroundColor: Colors.white, body: Center(child: Icon(Icons.lightbulb_outline, color: color)))));
      return faintParts(tester);
    }

    expect(await faint(const Color(0xFFFF7A59)), [startsWith('icon')]);
    expect(await faint(const Color(0xFFCF4A2A)), isEmpty);
  });

  testWidgets('page_check_sees_text_sizes_nearly_the_same', (tester) async {
    Future<List<String>> close(List<double> sizes) async {
      await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: Column(children: [for (final size in sizes) Text('Word', style: TextStyle(fontSize: size))])));
      return closeSizes(tester);
    }

    expect(await close([16, 17, 24]), ['16.0 and 17.0']);
    expect(await close([14, 16, 18, 24]), isEmpty);
  });

  testWidgets('page_check_sees_buttons_too_close', (tester) async {
    Future<List<String>> close(double gap) async {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: Row(mainAxisSize: MainAxisSize.min, children: [FilledButton(onPressed: () {}, child: const Text('One')), SizedBox(width: gap), OutlinedButton(onPressed: () {}, child: const Text('Two'))])))));
      return crowded(tester);
    }

    expect(await close(4), hasLength(1));
    expect(await close(8), isEmpty);
  });

  testWidgets('page_check_lets_menu_rows_lie_close', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MenuAnchor(
            menuChildren: [for (final word in ['Edit', 'Delete']) MenuItemButton(onPressed: () {}, child: Text(word))],
            builder: (context, menu, child) => TextButton(onPressed: menu.open, child: const Text('More')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
    expect(crowded(tester), isEmpty);
  });

  testWidgets('page_check_sees_lines_too_long_to_read', (tester) async {
    Future<List<String>> long(double width) async {
      await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: Center(child: SizedBox(width: width, child: Text('Some words to read. ' * 20, style: const TextStyle(fontSize: 16))))));
      return longLines(tester);
    }

    expect(await long(780), hasLength(1));
    expect(await long(600), isEmpty);
  });
}
