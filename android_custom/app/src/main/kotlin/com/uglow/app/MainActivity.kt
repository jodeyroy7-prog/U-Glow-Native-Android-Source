package com.uglow.app
import android.content.Intent
import android.content.ComponentName
import android.app.NotificationManager
import android.os.PowerManager
import android.net.Uri
import android.os.BatteryManager
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
class MainActivity:FlutterActivity(){
 override fun configureFlutterEngine(engine:FlutterEngine){super.configureFlutterEngine(engine)
 MethodChannel(engine.dartExecutor.binaryMessenger,"com.uglow.app/system").setMethodCallHandler{call,result->
 when(call.method){
 "permissionStatus"->{
 val nm=getSystemService(NOTIFICATION_SERVICE) as NotificationManager
 val enabled=Settings.Secure.getString(contentResolver,"enabled_notification_listeners") ?: ""
 val listener=ComponentName(this,UGlowNotificationListener::class.java).flattenToString()
 val pm=getSystemService(POWER_SERVICE) as PowerManager
 result.success(mapOf("overlay" to Settings.canDrawOverlays(this),"notifications" to nm.areNotificationsEnabled(),"notificationAccess" to enabled.split(":").any{it.equals(listener,true)},"batteryExempt" to pm.isIgnoringBatteryOptimizations(packageName)))
}
"batteryInfo"->{val i=registerReceiver(null,IntentFilterCompat.battery());val level=i?.getIntExtra(BatteryManager.EXTRA_LEVEL,-1)?:-1;val scale=i?.getIntExtra(BatteryManager.EXTRA_SCALE,100)?:100;val status=i?.getIntExtra(BatteryManager.EXTRA_STATUS,-1)?:-1;result.success(mapOf("level" to if(level>=0&&scale>0)level*100/scale else -1,"charging" to(status==2||status==5)))}
 "startOverlay"->{if(!Settings.canDrawOverlays(this))result.error("NO_OVERLAY_PERMISSION","Allow Display over other apps first.",null) else {val s=Intent(this,CapsuleOverlayService::class.java);if(Build.VERSION.SDK_INT>=26)startForegroundService(s) else startService(s);result.success(true)}}
 "stopOverlay"->{stopService(Intent(this,CapsuleOverlayService::class.java));result.success(true)}
 "openOverlaySettings"->{startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,Uri.parse("package:$packageName")));result.success(true)}
 "openNotificationSettings"->{startActivity(Intent("android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS"));result.success(true)}
 "requestNotificationPermission"->{if(Build.VERSION.SDK_INT>=33){requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS),77);result.success(true)}else{startActivity(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE,packageName));result.success(true)}}
 "openAppSettings"->{startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,Uri.parse("package:$packageName")));result.success(true)}
 "openBatterySettings"->{startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS));result.success(true)}
 else->result.notImplemented()
 }
 }}
}
object IntentFilterCompat { fun battery()=android.content.IntentFilter(Intent.ACTION_BATTERY_CHANGED) }
