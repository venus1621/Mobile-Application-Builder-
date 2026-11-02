package com.bahirandelivery.app.telebirr;

import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

// From EthiopiaPaySdkModule-*-release.aar (verified against the UAT AAR with javap).
import com.huawei.ethiopia.pay.sdk.api.core.data.PayInfo;
import com.huawei.ethiopia.pay.sdk.api.core.listener.PayCallback;
import com.huawei.ethiopia.pay.sdk.api.core.utils.PaymentManager;

/**
 * Capacitor plugin the PWA calls as window.Capacitor.Plugins.TelebirrPay.pay(...).
 * Always resolves with { code, message } for payment outcomes; rejects only on programming errors.
 * The SDK result is only a hint: the server confirms the payment itself.
 *
 * SDK result codes: 0 success, -1 unknown, -2 parameter error, -3 cancelled,
 * -10 Telebirr app not installed, -11 Telebirr app too old.
 * The SDK has no return-app parameter: the Telebirr app reports back through the SDK's own
 * exported PayService (merged from the AAR manifest) using this app's package name.
 */
@CapacitorPlugin(name = "TelebirrPay")
public class TelebirrPayPlugin extends Plugin {

    // One payment at a time. Released as soon as the SDK calls back.
    private PluginCall pendingCall;

    @PluginMethod
    public void pay(PluginCall call) {
        String appId = call.getString("appId");
        String shortCode = call.getString("shortCode");
        String receiveCode = call.getString("receiveCode");
        if (isBlank(appId) || isBlank(shortCode) || isBlank(receiveCode)) {
            call.reject("appId, shortCode and receiveCode are required");
            return;
        }

        // The user may have left the Telebirr app without finishing, so the SDK never called
        // back. Close that attempt as cancelled instead of locking out every later payment.
        PluginCall previous = pendingCall;
        pendingCall = null;
        if (previous != null) {
            resolve(previous, -3, "Superseded by a new payment attempt");
        }

        pendingCall = call;
        bridge.saveCall(call); // keep alive while the user is in the Telebirr app

        final PayInfo payInfo = new PayInfo.Builder()
                .setAppId(appId)
                .setShortCode(shortCode)
                .setReceiveCode(receiveCode)
                .build();

        getActivity().runOnUiThread(() -> {
            PaymentManager.getInstance().setPayCallback(new PayCallback() {
                @Override
                public void onPayCallback(int code, String errMsg) {
                    finish(code, errMsg);
                }
            });
            PaymentManager.getInstance().pay(getActivity(), payInfo);
        });
    }

    private void finish(int code, String message) {
        PluginCall call = pendingCall;
        pendingCall = null;
        if (call == null) return;
        resolve(call, code, message);
    }

    private void resolve(PluginCall call, int code, String message) {
        JSObject result = new JSObject();
        result.put("code", code);
        result.put("message", message == null ? "" : message);
        call.resolve(result);
        bridge.releaseCall(call);
    }

    private static boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }
}
