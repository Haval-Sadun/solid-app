import 'dart:io';

/// `dart tool/name_app.dart "Lina's Salon"`: the name under the icon; `flutter create` writes the last part of the ID there.
void main(List<String> args) {
  final text = args.single.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('"', '&quot;');
  // Android reads a plain ' in a label as a quote.
  _replace('android/app/src/main/AndroidManifest.xml', RegExp('android:label="[^"]*"'), 'android:label="${text.replaceAll("'", r"\'")}"');
  _replace('ios/Runner/Info.plist', RegExp(r'(?<=<key>CFBundle(Display)?Name</key>\s*<string>)[^<]*'), text);
}

void _replace(String path, Pattern from, String to) {
  final file = File(path), text = file.readAsStringSync();
  if (!text.contains(from))
    throw StateError('$path has changed, the app name must be set by hand');
  file.writeAsStringSync(text.replaceAll(from, to));
}
