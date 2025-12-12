package com.paymate.paymate

import android.content.Context
import android.content.Context.MODE_PRIVATE
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Build
import android.provider.Settings
import android.util.TypedValue
import android.view.Gravity
import android.view.LayoutInflater
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class OverlayManager(private val context: Context) {

    private val windowManager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private var overlayView: View? = null

    private val categories = arrayOf(
        "Food", "Travel", "Shopping", "Entertainment", 
        "Health", "Education", "Bills", "Groceries", "Other"
    )
    
    // State
    private var selectedCategory = "Food"

    fun show() {
        if (!Settings.canDrawOverlays(context)) {
            Toast.makeText(context, "Overlay permission required", Toast.LENGTH_SHORT).show()
            return
        }

        if (overlayView != null) return // Already showing

        overlayView = LayoutInflater.from(context).inflate(R.layout.overlay_transaction, null)

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            else
                WindowManager.LayoutParams.TYPE_PHONE,
            WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or WindowManager.LayoutParams.FLAG_WATCH_OUTSIDE_TOUCH,
            PixelFormat.TRANSLUCENT
        )

        params.gravity = Gravity.CENTER
        
        // Setup Views
        val layoutMain = overlayView?.findViewById<View>(R.id.layoutMain)
        val layoutCategories = overlayView?.findViewById<View>(R.id.layoutCategories)
        
        val btnCategorySelect = overlayView?.findViewById<Button>(R.id.btnCategorySelect)
        val containerCategories = overlayView?.findViewById<LinearLayout>(R.id.containerCategories)
        val btnBackToForm = overlayView?.findViewById<Button>(R.id.btnBackToForm)

        val btnSave = overlayView?.findViewById<Button>(R.id.btnSave)
        val btnCancel = overlayView?.findViewById<Button>(R.id.btnCancel)
        val etAmount = overlayView?.findViewById<EditText>(R.id.etAmount)
        val etDescription = overlayView?.findViewById<EditText>(R.id.etDescription)
        
        // Init Button Text
        btnCategorySelect?.text = selectedCategory

        // Category Selection Logic
        btnCategorySelect?.setOnClickListener {
            layoutMain?.visibility = View.GONE
            layoutCategories?.visibility = View.VISIBLE
        }
        
        btnBackToForm?.setOnClickListener {
            layoutCategories?.visibility = View.GONE
            layoutMain?.visibility = View.VISIBLE
        }
        
        // Populate Categories
        containerCategories?.removeAllViews()
        for (cat in categories) {
            val catButton = Button(context)
            catButton.text = cat
            catButton.setTextColor(Color.WHITE)
            catButton.setBackgroundResource(R.drawable.input_field_bg) // Reuse bg
            catButton.isAllCaps = false
            catButton.gravity = Gravity.START or Gravity.CENTER_VERTICAL
            catButton.setPadding(32, 24, 32, 24)
            catButton.textSize = 16f
            
            // Add margin between buttons
            val layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, 
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
            layoutParams.setMargins(0, 0, 0, 16)
            catButton.layoutParams = layoutParams
            
            // Highlight selected
            if (cat == selectedCategory) {
               catButton.setTextColor(Color.parseColor("#22C55E")) // Green
            }

            catButton.setOnClickListener {
                selectedCategory = cat
                btnCategorySelect?.text = cat
                // Return to form
                layoutCategories?.visibility = View.GONE
                layoutMain?.visibility = View.VISIBLE
            }
            containerCategories?.addView(catButton)
        }

        btnCancel?.setOnClickListener {
            removeOverlay()
        }

        btnSave?.setOnClickListener {
            val amount = etAmount?.text.toString().toDoubleOrNull()
            val description = etDescription?.text.toString()
            
            if (amount != null && description.isNotEmpty()) {
                saveTransaction(amount, description, selectedCategory)
                removeOverlay()
                Toast.makeText(context, "Transaction Saved", Toast.LENGTH_SHORT).show()
            } else {
                Toast.makeText(context, "Please enter amount and description", Toast.LENGTH_SHORT).show()
            }
        }

        windowManager.addView(overlayView, params)
    }

    private fun removeOverlay() {
        if (overlayView != null) {
            windowManager.removeView(overlayView)
            overlayView = null
        }
    }

    private fun saveTransaction(amount: Double, description: String, category: String) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
        val key = "flutter.pending_transactions" 
        
        val existingJson = prefs.getString(key, "[]")
        val jsonArray = JSONArray(existingJson)
        
        val transaction = JSONObject()
        transaction.put("amount", amount)
        transaction.put("description", description)
        transaction.put("category", category)
        transaction.put("date", SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS", Locale.US).format(Date()))
        transaction.put("isGPay", true)
        
        jsonArray.put(transaction)
        
        prefs.edit().putString(key, jsonArray.toString()).apply()
        
        try {
            MainActivity.methodChannel?.invokeMethod("onProcessPendingTransactions", null)
        } catch (e: Exception) {
            // App not running
        }
    }
}
