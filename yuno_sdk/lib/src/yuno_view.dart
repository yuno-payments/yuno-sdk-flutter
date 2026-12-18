import 'package:flutter/foundation.dart'
    show Factory, TargetPlatform, ValueListenable, defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

abstract class YunoViewHandle {
  String get viewId;

  ValueListenable<double> get height;
}

class YunoView extends StatelessWidget {
  const YunoView({super.key, required this.view});

  final YunoViewHandle view;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: view.height,
      builder: (context, height, _) => SizedBox(
        height: height,
        child: _NativeView(viewId: view.viewId),
      ),
    );
  }
}

class _NativeView extends StatelessWidget {
  const _NativeView({required this.viewId});

  static const _viewType = 'yuno/view';

  final String viewId;

  Map<String, Object?> get _creationParams => {'viewId': viewId};

  @override
  Widget build(BuildContext context) {
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => PlatformViewLink(
          viewType: _viewType,
          surfaceFactory: (context, controller) => AndroidViewSurface(
            controller: controller as AndroidViewController,
            gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
            hitTestBehavior: PlatformViewHitTestBehavior.opaque,
          ),
          onCreatePlatformView: (params) =>
              PlatformViewsService.initExpensiveAndroidView(
            id: params.id,
            viewType: _viewType,
            layoutDirection:
                Directionality.maybeOf(context) ?? TextDirection.ltr,
            creationParams: _creationParams,
            creationParamsCodec: const StandardMessageCodec(),
            onFocus: () => params.onFocusChanged(true),
          )
                ..addOnPlatformViewCreatedListener(params.onPlatformViewCreated)
                ..create(),
        ),
      TargetPlatform.iOS => UiKitView(
          viewType: _viewType,
          creationParams: _creationParams,
          creationParamsCodec: const StandardMessageCodec(),
          hitTestBehavior: PlatformViewHitTestBehavior.opaque,
        ),
      _ => throw UnsupportedError(
          'YunoView is only available on Android and iOS',
        ),
    };
  }
}
