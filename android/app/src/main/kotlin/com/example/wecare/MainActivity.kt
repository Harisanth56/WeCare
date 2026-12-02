package com.example.wecare

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.provider.ContactsContract
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.example.wecare/assistant"
        private const val REQ_CALL_PHONE = 4101
        private const val REQ_READ_CONTACTS = 4102
    }

    private var pendingCallNumber: String? = null
    private var pendingCallResult: MethodChannel.Result? = null
    private var pendingContactQuery: String? = null
    private var pendingContactResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "directCall" -> {
                        val number = call.argument<String>("phoneNumber")?.trim().orEmpty()
                        if (number.isEmpty()) {
                            result.success(false)
                        } else {
                            handleDirectCall(number, result)
                        }
                    }
                    "searchContacts" -> {
                        val query = call.argument<String>("query")?.trim().orEmpty()
                        handleSearchContacts(query, result)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun handleDirectCall(phoneNumber: String, result: MethodChannel.Result) {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CALL_PHONE)
            == PackageManager.PERMISSION_GRANTED
        ) {
            result.success(placeCallIntent(phoneNumber, useActionCall = true))
            return
        }
        pendingCallNumber = phoneNumber
        pendingCallResult = result
        ActivityCompat.requestPermissions(
            this,
            arrayOf(Manifest.permission.CALL_PHONE),
            REQ_CALL_PHONE,
        )
    }

    private fun placeCallIntent(phoneNumber: String, useActionCall: Boolean): Boolean {
        return try {
            val action = if (useActionCall) Intent.ACTION_CALL else Intent.ACTION_DIAL
            val intent = Intent(action, Uri.parse("tel:$phoneNumber")).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun handleSearchContacts(query: String, result: MethodChannel.Result) {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.READ_CONTACTS)
            == PackageManager.PERMISSION_GRANTED
        ) {
            result.success(queryDeviceContacts(query))
            return
        }
        pendingContactQuery = query
        pendingContactResult = result
        ActivityCompat.requestPermissions(
            this,
            arrayOf(Manifest.permission.READ_CONTACTS),
            REQ_READ_CONTACTS,
        )
    }

    private fun queryDeviceContacts(query: String): List<Map<String, String>> {
        val matches = mutableListOf<Map<String, String>>()
        val seen = mutableSetOf<String>()
        val normalizedQuery = query.lowercase().trim()
        val projection = arrayOf(
            ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME,
            ContactsContract.CommonDataKinds.Phone.NUMBER,
        )

        val cursor = contentResolver.query(
            ContactsContract.CommonDataKinds.Phone.CONTENT_URI,
            projection,
            null,
            null,
            "${ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME} ASC",
        ) ?: return matches

        cursor.use { c ->
            val nameIdx = c.getColumnIndex(ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME)
            val phoneIdx = c.getColumnIndex(ContactsContract.CommonDataKinds.Phone.NUMBER)
            while (c.moveToNext()) {
                val name = if (nameIdx >= 0) c.getString(nameIdx)?.trim().orEmpty() else ""
                val phone = if (phoneIdx >= 0) c.getString(phoneIdx)?.trim().orEmpty() else ""
                if (name.isEmpty() || phone.isEmpty()) continue
                if (normalizedQuery.isNotEmpty() &&
                    !name.lowercase().contains(normalizedQuery)
                ) {
                    continue
                }
                val key = "${name.lowercase()}|${phone.replace(Regex("[^0-9+]"), "")}"
                if (seen.add(key)) {
                    matches.add(mapOf("name" to name, "phone" to phone))
                    if (matches.size >= 15) break
                }
            }
        }
        return matches
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        when (requestCode) {
            REQ_CALL_PHONE -> {
                val number = pendingCallNumber
                val res = pendingCallResult
                pendingCallNumber = null
                pendingCallResult = null
                if (number != null && res != null) {
                    val granted = grantResults.isNotEmpty() &&
                        grantResults[0] == PackageManager.PERMISSION_GRANTED
                    res.success(placeCallIntent(number, useActionCall = granted))
                }
            }
            REQ_READ_CONTACTS -> {
                val query = pendingContactQuery
                val res = pendingContactResult
                pendingContactQuery = null
                pendingContactResult = null
                if (query != null && res != null) {
                    val granted = grantResults.isNotEmpty() &&
                        grantResults[0] == PackageManager.PERMISSION_GRANTED
                    if (granted) {
                        res.success(queryDeviceContacts(query))
                    } else {
                        res.success(emptyList<Map<String, String>>())
                    }
                }
            }
        }
    }
}
