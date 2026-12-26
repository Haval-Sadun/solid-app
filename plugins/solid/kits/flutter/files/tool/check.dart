import 'dart:io';

/// The one check before every commit: `dart tool/check.dart`. Analyzer and all tests at the same time, only failures printed.
/// `--coverage` also lists the files the tests touch least.
Future<void> main(List<String> args) async {
  final coverage = args.contains('--coverage');
  final results = await Future.wait([
    Process.run('flutter', ['analyze', '--no-pub'], runInShell: true),
    Process.run('flutter', ['test', '--no-pub', '--reporter', 'failures-only', if (coverage) '--coverage'], runInShell: true),
  ]);
  for (final (name, result) in [('analyze', results[0]), ('test', results[1])]) {
    stdout.writeln('$name: ${result.exitCode == 0 ? 'OK' : 'FAILED'}');
    if (result.exitCode != 0)
      stdout.writeln('${result.stdout}${result.stderr}'.trim());
  }
  if (coverage && results[1].exitCode == 0)
    _leastTested().forEach(stdout.writeln);
  exitCode = results.any((result) => result.exitCode != 0) ? 1 : 0;
}

List<String> _leastTested() {
  final files = <(double, String)>[];
  for (final block in File('coverage/lcov.info').readAsStringSync().split('end_of_record')) {
    int number(String key) => int.parse(RegExp('^$key:(\\d+)', multiLine: true).firstMatch(block)?[1] ?? '0');
    final path = RegExp(r'^SF:(.+)$', multiLine: true).firstMatch(block)?[1]?.trim();
    if (path != null && !path.contains('l10n') && number('LF') > 0)
      files.add((number('LH') / number('LF'), path));
  }
  files.sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final (part, path) in files.where((file) => file.$1 < 0.8)) '${(part * 100).round()} % tested: $path'];
}
