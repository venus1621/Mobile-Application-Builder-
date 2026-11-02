package com.bahirandelivery.app;

import android.Manifest;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.Bundle;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;
import androidx.core.splashscreen.SplashScreen;
import com.getcapacitor.BridgeActivity;
import com.getcapacitor.Plugin;

public class MainActivity extends BridgeActivity {
    private static final int NOTIFICATION_PERMISSION_REQUEST_CODE = 1001;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        SplashScreen.installSplashScreen(this);
        registerTelebirrPayIfAvailable();
        super.onCreate(savedInstanceState);
        requestNotificationPermissionIfNeeded();
    }
    // The plugin is compiled only when the Telebirr SDK AAR is in android/app/libs (see app/build.gradle).
    // Without it the PWA sees no TelebirrPay plugin and uses the web checkout.
    @SuppressWarnings("unchecked")
    private void registerTelebirrPayIfAvailable() {
        try {
            registerPlugin((Class<? extends Plugin>)
                    Class.forName("com.bahirandelivery.app.telebirr.TelebirrPayPlugin"));
        } catch (ClassNotFoundException ignored) {
            // SDK not bundled in this build
        }
    }

    private void requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU
                && ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
                != PackageManager.PERMISSION_GRANTED) {
            ActivityCompat.requestPermissions(
                    this,
                    new String[]{Manifest.permission.POST_NOTIFICATIONS},
                    NOTIFICATION_PERMISSION_REQUEST_CODE
            );
        }
    }
}
