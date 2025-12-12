package com.paymate.paymate

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import android.widget.Toast
import android.os.Handler
import android.os.Looper

class GPayAccessibilityService : AccessibilityService() {

    private var isGPayInForeground = false
    private val GPAY_PACKAGE = "com.google.android.apps.nbu.paisa.user"
    private val handler = Handler(Looper.getMainLooper())

    override fun onAccessibilityEvent(event: AccessibilityEvent) {
        val packageName = event.packageName?.toString() ?: return

        // We only care about window state changes
        if (event.eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            // Debug Toast
            // Toast.makeText(applicationContext, "Pkg: $packageName", Toast.LENGTH_SHORT).show() 
            
            if (packageName == GPAY_PACKAGE) {
                if (!isGPayInForeground) {
                     isGPayInForeground = true
                     Toast.makeText(applicationContext, "GPay Detected", Toast.LENGTH_SHORT).show()
                }
            } else {
                // If previously GPay was foreground and now another pkg appears -> GPay closed/backgrounded
                if (isGPayInForeground) {
                    // Ignore transitions to Google Services, System UI, Settings (Biometrics)
                    if (packageName != "com.google.android.gms" && 
                        packageName != "com.android.systemui" &&
                        packageName != "com.android.settings" &&
                        packageName != "com.google.android.permissioncontroller" &&
                        packageName != "com.android.permissioncontroller") {
                        isGPayInForeground = false
                        Toast.makeText(applicationContext, "GPay Closed by $packageName", Toast.LENGTH_SHORT).show()
                        handleGPayClosed()
                    }
                }
            }
        }
    }

    private fun handleGPayClosed() {
        // Option 1: Notify Flutter if connected (so it can update UI if open)
        if (MainActivity.methodChannel != null) {
            handler.post {
                try {
                    MainActivity.methodChannel?.invokeMethod("onGPayClosed", null)
                } catch (e: Exception) {
                    // Channel might be closed
                }
            }
        }

        // Show Native Overlay
        try {
            val overlayManager = OverlayManager(this)
            overlayManager.show()
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    override fun onInterrupt() {
        // Service interrupted
    }
}
