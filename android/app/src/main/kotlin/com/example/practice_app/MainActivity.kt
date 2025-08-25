package com.example.practice_app
import android.os.Build
import android.os.Bundle
import android.provider.CallLog
import android.app.role.RoleManager
import android.content.Context
import android.content.Intent
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "app.call_log"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canDelete" -> {
                        result.success(canDeleteCallLog())
                    }
                    "requestDialerRole" -> {
                        result.success(requestDialerRole())
                    }
                    "delete" -> {
                        val number = (call.argument<String>("number") ?: "").trim()
                        val timestamp = call.argument<Long>("timestamp") ?: 0L
                        try {
                            val ok = deleteCall(number, timestamp)
                            result.success(ok)
                        } catch (e: SecurityException) {
                            result.success(false) // missing permission or not default dialer
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun canDeleteCallLog(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val roleManager = getSystemService(Context.ROLE_SERVICE) as RoleManager
            roleManager.isRoleAvailable(RoleManager.ROLE_DIALER) &&
                    roleManager.isRoleHeld(RoleManager.ROLE_DIALER)
        } else {
            true // pre-Q usually ok if permission granted
        }
    }

    private fun requestDialerRole(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val roleManager = getSystemService(Context.ROLE_SERVICE) as RoleManager
            if (roleManager.isRoleAvailable(RoleManager.ROLE_DIALER)) {
                if (!roleManager.isRoleHeld(RoleManager.ROLE_DIALER)) {
                    val intent = roleManager.createRequestRoleIntent(RoleManager.ROLE_DIALER)
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(intent)
                }
                true
            } else false
        } else true
    }

    private fun deleteCall(numberRaw: String, ts: Long): Boolean {
        val cr = contentResolver

        // 1) strict: exact number + exact date
        val where1 = "${CallLog.Calls.NUMBER} = ? AND ${CallLog.Calls.DATE} = ?"
        val args1 = arrayOf(numberRaw, ts.toString())
        val count1 = cr.delete(CallLog.Calls.CONTENT_URI, where1, args1)
        if (count1 > 0) return true

        // 2) tolerant: ±60s window + ends-with number
        val windowMs = 60_000L
        val start = ts - windowMs
        val end = ts + windowMs

        val last7 = numberRaw.takeLast(7) // ends-with is safer than LIKE middle
        val where2 = "(${CallLog.Calls.DATE} BETWEEN ? AND ?) AND " +
                "(${CallLog.Calls.NUMBER} LIKE ? OR REPLACE(${CallLog.Calls.NUMBER}, ' ', '') LIKE ?)"
        val args2 = arrayOf(start.toString(), end.toString(), "%$last7", "%$last7")
        val count2 = cr.delete(CallLog.Calls.CONTENT_URI, where2, args2)
        return count2 > 0
    }
}
