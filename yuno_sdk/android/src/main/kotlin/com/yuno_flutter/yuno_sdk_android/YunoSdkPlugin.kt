package com.yuno_flutter.yuno_sdk_android

import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding

class YunoSdkPlugin : FlutterPlugin, ActivityAware, YunoHostApi {
    private lateinit var appContext: Context
    private var activityBinding: ActivityPluginBinding? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        appContext = binding.applicationContext
        YunoHostApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        YunoHostApi.setUp(binding.binaryMessenger, null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activityBinding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activityBinding = binding
    }

    override fun onDetachedFromActivity() {
        activityBinding = null
    }

    override fun initialize(apiKey: String, callback: (Result<Unit>) -> Unit) {
        callback(Result.failure(unimplemented("initialize")))
    }

    override fun handleDeeplink(url: String): Boolean = throw unimplemented("handleDeeplink")

    override fun defaultShowLoading(isLoading: Boolean) {
        throw unimplemented("defaultShowLoading")
    }

    override fun createTransaction(transactionId: String, config: TransactionConfigPayload) {
        throw unimplemented("createTransaction")
    }

    override fun start(
        transactionId: String,
        paymentSelected: PaymentMethodSelectedPayload,
        callback: (Result<Unit>) -> Unit,
    ) {
        callback(Result.failure(unimplemented("start")))
    }

    override fun startSplit(
        transactionId: String,
        paymentsSelected: List<PaymentMethodSelectedPayload>,
        callback: (Result<Unit>) -> Unit,
    ) {
        callback(Result.failure(unimplemented("startSplit")))
    }

    override fun transactionHandleDeeplink(transactionId: String, url: String): Boolean =
        throw unimplemented("transactionHandleDeeplink")

    override fun getPaymentMethodsViews(
        transactionId: String,
        types: List<PaymentMethodTypePayload>,
    ): List<String?> = throw unimplemented("getPaymentMethodsViews")

    override fun disposeTransaction(transactionId: String) {
        throw unimplemented("disposeTransaction")
    }

    override fun submitProcess(processId: String) {
        throw unimplemented("submitProcess")
    }

    override fun showDefaultView(processId: String) {
        throw unimplemented("showDefaultView")
    }

    override fun runDefaultCreatePayment(requestId: String, callback: (Result<Unit>) -> Unit) {
        callback(Result.failure(unimplemented("runDefaultCreatePayment")))
    }

    override fun completeCreatePayment(requestId: String, errorMessage: String?) {
        throw unimplemented("completeCreatePayment")
    }

    override fun completeShippingAddress(requestId: String, update: ShippingUpdatePayload?) {
        throw unimplemented("completeShippingAddress")
    }

    private fun unimplemented(method: String) =
        FlutterError("UNIMPLEMENTED", "$method is not available yet on Android", null)
}
