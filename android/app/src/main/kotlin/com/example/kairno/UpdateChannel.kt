package com.example.kairno

import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageInstaller
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

/**
 * Installe les APK de GitHub (`lib/update/`). La permission n'existe que dans le
 * manifeste profile : une version release ne peut rien installer.
 */
class UpdateChannel(private val activity: Activity, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "kairno/update")
    private val installer = activity.packageManager.packageInstaller
    private val main = Handler(Looper.getMainLooper())

    /** L'installation en cours, et à qui en donner la suite. */
    private var session = NO_SESSION
    private var pending: MethodChannel.Result? = null

    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) = onStatus(intent)
    }

    init {
        channel.setMethodCallHandler(this)
        val filter = IntentFilter(ACTION)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            activity.registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            activity.registerReceiver(receiver, filter)
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        activity.unregisterReceiver(receiver)
        session = NO_SESSION
        pending = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "canInstall" -> result.success(canInstall())
            "openSettings" -> openSettings(result)
            "install" -> install(File(call.arguments as String), result)
            else -> result.notImplemented()
        }
    }

    private fun canInstall() =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            activity.packageManager.canRequestPackageInstalls()

    private fun openSettings(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            try {
                activity.startActivity(
                    Intent(
                        Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                        Uri.fromParts("package", activity.packageName, null),
                    ),
                )
            } catch (e: Exception) {
                return result.error("settings", e.message, null)
            }
        }
        result.success(null)
    }

    private fun install(apk: File, result: MethodChannel.Result) {
        // Un nouvel essai remplace le précédent.
        val old = session
        finish { it.success(false) }
        if (old != NO_SESSION) abandon(old)
        pending = result

        thread {
            var id = NO_SESSION
            try {
                val params = PackageInstaller.SessionParams(
                    PackageInstaller.SessionParams.MODE_FULL_INSTALL,
                )
                // Un APK d'une autre appli serait refusé.
                params.setAppPackageName(activity.packageName)
                params.setSize(apk.length())
                id = installer.createSession(params)
                installer.openSession(id).use { open ->
                    open.openWrite("kairno.apk", 0, apk.length()).use { out ->
                        apk.inputStream().use { it.copyTo(out) }
                        open.fsync(out)
                    }
                    main.post { commit(id, result) }
                }
            } catch (e: Exception) {
                if (id != NO_SESSION) abandon(id)
                main.post { if (pending === result) finish { it.error("install", e.message, null) } }
            }
        }
    }

    private fun commit(id: Int, result: MethodChannel.Result) {
        if (pending !== result) return abandon(id)
        session = id
        try {
            // Modifiable : Android y ajoute l'état de l'installation.
            val mutable =
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
            val status = PendingIntent.getBroadcast(
                activity,
                id,
                Intent(ACTION).setPackage(activity.packageName),
                PendingIntent.FLAG_UPDATE_CURRENT or mutable,
            )
            installer.openSession(id).use { it.commit(status.intentSender) }
        } catch (e: Exception) {
            abandon(id)
            finish { it.error("install", e.message, null) }
        }
    }

    private fun onStatus(intent: Intent) {
        if (intent.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, NO_SESSION) != session) return
        when (intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)) {
            PackageInstaller.STATUS_PENDING_USER_ACTION -> try {
                activity.startActivity(confirmation(intent))
            } catch (e: Exception) {
                val id = session
                finish { it.error("install", e.message, null) }
                abandon(id)
            }
            PackageInstaller.STATUS_SUCCESS -> finish { it.success(true) }
            PackageInstaller.STATUS_FAILURE_ABORTED -> finish { it.success(false) }
            else -> finish {
                it.error(
                    "install",
                    intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE),
                    null,
                )
            }
        }
    }

    private fun confirmation(intent: Intent): Intent? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(Intent.EXTRA_INTENT)
        }

    private fun finish(answer: (MethodChannel.Result) -> Unit) {
        val result = pending
        pending = null
        session = NO_SESSION
        result?.let(answer)
    }

    private fun abandon(id: Int) {
        try {
            installer.abandonSession(id)
        } catch (_: Exception) {
            // Déjà terminée.
        }
    }

    private companion object {
        const val ACTION = "com.example.kairno.UPDATE_STATUS"
        const val NO_SESSION = -1
    }
}
