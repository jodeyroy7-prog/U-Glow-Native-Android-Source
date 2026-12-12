package com.uglow.app
import android.app.*
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.view.Gravity
import android.view.WindowManager
import android.widget.TextView
class CapsuleOverlayService:Service(){
 private var wm:WindowManager?=null;private var view:TextView?=null;private val channel="uglow_active"
 override fun onCreate(){super.onCreate();if(Build.VERSION.SDK_INT>=26){getSystemService(NotificationManager::class.java).createNotificationChannel(NotificationChannel(channel,"U-Glow overlay",NotificationManager.IMPORTANCE_LOW))}
 val n=if(Build.VERSION.SDK_INT>=26)Notification.Builder(this,channel).setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle("U-Glow is active").setContentText("Floating capsule is running").setOngoing(true).build() else @Suppress("DEPRECATION") Notification.Builder(this).setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle("U-Glow is active").build()
 if(Build.VERSION.SDK_INT>=29)startForeground(41,n,android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE) else startForeground(41,n)
 show()
 }
 private fun show(){wm=getSystemService(WINDOW_SERVICE) as WindowManager;val v=TextView(this).apply{text="  ◉  U-Glow  ";textSize=12f;setTextColor(Color.WHITE);setBackgroundColor(Color.BLACK);setPadding(22,13,22,13);elevation=12f}
 val type=if(Build.VERSION.SDK_INT>=26)WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY else @Suppress("DEPRECATION") WindowManager.LayoutParams.TYPE_PHONE
 val p=WindowManager.LayoutParams(WindowManager.LayoutParams.WRAP_CONTENT,WindowManager.LayoutParams.WRAP_CONTENT,type,WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,PixelFormat.TRANSLUCENT).apply{gravity=Gravity.TOP or Gravity.CENTER_HORIZONTAL;y=12}
 try{wm?.addView(v,p);view=v}catch(_:Exception){stopSelf()}
 }
 override fun onDestroy(){try{view?.let{wm?.removeView(it)}}catch(_:Exception){};view=null;super.onDestroy()}
 override fun onBind(intent:Intent?):IBinder?=null
}
