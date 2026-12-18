import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yuno/src/internal/yuno_bridge.dart';
import 'package:yuno/yuno.dart';

import 'helpers/test_bridge.dart';

void main() {
  late MockYunoHostApi host;

  setUpAll(registerPayloadFallbacks);
  setUp(() => host = installMockHost());
  tearDown(() => YunoBridge.instance.resetForTesting());

  test('initialize forwards the api key to the native SDK', () async {
    await SdkPayments.initialize('sandbox_key');

    verify(() => host.initialize('sandbox_key')).called(1);
  });

  test('handleDeeplink forwards the uri and returns the native answer',
      () async {
    final handled = await SdkPayments.handleDeeplink(
      Uri.parse('myapp://payment?status=SUCCEEDED'),
    );

    expect(handled, isTrue);
    verify(() => host.handleDeeplink('myapp://payment?status=SUCCEEDED'))
        .called(1);
  });

  test('defaultShowLoading forwards the flag', () async {
    SdkPayments.defaultShowLoading(true);
    await Future<void>.value();

    verify(() => host.defaultShowLoading(true)).called(1);
  });

  test('defaultCreatePayment rejects a token that is not pending', () {
    expect(
      () => SdkPayments.defaultCreatePayment(<String, Object?>{'token': 'x'}),
      throwsStateError,
    );
  });
}
