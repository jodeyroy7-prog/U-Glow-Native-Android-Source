package com.uglow.app
import android.app.Notification
import android.content.Intent
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

class UGlowNotificationListener:NotificationListenerService(){
 private val active=LinkedHashMap<String,Pair<String,String>>()
 override fun onNotificationPosted(sbn:StatusBarNotification){
  val e=sbn.notification.extras
  val title=e.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty()
  val message=(e.getCharSequence(Notification.EXTRA_BIG_TEXT)?:e.getCharSequence(Notification.EXTRA_TEXT))?.toString().orEmpty()
  if(title.isBlank()&&message.isBlank())return
  active[sbn.key]=title to message
  publish()
 }
 override fun onNotificationRemoved(sbn:StatusBarNotification){active.remove(sbn.key);publish()}
 private fun publish(){
  val top=active.values.lastOrNull()
  val i=Intent(if(top==null)CapsuleOverlayService.ACTION_HIDE else CapsuleOverlayService.ACTION_SHOW).setPackage(packageName)
  if(top!=null){i.putExtra(CapsuleOverlayService.EXTRA_TITLE,top.first);i.putExtra(CapsuleOverlayService.EXTRA_MESSAGE,top.second)}
  sendBroadcast(i)
 }
}