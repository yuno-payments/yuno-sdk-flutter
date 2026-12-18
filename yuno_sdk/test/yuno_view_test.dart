import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yuno/src/internal/bridge_handles.dart';
import 'package:yuno/yuno.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            SystemChannels.platform_views, (_) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform_views, null);
  });

  Widget host(YunoViewHandle handle) => Directionality(
        textDirection: TextDirection.ltr,
        child: Column(children: [YunoView(view: handle)]),
      );

  testWidgets(
    'follows the height reported by native on iOS',
    (tester) async {
      final handle = BridgeViewHandle('view_1');

      await tester.pumpWidget(host(handle));
      expect(tester.getSize(find.byType(YunoView)).height, 1);
      expect(find.byType(UiKitView), findsOneWidget);

      handle.heightNotifier.value = 240;
      await tester.pump();

      expect(tester.getSize(find.byType(YunoView)).height, 240);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'uses hybrid composition on Android',
    (tester) async {
      final handle = BridgeViewHandle('view_2');

      await tester.pumpWidget(host(handle));
      handle.heightNotifier.value = 120;
      await tester.pump();

      expect(find.byType(PlatformViewLink), findsOneWidget);
      expect(tester.getSize(find.byType(YunoView)).height, 120);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'is not available on other platforms',
    (tester) async {
      await tester.pumpWidget(host(BridgeViewHandle('view_3')));

      expect(tester.takeException(), isA<UnsupportedError>());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
