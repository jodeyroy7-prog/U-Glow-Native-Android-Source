package com.uglow.app
import android.animation.ValueAnimator
import android.app.*
import android.content.*
import android.graphics.*
import android.os.BatteryManager
import android.os.Build
import android.os.IBinder
import android.view.*
import android.view.animation.DecelerateInterpolator

class CapsuleOverlayService : Service() {
 private var wm:WindowManager?=null
 private var capsule:InfinityUCapsuleView?=null
 private val channel="uglow_active"
 private val events=object:BroadcastReceiver(){
  override fun onReceive(c:Context?,i:Intent?){when(i?.action){
   ACTION_SHOW->capsule?.showNotification(i.getStringExtra(EXTRA_TITLE).orEmpty(),i.getStringExtra(EXTRA_MESSAGE).orEmpty())
   ACTION_HIDE->capsule?.hideNotification()
  }}
 }
 private val battery=object:BroadcastReceiver(){
  override fun onReceive(c:Context?,i:Intent?){
   val s=i?.getIntExtra(BatteryManager.EXTRA_STATUS,-1)?:-1
   val l=i?.getIntExtra(BatteryManager.EXTRA_LEVEL,-1)?:-1
   val scale=i?.getIntExtra(BatteryManager.EXTRA_SCALE,100)?:100
   capsule?.setCharging(s==2||s==5,if(l>=0&&scale>0)l*100/scale else -1)
  }
 }
 override fun onCreate(){
  super.onCreate()
  if(Build.VERSION.SDK_INT>=26)getSystemService(NotificationManager::class.java).createNotificationChannel(NotificationChannel(channel,"U-Glow overlay",NotificationManager.IMPORTANCE_LOW))
  val n=if(Build.VERSION.SDK_INT>=26)Notification.Builder(this,channel).setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle("U-Glow is active").setContentText("Infinity-U capsule").setOngoing(true).build() else @Suppress("DEPRECATION") Notification.Builder(this).setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle("U-Glow is active").setOngoing(true).build()
  if(Build.VERSION.SDK_INT>=29)startForeground(41,n,android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE) else startForeground(41,n)
  val f=IntentFilter().apply{addAction(ACTION_SHOW);addAction(ACTION_HIDE)}
  if(Build.VERSION.SDK_INT>=33)registerReceiver(events,f,Context.RECEIVER_NOT_EXPORTED) else @Suppress("DEPRECATION") registerReceiver(events,f)
  @Suppress("DEPRECATION") registerReceiver(battery,IntentFilter(Intent.ACTION_BATTERY_CHANGED))
  wm=getSystemService(WINDOW_SERVICE) as WindowManager
  val v=InfinityUCapsuleView(this)
  val type=if(Build.VERSION.SDK_INT>=26)WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY else @Suppress("DEPRECATION") WindowManager.LayoutParams.TYPE_PHONE
  val p=WindowManager.LayoutParams(WindowManager.LayoutParams.MATCH_PARENT,dp(112),type,WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,PixelFormat.TRANSLUCENT).apply{gravity=Gravity.TOP or Gravity.CENTER_HORIZONTAL;y=0}
  try{wm?.addView(v,p);capsule=v}catch(_:Exception){stopSelf()}
 }
 private fun dp(v:Int)=(v*resources.displayMetrics.density).toInt()
 override fun onDestroy(){try{unregisterReceiver(events)}catch(_:Exception){};try{unregisterReceiver(battery)}catch(_:Exception){};capsule?.stop();try{capsule?.let{wm?.removeView(it)}}catch(_:Exception){};capsule=null;super.onDestroy()}
 override fun onBind(i:Intent?):IBinder?=null
 companion object{const val ACTION_SHOW="com.uglow.app.CAPSULE_SHOW";const val ACTION_HIDE="com.uglow.app.CAPSULE_HIDE";const val EXTRA_TITLE="capsule_title";const val EXTRA_MESSAGE="capsule_message"}
}
private class InfinityUCapsuleView(c:Context):View(c){
 private val d=resources.displayMetrics.density
 private val fill=Paint(3).apply{color=Color.BLACK}
 private val ink=Paint(3).apply{color=Color.WHITE;typeface=Typeface.create("sans-serif-medium",0)}
 private var expansion=0f
 private var charging=false
 private var percent=-1
 private var title=""
 private var message=""
 private var animator:ValueAnimator?=null
 private val active get()=title.isNotBlank()||charging
 fun showNotification(t:String,m:String){title=t;message=m;animateTo(if(active)1f else 0f)}
 fun hideNotification(){title="";message="";animateTo(if(charging)1f else 0f)}
 fun setCharging(on:Boolean,p:Int){charging=on;percent=p;animateTo(if(active)1f else 0f)}
 private fun animateTo(target:Float){animator?.cancel();animator=ValueAnimator.ofFloat(expansion,target).apply{duration=if(target>expansion)360 else 280;interpolator=DecelerateInterpolator();addUpdateListener{expansion=it.animatedValue as Float;invalidate()};start()}}
 fun stop(){animator?.cancel()}
 override fun onDraw(c:Canvas){
  super.onDraw(c)
  val center=width/2f
  val small=100f*d
  val large=(width-28f*d).coerceAtMost(340f*d)
  val w=small+(large-small)*expansion
  val h=(29f+34f*expansion)*d
  val left=center-w/2f
  c.drawRoundRect(RectF(left,0f,left+w,h),h/2,h/2,fill)
  // At rest this is only a plain black capsule: absolutely no text, logo, outline, or glow.
  if(expansion<0.96f)return
  val heading=if(title.isNotBlank())title else "Charging"
  val sub=if(title.isNotBlank())message else if(percent>=0)"$percent%" else ""
  ink.textSize=13f*d
  c.drawText(trim(heading,ink,w-36*d),left+18*d,27*d,ink)
  if(sub.isNotBlank()){ink.alpha=210;ink.textSize=10.5f*d;c.drawText(trim(sub,ink,w-36*d),left+18*d,44*d,ink);ink.alpha=255}
 }
 private fun trim(s:String,p:Paint,max:Float):String{if(p.measureText(s)<=max)return s;var t=s;while(t.isNotEmpty()&&p.measureText("$t…")>max)t=t.dropLast(1);return "$t…"}
}