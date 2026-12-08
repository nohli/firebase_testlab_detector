import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_testlab_detector_example/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('firebase_testlab_detector');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  // Renders a fresh example with the given native response and returns the texts it shows
  Future<List<String?>> shownTexts(WidgetTester tester, Future<Object?> Function(MethodCall) handler) async {
    messenger.setMockMethodCallHandler(channel, handler);
    await tester.pumpWidget(MyApp(key: UniqueKey()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return [for (final text in tester.widgetList<Text>(find.byType(Text))) text.data];
  }

  Future<void> expectResult(WidgetTester tester, Future<Object?> Function(MethodCall) handler, bool inTestLab) async {
    final runsInTestLab = await shownTexts(tester, (_) async => true);
    final runsOutsideTestLab = await shownTexts(tester, (_) async => false);
    expect(runsInTestLab, isNot(equals(runsOutsideTestLab)));
    expect(await shownTexts(tester, handler), inTestLab ? runsInTestLab : runsOutsideTestLab);
  }

  for (final value in [true, false, null]) {
    testWidgets('displays native Test Lab result $value', (tester) async {
      await expectResult(tester, (_) async => value, value == true);
    });
  }
  for (final error in [PlatformException(code: 'lookup_failed'), MissingPluginException()]) {
    testWidgets('handles ${error.runtimeType}', (tester) async {
      await expectResult(tester, (_) async => throw error, false);
    });
  }
}
