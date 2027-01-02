import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'project_rules.dart';

/// The project rules a machine can check; exceptions go into `project_rules.dart`. Each rule is also shown a bad example, so it can never pass by accident.
const _mayUse = {
  'models': {'models'},
  'services': {'core', 'models', 'services'},
  'repositories': {'core', 'models', 'services', 'repositories'},
  'viewModels': {'core', 'models', 'services', 'repositories', 'viewModels'},
  'views': {'core', 'models', 'viewModels', 'views'},
};

final _import = RegExp(r'''^import '(?:package:\w+/|(?:\.\./)+)(\w+)/''', multiLine: true);
final _widgets = RegExp(r'''^import 'package:(flutter/(material|widgets|cupertino)|material_ui/|cupertino_ui/)''', multiLine: true);
final _color = RegExp(r'Color\(0x|\b(Cupertino)?Colors\.(?!transparent)|fromARGB|fromRGBO|withOpacity|withValues|withAlpha|\bFontWeight\.');
final _size = RegExp(r'Radius\.circular\(\d|EdgeInsets\.\w+\([^)]*(?<![\w.])[1-9]|\b(fontSize|height|width|size|dimension|spacing|runSpacing|elevation|radius|blurRadius|letterSpacing|strokeWidth|thickness): -?[\d.]*[1-9]');

List<String> layerErrors(String layer, String source) => [
  for (final target in _import.allMatches(source).map((match) => match[1]!))
    if (_mayUse.containsKey(target) && !_mayUse[layer]!.contains(target)) '$layer must not import $target',
  if (layer != 'views' && layer != 'services' && _widgets.hasMatch(source)) '$layer must not import widgets',
];

List<String> viewModelErrors(String fileName, String source) {
  final name = fileName.split('_').map((part) => part[0].toUpperCase() + part.substring(1)).join();
  return [if (fileName.endsWith('_view_model') && !source.contains('class $name extends ')) '$fileName.dart must hold class $name'];
}

final _kept = RegExp(r'^\s*(return\s|((final|late|var) )*[\w.<>?]+( \w+)?\s+(\?\?)?=\s)');

/// A subscription nobody keeps can never be cancelled. The leak tracker does not see these.
List<String> listenErrors(String source) {
  final code = source.replaceAll(RegExp(r'(?<=^|\s)//[^\n]*', multiLine: true), '');
  return [
    for (final match in '.listen('.allMatches(code))
      if (!_kept.hasMatch(code.substring(_statementStart(code, match.start), match.start + 1))) 'keep and cancel: ${code.substring(code.lastIndexOf('\n', match.start) + 1, match.end).trim()}',
  ];
}

/// Where the statement around [at] begins: brackets that were closed on the way back belong to it.
int _statementStart(String code, int at) {
  var depth = 0;
  for (var i = at - 1; i >= 0; i--) {
    final sign = code[i];
    if (depth == 0 && '{};(['.contains(sign)) return i + 1;
    if (')]}'.contains(sign)) depth++;
    if ('([{'.contains(sign)) depth--;
  }
  return 0;
}

List<String> styleErrors(String source) => [
  for (final line in source.split('\n'))
    if (_color.hasMatch(line) || _size.hasMatch(line)) 'use the theme: ${line.trim()}',
];

/// The colours and sizes themselves are compared with DESIGN.md by `tool/check.sh`; here: that the theme has no others hidden in it.
List<String> themeErrors(String theme) => [
  if (RegExp(r'fromSeed|\bColors\.(?!transparent)|fromARGB|fromRGBO').hasMatch(theme)) 'theme.dart: write each colour as Color(0xFF……) from DESIGN.md',
  for (final line in theme.split('\n'))
    if (_size.hasMatch(line)) 'theme.dart: give the number a name from DESIGN.md: ${line.trim()}',
];

void main() {
  Iterable<File> dartFiles(String folder) => Directory(folder).existsSync() ? Directory(folder).listSync(recursive: true).whereType<File>().where((file) => file.path.endsWith('.dart')) : const [];
  List<String> check(String name, String folder, List<String> Function(File file, String source) rule) => [
    for (final file in dartFiles(folder))
      if (!accepted.containsKey('$name ${file.path.replaceAll(r'\', '/')}'))
        for (final error in rule(file, file.readAsStringSync())) '${file.path}: $error',
  ];

  test('rule_each_layer_imports_only_what_it_may', () {
    expect(layerErrors('views', "import '../services/api.dart';"), hasLength(1));
    expect(layerErrors('viewModels', "import 'package:app/views/page.dart';"), hasLength(1));
    expect(layerErrors('models', "import 'package:material_ui/material_ui.dart';"), hasLength(1));
    expect([for (final layer in _mayUse.keys) ...check('layers', 'lib/$layer', (_, source) => layerErrors(layer, source))], isEmpty);
  });

  test('rule_view_models_are_named_like_their_file', () {
    expect(viewModelErrors('login_view_model', 'class LoginBloc extends Bloc {}'), hasLength(1));
    expect(check('names', 'lib/viewModels', (file, source) => viewModelErrors(file.uri.pathSegments.last.replaceAll('.dart', ''), source)), isEmpty);
  });

  test('rule_every_subscription_is_kept', () {
    expect(listenErrors('    stream.listen(emit);'), hasLength(1));
    expect(listenErrors('    stream.where((x) => x.done).listen((x) => y = x);'), hasLength(1));
    expect(listenErrors('    _changes = stream.listen(emit);'), isEmpty);
    expect(listenErrors('    final StreamSubscription<int> a = stream.listen(emit);'), isEmpty);
    expect(listenErrors('    _changes =\n        stream\n            .where((x) { return x.done; })\n            .listen(emit);'), isEmpty);
    expect(listenErrors('    if (a) { b(); }\n    _changes ??= stream.listen(emit);'), isEmpty);
    expect(listenErrors('    _a = b;\n    stream\n        .where((x) => x.done)\n        .listen(emit);'), hasLength(1));
    expect(check('listen', 'lib', (_, source) => listenErrors(source)), isEmpty);
  });

  test('rule_styles_live_in_the_theme', () {
    for (final bad in ['TextStyle(fontSize: 14)', 'SizedBox(height: 0.5)', 'EdgeInsets.all(12)', 'AppTheme.water.withValues(alpha: 0.3)'])
      expect(styleErrors(bad), hasLength(1), reason: bad);
    for (final good in ['EdgeInsets.all(AppSizes.gap2)', 'SizedBox(height: AppSizes.gap)', 'width: 0'])
      expect(styleErrors(good), isEmpty, reason: good);
    expect(check('styles', 'lib/views', (_, source) => styleErrors(source)), isEmpty);
  });

  test('rule_the_theme_hides_no_other_colour_or_size', () {
    for (final bad in ['ColorScheme.fromSeed(seedColor: a)', 'final b = TextStyle(fontSize: 14);'])
      expect(themeErrors(bad), hasLength(1), reason: bad);
    expect(themeErrors('const primary = Color(0xFF1565C0);\nconst double radius = 16;'), isEmpty);
    expect(check('styles', 'lib/core', (file, source) => file.path.endsWith('theme.dart') ? themeErrors(source) : const []), isEmpty);
  });
}
