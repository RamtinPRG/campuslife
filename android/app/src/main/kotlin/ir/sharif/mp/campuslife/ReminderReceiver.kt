package ir.sharif.mp.campuslife

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Reminders.ACTION) {
            val id = intent.data?.lastPathSegment ?: return
            val item = Reminders.find(context, id) ?: return
            if (item.optLong("when") != intent.getLongExtra("when", -1L)) return
            Reminders.notify(context, item)
        } else {
            Reminders.reschedule(context)
        }
    }
}

internal object Reminders {
    const val ACTION = "ir.sharif.mp.campuslife.REMIND"
    private const val CHANNEL = "campus_deadlines"
    private fun storage(context: Context) = context.getSharedPreferences("campus_reminders", Context.MODE_PRIVATE)

    private fun entries(context: Context): List<JSONObject> {
        val array = JSONArray(storage(context).getString("items", "[]"))
        return List(array.length()) { array.getJSONObject(it) }
    }

    fun find(context: Context, id: String): JSONObject? = entries(context).firstOrNull { it.optString("id") == id }

    private fun intent(context: Context, item: JSONObject): PendingIntent {
        val id = item.getString("id")
        val delivery = Intent(context, ReminderReceiver::class.java).apply {
            action = ACTION
            data = Uri.Builder().scheme("campuslife").authority("reminder").appendPath(id).build()
            putExtra("when", item.optLong("when"))
        }
        return PendingIntent.getBroadcast(context, 0, delivery, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
    }

    fun sync(context: Context, values: List<Map<String, Any>>) {
        val manager = context.getSystemService(AlarmManager::class.java)
        val next = values.map { JSONObject(it) }
        val nextById = next.associateBy { it.getString("id") }
        val notifier = context.getSystemService(NotificationManager::class.java)
        val old = entries(context)
        val oldById = old.associateBy { it.getString("id") }
        for (item in old) {
            val id = item.getString("id")
            if (nextById[id]?.optLong("when") != item.optLong("when")) {
                manager.cancel(intent(context, item))
                notifier.cancel(id, 0)
            }
        }
        check(storage(context).edit().putString("items", JSONArray(next).toString()).commit())
        for (item in next) {
            val earlier = oldById[item.optString("id")]
            if (earlier?.optLong("when") != item.optLong("when")) schedule(context, manager, item)
        }
    }

    fun reschedule(context: Context) {
        val manager = context.getSystemService(AlarmManager::class.java)
        for (item in entries(context)) schedule(context, manager, item)
    }

    private fun schedule(context: Context, manager: AlarmManager, item: JSONObject) {
        val at = item.getLong("when")
        if (at > System.currentTimeMillis()) {
            if (Build.VERSION.SDK_INT < 31 || manager.canScheduleExactAlarms()) {
                manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent(context, item))
            } else {
                manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent(context, item))
            }
        }
    }

    fun notify(context: Context, item: JSONObject) {
        val manager = context.getSystemService(NotificationManager::class.java)
        if (!manager.areNotificationsEnabled()) return
        val open = Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        val pending = PendingIntent.getActivity(context, 0, open, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(NotificationChannel(CHANNEL, "CampusLife reminders", NotificationManager.IMPORTANCE_DEFAULT))
            Notification.Builder(context, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        manager.notify(item.getString("id"), 0, builder.setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(item.getString("title")).setContentText(item.getString("body"))
            .setAutoCancel(true).setContentIntent(pending).build())
    }
}
