import Flutter
import SdkPayments
import UIKit

public final class YunoPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        let plugin = YunoPlugin()
        YunoHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: plugin)
        registrar.publish(plugin)
    }
}

extension YunoPlugin: YunoHostApi {
    func initialize(apiKey: String, completion: @escaping (Result<Void, Error>) -> Void) {
        completion(.failure(Self.unimplemented("initialize")))
    }

    func handleDeeplink(url: String) throws -> Bool {
        throw Self.unimplemented("handleDeeplink")
    }

    func defaultShowLoading(isLoading: Bool) throws {
        throw Self.unimplemented("defaultShowLoading")
    }

    func createTransaction(transactionId: String, config: TransactionConfigPayload) throws {
        throw Self.unimplemented("createTransaction")
    }

    func start(
        transactionId: String,
        paymentSelected: PaymentMethodSelectedPayload,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        completion(.failure(Self.unimplemented("start")))
    }

    func startSplit(
        transactionId: String,
        paymentsSelected: [PaymentMethodSelectedPayload],
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        completion(.failure(Self.unimplemented("startSplit")))
    }

    func transactionHandleDeeplink(transactionId: String, url: String) throws -> Bool {
        throw Self.unimplemented("transactionHandleDeeplink")
    }

    func getPaymentMethodsViews(transactionId: String, types: [PaymentMethodTypePayload]) throws -> [String?] {
        throw Self.unimplemented("getPaymentMethodsViews")
    }

    func disposeTransaction(transactionId: String) throws {
        throw Self.unimplemented("disposeTransaction")
    }

    func submitProcess(processId: String) throws {
        throw Self.unimplemented("submitProcess")
    }

    func showDefaultView(processId: String) throws {
        throw Self.unimplemented("showDefaultView")
    }

    func runDefaultCreatePayment(requestId: String, completion: @escaping (Result<Void, Error>) -> Void) {
        completion(.failure(Self.unimplemented("runDefaultCreatePayment")))
    }

    func completeCreatePayment(requestId: String, errorMessage: String?) throws {
        throw Self.unimplemented("completeCreatePayment")
    }

    func completeShippingAddress(requestId: String, update: ShippingUpdatePayload?) throws {
        throw Self.unimplemented("completeShippingAddress")
    }

    private static func unimplemented(_ method: String) -> PigeonError {
        PigeonError(code: "UNIMPLEMENTED", message: "\(method) is not available yet on iOS", details: nil)
    }
}
