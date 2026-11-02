import Foundation
import Capacitor
import TelebirrPayBridge

/// Capacitor plugin the PWA calls as window.Capacitor.Plugins.TelebirrPay.pay(...).
/// Always resolves with { code, message } for payment outcomes; rejects only on programming
/// errors (missing parameters). The SDK result is only a hint: the server confirms the payment.
@objc(TelebirrPayPlugin)
public class TelebirrPayPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "TelebirrPayPlugin"
    public let jsName = "TelebirrPay"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "pay", returnType: CAPPluginReturnPromise)
    ]

    /// Must match a scheme in the app's Info.plist (CFBundleURLTypes).
    private static let defaultReturnScheme = "bahirandelivery"

    private var pendingCall: CAPPluginCall?
    private var activeScheme = TelebirrPayPlugin.defaultReturnScheme

    override public func load() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(onOpenURL(_:)),
            name: .capacitorOpenURL,
            object: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    /// Capacitor posts every URL the app is opened with. Hand the Telebirr return URL to the
    /// SDK so it can deliver the payment result to the delegate.
    @objc private func onOpenURL(_ notification: Notification) {
        guard let payload = notification.object as? [String: Any],
              let url = payload["url"] as? URL,
              url.scheme?.caseInsensitiveCompare(activeScheme) == .orderedSame else { return }
        TelebirrPayBridge.handleOpen(url)
    }

    @objc func pay(_ call: CAPPluginCall) {
        guard let appId = call.getString("appId"), !appId.isEmpty,
              let shortCode = call.getString("shortCode"), !shortCode.isEmpty,
              let receiveCode = call.getString("receiveCode"), !receiveCode.isEmpty else {
            call.reject("appId, shortCode and receiveCode are required")
            return
        }
        let requestedScheme = call.getString("returnApp") ?? ""
        let scheme = requestedScheme.isEmpty ? Self.defaultReturnScheme : requestedScheme

        // The user may have left the Telebirr app without finishing, so the SDK never called
        // back. Close that attempt as cancelled instead of locking out every later payment.
        if let previous = pendingCall {
            finish(previous, code: -3, message: "Superseded by a new payment attempt")
        }
        pendingCall = call
        activeScheme = scheme
        bridge?.saveCall(call)

        TelebirrPayBridge.pay(appId: appId, shortCode: shortCode, receiveCode: receiveCode, returnScheme: scheme) { [weak self] code, message in
            guard let self = self, let current = self.pendingCall else { return }
            self.finish(current, code: code, message: message)
        }
    }

    private func finish(_ call: CAPPluginCall, code: Int, message: String) {
        if pendingCall === call { pendingCall = nil }
        call.resolve(["code": code, "message": message])
        bridge?.releaseCall(call)
    }
}
