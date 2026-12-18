import Flutter
import SdkPayments
import UIKit

public final class YunoPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        registrar.publish(YunoPlugin())
    }
}
