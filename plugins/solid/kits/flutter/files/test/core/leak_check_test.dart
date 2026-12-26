import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

/// Proves that the leak check is alive: this file leaks one controller on purpose and fails when nobody notices.
void main() {
  LeakTesting.collectedLeaksReporter = (leaks) => expect(leaks.notDisposed.map((leak) => leak.type), ['TextEditingController']);

  Future<void> openWithHelper(WidgetTester tester) => tester.pumpWidget(const _Leaky());

  testWidgets('leak_check_sees_a_forgotten_dispose', openWithHelper);
}

class _Leaky extends StatefulWidget {
  const _Leaky();

  @override
  State<_Leaky> createState() => _LeakyState();
}

class _LeakyState extends State<_Leaky> {
  final controller = TextEditingController();

  @override
  Widget build(BuildContext context) => const SizedBox();
}
