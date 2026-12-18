@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/messages.g.dart',
    swiftOut: 'ios/yuno/Sources/yuno/Messages.g.swift',
    kotlinOut:
        'android/src/main/kotlin/com/yuno_flutter/yuno_sdk_android/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.yuno_flutter.yuno_sdk_android'),
    dartPackageName: 'yuno',
  ),
)
library;

import 'package:pigeon/pigeon.dart';
