package ir.sharif.mp.campuslife

import android.Manifest
import android.app.Activity
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.hardware.fingerprint.FingerprintManager
import android.os.Build
import android.os.CancellationSignal
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.security.KeyStore
import java.security.MessageDigest
import javax.crypto.KeyGenerator
import javax.crypto.Mac
import javax.crypto.SecretKey

class MainActivity : FlutterActivity() {
    private var fileResult: MethodChannel.Result? = null
    private var backup: String? = null
    private var permissionResult: MethodChannel.Result? = null
    private var biometricCancellation: CancellationSignal? = null
    private val lockSettings by lazy { getSharedPreferences("campus_lock", MODE_PRIVATE) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "campuslife/device")
            .setMethodCallHandler(::onCampusCall)
    }

    private fun onCampusCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "syncReminders" -> {
                    @Suppress("UNCHECKED_CAST")
                    Reminders.sync(this, call.arguments as List<Map<String, Any>>)
                    result.success(null)
                }
                "requestAlerts" -> askForNotifications(result)
                "saveBackup" -> chooseFile(true, call.arguments as String, result)
                "openBackup" -> chooseFile(false, null, result)
                "hasPin" -> result.success(lockSettings.contains("pin"))
                "setPin" -> result.success(setPin(call.arguments as String))
                "checkPin" -> result.success(checkPin(call.arguments as String))
                "clearPin" -> {
                    result.success(lockSettings.edit().remove("pin").remove("tries").remove("until").commit())
                }
                "hasBiometric" -> result.success(lockSettings.getBoolean("biometric", false))
                "enableBiometric" -> authenticate(result, true)
                "unlockBiometric" -> authenticate(result, false)
                "disableBiometric" -> result.success(lockSettings.edit().putBoolean("biometric", false).commit())
                else -> result.notImplemented()
            }
        } catch (error: Exception) {
            result.error("campus_device", error.message, null)
        }
    }

    private fun askForNotifications(result: MethodChannel.Result) {
        val manager = getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT < 33 || checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) {
            result.success(manager.areNotificationsEnabled())
        } else if (permissionResult != null) {
            result.success(false)
        } else {
            permissionResult = result
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), NOTIFICATIONS)
        }
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, grants: IntArray) {
        super.onRequestPermissionsResult(code, permissions, grants)
        if (code == NOTIFICATIONS) {
            permissionResult?.success(grants.firstOrNull() == PackageManager.PERMISSION_GRANTED)
            permissionResult = null
        }
    }

    @Suppress("DEPRECATION")
    private fun chooseFile(save: Boolean, text: String?, result: MethodChannel.Result) {
        if (fileResult != null) {
            result.error("file_busy", null, null)
            return
        }
        val intent = Intent(if (save) Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType(if (save) "application/json" else "*/*")
        if (save) intent.putExtra(Intent.EXTRA_TITLE, "CampusLife-backup.json")
        startActivityForResult(intent, if (save) SAVE else OPEN)
        fileResult = result
        backup = text
    }

    @Deprecated("Activity result is routed through the platform file picker")
    override fun onActivityResult(code: Int, status: Int, data: Intent?) {
        super.onActivityResult(code, status, data)
        if (code != OPEN && code != SAVE) return
        val result = fileResult ?: return
        val text = backup
        fileResult = null
        backup = null
        val uri = data?.data
        if (status != Activity.RESULT_OK || uri == null) {
            result.success(if (code == SAVE) false else null)
            return
        }
        Thread {
            try {
                val response: Any = if (code == SAVE) {
                    checkNotNull(contentResolver.openOutputStream(uri, "wt")).bufferedWriter().use {
                        it.write(checkNotNull(text))
                    }
                    true
                } else {
                    checkNotNull(contentResolver.openInputStream(uri)).use {
                        val payload = ByteArrayOutputStream()
                        val buffer = ByteArray(8192)
                        while (true) {
                            val size = it.read(buffer)
                            if (size < 0) break
                            require(payload.size() + size <= MAX_BACKUP) { "Backup is larger than 32 MB" }
                            payload.write(buffer, 0, size)
                        }
                        payload.toString("UTF-8")
                    }
                }
                runOnUiThread { result.success(response) }
            } catch (error: Exception) {
                runOnUiThread { result.error("backup_io", error.message, null) }
            }
        }.start()
    }

    private fun pinDigest(pin: String): ByteArray {
        val keyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        val key = keyStore.getKey(KEY_ALIAS, null) as SecretKey? ?: KeyGenerator
            .getInstance(KeyProperties.KEY_ALGORITHM_HMAC_SHA256, "AndroidKeyStore").apply {
                init(KeyGenParameterSpec.Builder(KEY_ALIAS, KeyProperties.PURPOSE_SIGN).build())
            }.generateKey()
        return Mac.getInstance("HmacSHA256").run {
            init(key)
            doFinal(pin.toByteArray(Charsets.UTF_8))
        }
    }

    private fun setPin(pin: String): Boolean {
        if (!pin.matches(Regex("[0-9]{4}"))) return false
        return lockSettings.edit().putString("pin", Base64.encodeToString(pinDigest(pin), Base64.NO_WRAP))
            .remove("tries").remove("until").commit()
    }

    private fun checkPin(pin: String): Boolean {
        val now = System.currentTimeMillis()
        if (lockSettings.getLong("until", 0) > now) return false
        val stored = lockSettings.getString("pin", null) ?: return false
        if (MessageDigest.isEqual(pinDigest(pin), Base64.decode(stored, Base64.NO_WRAP))) {
            lockSettings.edit().remove("tries").remove("until").apply()
            return true
        }
        val tries = lockSettings.getInt("tries", 0) + 1
        val edit = lockSettings.edit().putInt("tries", if (tries >= 5) 0 else tries)
        if (tries >= 5) edit.putLong("until", now + 30_000)
        edit.commit()
        return false
    }

    @Suppress("DEPRECATION")
    private fun authenticate(result: MethodChannel.Result, enable: Boolean) {
        if (Build.VERSION.SDK_INT < 28 || biometricCancellation != null) {
            result.success(false)
            return
        }
        val ready = if (Build.VERSION.SDK_INT >= 30) {
            getSystemService(BiometricManager::class.java)
                .canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG) == BiometricManager.BIOMETRIC_SUCCESS
        } else {
            getSystemService(FingerprintManager::class.java)?.hasEnrolledFingerprints() == true
        }
        if (!ready) {
            result.success(false)
            return
        }
        var answered = false
        fun reply(success: Boolean) {
            if (answered) return
            answered = true
            biometricCancellation = null
            if (success && enable) {
                result.success(lockSettings.edit().putBoolean("biometric", true).commit())
            } else {
                result.success(success)
            }
        }
        val cancellation = CancellationSignal()
        biometricCancellation = cancellation
        val builder = BiometricPrompt.Builder(this)
            .setTitle("CampusLife")
            .setNegativeButton(getString(android.R.string.cancel), mainExecutor) { _, _ ->
                cancellation.cancel()
                reply(false)
            }
        if (Build.VERSION.SDK_INT >= 30) builder.setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_STRONG)
        builder.build().authenticate(cancellation, mainExecutor, object : BiometricPrompt.AuthenticationCallback() {
            override fun onAuthenticationSucceeded(value: BiometricPrompt.AuthenticationResult) = reply(true)
            override fun onAuthenticationError(code: Int, description: CharSequence) = reply(false)
        })
    }

    companion object {
        private const val OPEN = 341
        private const val SAVE = 342
        private const val NOTIFICATIONS = 343
        private const val MAX_BACKUP = 32 * 1024 * 1024
        private const val KEY_ALIAS = "campuslife.pin.hmac"
    }
}
