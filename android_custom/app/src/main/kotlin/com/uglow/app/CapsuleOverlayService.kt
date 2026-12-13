package com.uglow.app

import android.app.*
import android.content.*
import android.graphics.*
import android.os.Build
import android.os.IBinder
import android.view.*
import android.view.animation.LinearInterpolator
import android.animation.ValueAnimator

class CapsuleOverlayService:Service(){
 private var wm:WindowManager?=null
 private var capsule:InfinityUCapsuleView?=null
 private val channel="uglow_active"
 override fun onCreate(){
  super.onCreate()
  if(Build.VERSION.SDK_INT>=26)getSystemService(NotificationManager::class.java).createNotificationChannel(NotificationChannel(channel,"U-Glow overlay",NotificationManager.IMPORTANCE_LOW))
  val n=if(Build.VERSION.SDK_INT>=26)Notification.Builder(this,channel).setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle("U-Glow is active").setContentText("Your Infinity-U capsule is running").setOngoing(true).build() else @Suppress("DEPRECATION") Notification.Builder(this).setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle("U-Glow is active").build()
  if(Build.VERSION.SDK_INT>=29)startForeground(41,n,android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE) else startForeground(41,n)
  show()
 }
 private fun show(){
  wm=getSystemService(WINDOW_SERVICE) as WindowManager
  val v=InfinityUCapsuleView(this)
  val type=if(Build.VERSION.SDK_INT>=26)WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY else @Suppress("DEPRECATION") WindowManager.LayoutParams.TYPE_PHONE
  val p=WindowManager.LayoutParams(WindowManager.LayoutParams.MATCH_PARENT,dp(76),type,WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,PixelFormat.TRANSLUCENT).apply{gravity=Gravity.TOP or Gravity.CENTER_HORIZONTAL;y=dp(1)}
  try{wm?.addView(v,p);capsule=v}catch(_:Exception){stopSelf()}
 }
 private fun dp(v:Int)=(v*resources.displayMetrics.density).toInt()
 override fun onDestroy(){capsule?.stop();try{capsule?.let{wm?.removeView(it)}}catch(_:Exception){};capsule=null;super.onDestroy()}
 override fun onBind(intent:Intent?):IBinder?=null
}

private class InfinityUCapsuleView(context:Context):View(context){
 private var phase=.25f
 private val paint=Paint(Paint.ANTI_ALIAS_FLAG)
 private val animator=ValueAnimator.ofFloat(.25f,1f).apply{duration=1900;repeatCount=ValueAnimator.INFINITE;repeatMode=ValueAnimator.REVERSE;interpolator=LinearInterpolator();addUpdateListener{phase=it.animatedValue as Float;invalidate()};start()}
 private val batteryReceiver=object:BroadcastReceiver(){override fun onReceive(c:Context?,i:Intent?){invalidate()}}
 init{setLayerType(View.LAYER_TYPE_HARDWARE,null);context.registerReceiver(batteryReceiver,IntentFilter(Intent.ACTION_BATTERY_CHANGED))}
 fun stop(){animator.cancel();try{context.unregisterReceiver(batteryReceiver)}catch(_:Exception){}}
 override fun onDraw(canvas:Canvas){
  super.onDraw(canvas)
  val d=resources.displayMetrics.density;val w=width.toFloat();val pillW=214*d;val pillH=52*d;val left=(w-pillW)/2;val top=3*d
  val rect=RectF(left,top,left+pillW,top+pillH)
  paint.style=Paint.Style.FILL;paint.color=Color.rgb(5,9,18);canvas.drawRoundRect(rect,pillH/2,pillH/2,paint)
  paint.style=Paint.Style.STROKE;paint.strokeWidth=1.3f*d;paint.color=Color.argb((110+phase*90).toInt(),91,225,221);canvas.drawRoundRect(rect,pillH/2,pillH/2,paint)
  val cx=w/2;val cy=top+pillH/2
  val u=Path().apply{moveTo(cx-8*d,cy-11*d);lineTo(cx-8*d,cy+1*d);quadTo(cx-8*d,cy+12*d,cx,cy+12*d);quadTo(cx+8*d,cy+12*d,cx+8*d,cy+1*d);lineTo(cx+8*d,cy-11*d)}
  paint.style=Paint.Style.STROKE;paint.strokeCap=Paint.Cap.ROUND;paint.strokeJoin=Paint.Join.ROUND;paint.strokeWidth=5*d;paint.color=Color.argb((35+phase*45).toInt(),91,225,221);canvas.drawPath(u,paint)
  paint.strokeWidth=2*d;paint.color=Color.rgb(99,232,222);canvas.drawPath(u,paint)
  paint.style=Paint.Style.FILL;paint.color=Color.rgb(1,4,9);canvas.drawCircle(cx,cy-9*d,2.7f*d,paint)
  paint.textSize=9*d;paint.typeface=Typeface.create("sans-serif",Typeface.BOLD);paint.color=Color.WHITE;paint.textAlign=Paint.Align.LEFT;canvas.drawText("U-GLOW",left+16*d,cy+3*d,paint)
  val intent=getContext().registerReceiver(null,IntentFilter(Intent.ACTION_BATTERY_CHANGED));val status=intent?.getIntExtra("status",-1)?:-1;val level=intent?.getIntExtra("level",-1)?:-1;val charging=status==2||status==5
  paint.textSize=8*d;paint.typeface=Typeface.create("sans-serif-medium",Typeface.NORMAL);paint.color=Color.rgb(150,170,190);paint.textAlign=Paint.Align.RIGHT
  canvas.drawText(if(charging)"CHARGING  "+(if(level>=0)"$level%" else "") else "INFINITY-U",rect.right-15*d,cy+3*d,paint)
 }
}
