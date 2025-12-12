package com.paymate.paymate

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.provider.Settings
import android.text.TextUtils
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.paymate.paymate/gpay_detection"
    private var initialAction: String? = null
    
    companion object {
        var methodChannel: MethodChannel? = null
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent) {
        if (intent.getStringExtra("action") == "open_transaction_dialog") {
            initialAction = "open_transaction_dialog"
            // If channel is already ready, send message
             methodChannel?.invokeMethod("onGPayClosed", null)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel = channel
        
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "hasAccessibilityPermission" -> {
                    result.success(isAccessibilityServiceEnabled(this, GPayAccessibilityService::class.java))
                }
                "requestAccessibilityPermission" -> {
                    requestAccessibilityPermission()
                    result.success(null)
                }
                "checkInitialAction" -> {
                    if (initialAction == "open_transaction_dialog") {
                        initialAction = null // Clear it
                        result.success(true)
                    } else {
                        result.success(false)
                    }
                }
                "hasOverlayPermission" -> {
                    result.success(Settings.canDrawOverlays(this))
                }
                "requestOverlayPermission" -> {
                    val intent = Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, 
                        android.net.Uri.parse("package:$packageName"))
                    startActivity(intent)
                    result.success(null)
                }
                "checkPendingTransactions" -> {
                    // Just trigger the processing on Flutter side
                    result.success(true)
                }
                "testOverlay" -> {
                    try {
                        val overlayManager = OverlayManager(this)
                        overlayManager.show()
                        result.success(true)
                    } catch (e: Exception) {
                        e.printStackTrace()
                        result.error("OVERLAY_ERROR", e.message, null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun isAccessibilityServiceEnabled(context: Context, service: Class<out android.accessibilityservice.AccessibilityService>): Boolean {
        val am = context.getSystemService(Context.ACCESSIBILITY_SERVICE) as android.view.accessibility.AccessibilityManager
        val enabledServices = Settings.Secure.getString(context.contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES)
        
        if (TextUtils.isEmpty(enabledServices)) {
            return false
        }
        
        val colonSplitter = TextUtils.SimpleStringSplitter(':')
        colonSplitter.setString(enabledServices)
        
        val myService = android.content.ComponentName(context, service).flattenToString()
        
        while (colonSplitter.hasNext()) {
            val componentName = colonSplitter.next()
            if (componentName.equals(myService, ignoreCase = true)) {
                return true
            }
        }
        
        return false
    }

    private fun requestAccessibilityPermission() {
        val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
        startActivity(intent)
    }
}
