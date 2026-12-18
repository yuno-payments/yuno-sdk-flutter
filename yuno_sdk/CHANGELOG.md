## Unreleased

- feat: rebuild the plugin on the Yuno SDK 3.x (iOS `SdkPayments` 3.4.0, Android `android-sdk` 3.4.0). The 1.x API is removed; the new API arrives in the following changes
- feat: distribute iOS through Swift Package Manager only. CocoaPods is no longer supported
- feat: raise the minimum versions to Flutter 3.27, iOS 14 and Android API 23
- feat: add the 2.0.0 Dart API mirroring the native Yuno SDK 3.x: `SdkPayments`, `TransactionConfig`, `Transaction`, `TransactionController`, `PaymentListController` and the `YunoView` widget. The native bridges arrive in the following changes
- docs: add a contributor guide (`AGENTS.md`) covering how to build, test and change the SDK

## 1.0.19

- feat: update native Android SDK to 2.22.0
- feat: update native iOS SDK to 2.23.1
- feat: expose the native status message to merchants via `YunoPaymentState.message`
  and `YunoEnrollmentState.message` (new `YunoStatusMessage` with `source`, `code`,
  `reason`, `raw`, `context`)

## 1.0.18

- feat: update native Android SDK to 2.21.1
- feat: update native iOS SDK to 2.21.2

## 1.0.17

- feat: update native Android SDK to 2.17.3
- docs: add public repository and issue tracker links to pub.dev page

## 1.0.16

- feat: update native Android SDK to 2.17.2

## 1.0.15

- fix: Android one-time token (OTT) and payment status were not delivered to the app when running on native Android SDK 2.15.0 or newer
- feat: update native Android SDK to 2.17.1 and iOS SDK to 2.18.0

## 1.0.14
- fix: update native Android SDK to 2.15.1

## 1.0.13
- feat: update native Android SDK to 2.15.0
- feat: update native iOS SDK to 2.16.0

## 1.0.12
- feat: update native Android SDK to 2.13.4
- feat: add cross-platform appearance support via `YunoConfig.appearance`
- feat: Android font resolution normalizes font names automatically (e.g. "Dancing Script" resolves to "dancingscript" resource)
- feat: platform-specific configs (`IosConfig.appearance` / `AndroidConfig.appearance`) take priority over shared `YunoConfig.appearance`

## 1.0.9
- feat: update native Android SDK to 2.13.0
- feat: update native iOS SDK to 2.14.1
- feat: add language support for Hindi, Bengali, Malayalam, and Urdu

## 1.0.5
- fix: Button colors appearing as clear/transparent when not explicitly configured
- fix: Update yuno_sdk_platform_interface to ^0.7.2
- fix: Update yuno_sdk_foundation to ^1.0.5

## 1.0.4
- fix: Update all dependencies to resolve conflicts
- fix: Update yuno_sdk_core to ^0.4.0
- fix: Update yuno_sdk_platform_interface to ^0.7.1
- fix: Update yuno_sdk_android to ^1.0.4
- fix: Update yuno_sdk_foundation to ^1.0.4

## 1.0.3
- feat: update native Android SDK to 2.10.0
- feat: update native iOS SDK to 2.11.1
- feat: update yuno_sdk_platform_interface to 0.7.0

## 1.0.2
- feat: update native Android SDK to 2.8.1
- feat: update native iOS SDK to 2.9.0
- fix: support Kotlin 2.x and Compose Compiler plugin compatibility on Android

## 1.0.1
- fix: Update Android native SDK to 2.6.5 (corrects version from 1.0.0)

## 1.0.0
- feat: upgrade native sdks

## 0.9.1
- feat: upgrade native sdks

## 0.8.0
 - feat: upgrade native sdks

## 0.7.1
  - fix: upgrade yuno_sdk_platform_interfaces
## 0.7.0
- fix: grammar error

    Instead of:

  ```dart
    var status = YunoStatus.succeded
  ```

  Do:

  ```dart
   var status = YunoStatus.succeeded
  ```
- feat: Yuno SDK upgraded
- feat: Readme Updated
## 0.6.0
- feat: Yuno SDK upgrade
## 0.5.1
- fix: Upgrade yuno_sdk_foundation_package
## 0.5.0
- feat: Yuno SDK Seamless Supported for Android & iOS
- feat: Code improvements
- feat: Upgrade Dart SDK
- fix: Upgrade pro-guard rules for Android
## 0.4.1
- bugFix: Valuenotifier did not update OTT in IOS
## 0.4.0
- feat: README improvements
- feat: Native SDKs upgraded
- feat: Yuno platform interface testing
## 0.3.0
- feat: Readme updated
- feat: Code improvements
- feat: Coverage 98.7%
- feat: Native Android and IOS SDK's Upgraded to 1.19.0 version
- fix: On Android, the ProGuard rules were updated to resolve issues encountered when generating APK's or AAB's in release mode.
## 0.2.0
- feat: enrollment support for android
- fix: documentation
## 0.1.0 - Android & IOS
- feat: Yuno initialization
- feat: Yuno start checkout
- feat: Yuno start payment lite
- feat: Yuno continue payment
- feat: Yuno create payment
- feat: Yuno payment result
- feat: Yuno start payment
