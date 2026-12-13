import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main()=>runApp(const MaterialApp(debugShowCheckedModeBanner:false,home:UGlowSplash()));

class UGlowSplash extends StatefulWidget {
 const UGlowSplash({super.key});
 @override State<UGlowSplash> createState()=>_UGlowSplashState();
}
class _UGlowSplashState extends State<UGlowSplash> {
 static const messages=['Waking up the glow…','Preparing your capsule…','Tuning the Galaxy effects…','Almost ready…'];
 int index=0;
 @override void initState(){super.initState();Future.delayed(const Duration(milliseconds:850),(){if(!mounted)return;Navigator.of(context).pushReplacement(MaterialPageRoute(builder:(_)=>const UGlowApp()));});}
 @override void dispose(){super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,body:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Container(width:104,height:104,decoration:BoxDecoration(borderRadius:BorderRadius.circular(32),gradient:const LinearGradient(colors:[violet,aqua]),boxShadow:[BoxShadow(color:violet.withValues(alpha:.35),blurRadius:34)]),child:const Icon(Icons.brightness_7_rounded,color:bg,size:58)),const SizedBox(height:25),const Text('U-GLOW',style:TextStyle(fontSize:25,fontWeight:FontWeight.w900,letterSpacing:4)),const SizedBox(height:8),const Text('Make your Galaxy yours',style:TextStyle(color:Colors.white54,fontSize:12)),const SizedBox(height:36),const SizedBox(width:28,height:28,child:CircularProgressIndicator(strokeWidth:2.5,color:aqua)),const SizedBox(height:16),AnimatedSwitcher(duration:const Duration(milliseconds:220),child:Text(messages[index],key:ValueKey(index),style:const TextStyle(color:Colors.white60,fontSize:12)))])));
}
const bg=Color(0xFF090D18), panel=Color(0xFF171F31), violet=Color(0xFF9B8CFF), aqua=Color(0xFF6DE7E0);
class UGlowApp extends StatefulWidget { const UGlowApp({super.key}); @override State<UGlowApp> createState()=>_UGlowAppState(); }
class _UGlowAppState extends State<UGlowApp> with WidgetsBindingObserver, SingleTickerProviderStateMixin{
 static const api=MethodChannel('com.uglow.app/system');
 int tab=0, battery=-1; bool charging=false, overlay=false, motion=true, saver=true;
 Map<String,bool> permissionFlags={};
 double width=190, top=12; Color accent=violet; String themeName='U-Glow Original', animationPreset='Soft glow', effectStyle='Galaxy S5 Era';
 bool aodEnabled=false, chargingEffectsEnabled=true; bool showChargingDemo=true;
 bool get oneUI=>themeName=='One UI inspired'; Color get pageBg=>oneUI?const Color(0xFF101827):bg; Color get cardBg=>oneUI?const Color(0xFF1D2A3D):panel; Color get activeAccent=>oneUI?const Color(0xFF82AFFF):accent; double get cardRadius=>oneUI?28:20; Color get cardBorder=>oneUI?const Color(0xFF2B3A50):Colors.white10; Color get navSurface=>oneUI?const Color(0xFF151F30):const Color(0xFF0D1321);
 Timer? timer; late final AnimationController glowController;
 void syncMotion(){if(motion&&!saver){if(!glowController.isAnimating)glowController.repeat(reverse:true);}else{glowController.stop();glowController.value=.35;}}
 @override void initState(){super.initState();glowController=AnimationController(vsync:this,duration:const Duration(milliseconds:1500));syncMotion();WidgetsBinding.instance.addObserver(this);WidgetsBinding.instance.addPostFrameCallback((_){if(!mounted)return;readBattery();refreshPermissions();timer=Timer.periodic(const Duration(seconds:45),(_)=>readBattery());});}
 @override void dispose(){WidgetsBinding.instance.removeObserver(this);timer?.cancel();glowController.dispose();super.dispose();}
 @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.resumed)refreshPermissions();}
 Future<void> readBattery() async {try{final m=await api.invokeMapMethod<String,dynamic>('batteryInfo');if(!mounted||m==null)return;setState(() { battery=(m['level'] as num?)?.toInt()??-1; charging=m['charging']==true; });}catch(_){}}
 Future<void> refreshPermissions() async {try{final m=await api.invokeMapMethod<String,dynamic>('permissionStatus');if(!mounted||m==null)return;setState(()=>permissionFlags=m.map((k,v)=>MapEntry(k,v==true)));}catch(_){}}
 Future<bool> action(String name) async {try{await api.invokeMethod(name);await Future.delayed(const Duration(milliseconds:250));await refreshPermissions();return true;}catch(_){await refreshPermissions();return false;}}
 @override Widget build(BuildContext context)=>MaterialApp(debugShowCheckedModeBanner:false,theme:ThemeData.dark().copyWith(scaffoldBackgroundColor:pageBg,colorScheme:ColorScheme.fromSeed(seedColor:activeAccent,brightness:Brightness.dark),useMaterial3:true,textTheme:ThemeData.dark().textTheme.apply(bodyColor:oneUI?const Color(0xFFF3F6FC):Colors.white,displayColor:oneUI?const Color(0xFFF3F6FC):Colors.white).copyWith(titleLarge:TextStyle(fontSize:oneUI?25:23,fontWeight:FontWeight.w800,letterSpacing:oneUI?-.6:0),titleMedium:TextStyle(fontSize:oneUI?16:14,fontWeight:FontWeight.w700)),cardTheme:CardThemeData(color:cardBg,elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(cardRadius))),switchTheme:SwitchThemeData(thumbColor:WidgetStateProperty.resolveWith((s)=>s.contains(WidgetState.selected)?activeAccent:null),trackColor:WidgetStateProperty.resolveWith((s)=>s.contains(WidgetState.selected)?activeAccent.withValues(alpha:.28):Colors.white12)),filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(oneUI?18:12)),padding:EdgeInsets.symmetric(horizontal:oneUI?20:14,vertical:oneUI?14:10)))),home:Scaffold(body:SafeArea(child:Column(children:[header(),Expanded(child:body()),nav()]))));
 Widget header()=>Padding(padding:EdgeInsets.fromLTRB(oneUI?24:20,oneUI?22:14,20,oneUI?18:12),child:Row(crossAxisAlignment:CrossAxisAlignment.center,children:[if(!oneUI)Container(width:38,height:38,decoration:BoxDecoration(gradient:const LinearGradient(colors:[violet,aqua]),borderRadius:BorderRadius.circular(13)),child:const Icon(Icons.blur_on,color:bg)),if(!oneUI)const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(oneUI?['Home','Appearance','Permissions','Effects','Advanced'][tab]:'U-GLOW',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:oneUI?-.5:2,fontSize:oneUI?30:16)),Text(oneUI?'Galaxy experience':'Make your Galaxy yours',style:TextStyle(color:Colors.white54,fontSize:oneUI?12:10))])),IconButton(onPressed:readBattery,icon:const Icon(Icons.refresh))]));
 Widget body()=>switch(tab){0=>home(),1=>appearance(),2=>permissions(),3=>effects(),_=>advanced()};
 Widget home()=>ListView(padding:const EdgeInsets.all(18),children:[eyebrow('YOUR LIVE SETUP'),const SizedBox(height:12),capsule(),const SizedBox(height:14),Row(children:[Expanded(child:stat(Icons.battery_5_bar,'BATTERY',battery<0?'--':battery.toString()+'%',charging?'Charging':'On battery')),const SizedBox(width:10),Expanded(child:stat(Icons.blur_on,'CAPSULE',overlay?'Active':'Paused','Floating display'))]),const SizedBox(height:18),heading('Quick controls'),toggle('Floating capsule','Show over other apps',overlay,(v)async{final ok=await action(v?'startOverlay':'stopOverlay');if(!mounted)return;setState(()=>overlay=v&&ok);}),toggle('Smooth animations','Use motion effects',motion,(v){setState(()=>motion=v);syncMotion();}),toggle('Battery-friendly mode','Reduce background work',saver,(v){setState(()=>saver=v);syncMotion();}),note('The preview works here. The floating capsule requires Android’s Display over other apps permission.')]);
 Widget capsule()=>AnimatedBuilder(animation:glowController,builder:(context,child){
  final raw=glowController.value;
  final double pulse;
  if(!motion||saver||animationPreset=='Minimal'){pulse=.18;}
  else if(animationPreset=='Elastic'){pulse=Curves.easeOutBack.transform(raw).clamp(0.0,1.0).toDouble();}
  else if(animationPreset=='Pulse'){pulse=raw;}
  else{pulse=.35+raw*.4;}
  final glow=charging?aqua:activeAccent;
  return AnimatedContainer(duration:const Duration(milliseconds:260),width:width.clamp(150,260),height:62,padding:const EdgeInsets.symmetric(horizontal:15,vertical:8),
   decoration:BoxDecoration(gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF111B2C),Color(0xFF03060D)]),borderRadius:BorderRadius.circular(34),border:Border.all(color:glow.withValues(alpha:.5+pulse*.35),width:1.2),boxShadow:[BoxShadow(color:glow.withValues(alpha:.08+pulse*.18),blurRadius:12+pulse*16,spreadRadius:pulse*.7)]),
   child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
    Row(mainAxisSize:MainAxisSize.min,children:[Icon(charging?Icons.bolt_rounded:Icons.battery_5_bar_rounded,color:glow,size:18),const SizedBox(width:5),Text(charging?(battery<0?'POWER':'$battery%'):'U-GLOW',style:TextStyle(color:glow,fontSize:9,fontWeight:FontWeight.w800,letterSpacing:1))]),
    CustomPaint(size:const Size(31,34),painter:InfinityUGlyphPainter(color:glow,glow:pulse)),
    Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.end,children:[Text(charging?'CHARGING':'INFINITY-U',style:const TextStyle(color:Colors.white,fontSize:9,fontWeight:FontWeight.w800,letterSpacing:1)),Text(charging?'POWER CONNECTED':'LIVE CAPSULE',style:TextStyle(color:Colors.white.withValues(alpha:.48),fontSize:7,letterSpacing:.7))])
   ]));
 });
 Widget appearance()=>ListView(padding:const EdgeInsets.all(18),children:[
  eyebrow('MAKE IT YOURS'),
  heading('Appearance studio'),
  card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[const Expanded(child:Text('LIVE CAPSULE PREVIEW',style:TextStyle(fontWeight:FontWeight.bold,fontSize:12))),pill('LIVE',aqua)]),
    const SizedBox(height:12),
    capsule(),
    const SizedBox(height:8),
    const Text('Changes below update this preview immediately.',style:TextStyle(color:Colors.white54,fontSize:10))
  ])),
  const SizedBox(height:12),
  card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('App interface',style:TextStyle(fontWeight:FontWeight.bold)),
    choice('U-Glow Original','Frosted panels and soft glow'),
    choice('One UI inspired','Samsung-style surfaces, rounded cards and clean spacing'),
    const SizedBox(height:8),
    Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:oneUI?const Color(0xFF24354D):const Color(0xFF24243B),borderRadius:BorderRadius.circular(oneUI?22:16),border:Border.all(color:activeAccent.withValues(alpha:.35))),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(oneUI?'ONE UI COMPONENT PREVIEW':'U-GLOW COMPONENT PREVIEW',style:TextStyle(color:activeAccent,fontSize:9,fontWeight:FontWeight.w800,letterSpacing:1)),
        const SizedBox(height:10),
        Row(children:[Expanded(child:Text(oneUI?'Device care':'Glow controls',style:const TextStyle(fontWeight:FontWeight.bold))),Switch(value:true,onChanged:(_){},activeColor:activeAccent)]),
        Row(children:[Expanded(child:Text(oneUI?'Rounded system-style button':'Frosted action button',style:const TextStyle(fontSize:11,color:Colors.white70))),FilledButton(onPressed:(){},style:FilledButton.styleFrom(backgroundColor:activeAccent,foregroundColor:bg),child:const Text('Preview'))])
      ])
    )
  ])),
  const SizedBox(height:12),
  card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('Accent color',style:TextStyle(fontWeight:FontWeight.bold)),
    const SizedBox(height:14),
    Wrap(spacing:14,children:[violet,aqua,const Color(0xFFFF9BCB),const Color(0xFFFFC56F),const Color(0xFF9EE58F),const Color(0xFF78A9FF)].map((c)=>GestureDetector(onTap:()=>setState(()=>accent=c),child:Container(width:30,height:30,decoration:BoxDecoration(color:c,shape:BoxShape.circle,border:Border.all(color:accent==c?Colors.white:Colors.transparent,width:3))))).toList()),
    const SizedBox(height:12),
    slider('Capsule width',width,150,260,(v)=>setState(()=>width=v)),
    const Text('Floating position controls will be connected to the Android overlay separately.',style:TextStyle(color:Colors.white38,fontSize:10))
  ])),
  const SizedBox(height:12),
  card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('Animation preset',style:TextStyle(fontWeight:FontWeight.bold)),
    const SizedBox(height:8),
    Wrap(spacing:8,children:['Soft glow','Elastic','Minimal','Pulse'].map((s)=>ChoiceChip(label:Text(s),selected:animationPreset==s,onSelected:(_)=>setState(()=>animationPreset=s))).toList())
  ]))
 ]);

 Widget permissions()=>ListView(padding:const EdgeInsets.all(18),children:[eyebrow('ANDROID INTEGRATION'),heading('Permissions'),note('These indicators show the permission state reported by Android. Return to U-Glow after changing a setting to refresh it.'),const SizedBox(height:12),permission(Icons.layers,'Display over other apps','Required for floating capsule','Open settings','openOverlaySettings','overlay'),permission(Icons.notifications_active,'Notification access','Allows supported media and activity integration','Open settings','openNotificationSettings','notificationAccess'),permission(Icons.notifications,'Allow notifications','Allows U-Glow to show its service notice','Allow','requestNotificationPermission','notifications'),permission(Icons.battery_saver,'Ignore battery optimizations','Optional. Android may still manage background activity','Open settings','openBatterySettings','batteryExempt'),const SizedBox(height:8),OutlinedButton.icon(onPressed:refreshPermissions,icon:const Icon(Icons.refresh),label:const Text('Refresh permission status'))]);
 Widget effects()=>ListView(padding:const EdgeInsets.all(18),children:[
  eyebrow('MOTION & PERSONALITY'),heading('Effects studio'),
  card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Row(children:[const Expanded(child:Text('Charging effects',style:TextStyle(fontWeight:FontWeight.bold,fontSize:15))),Switch(value:chargingEffectsEnabled,onChanged:(v)=>setState(()=>chargingEffectsEnabled=v),activeColor:activeAccent)]),
   Text(chargingEffectsEnabled?'Charging visuals are enabled. They appear when U-Glow detects power connected.':'Charging visuals are disabled. Your Infinity-U capsule remains available.',style:const TextStyle(color:Colors.white60,fontSize:11,height:1.45)),
   const SizedBox(height:12),
   Container(width:double.infinity,padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF030710),borderRadius:BorderRadius.circular(20),border:Border.all(color:(chargingEffectsEnabled?activeAccent:Colors.white24).withValues(alpha:.4))),child:Column(children:[
    Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text('CHARGING PREVIEW',style:TextStyle(color:chargingEffectsEnabled?activeAccent:Colors.white38,fontSize:9,fontWeight:FontWeight.w800,letterSpacing:1.3)),Text(effectStyle.toUpperCase(),style:const TextStyle(color:Colors.white38,fontSize:8,letterSpacing:.8))]),
    const SizedBox(height:15),
    _chargingPreview(),
    const SizedBox(height:12),
    Text(chargingEffectsEnabled?'Preview is active. Connect your charger to see the live battery state.':'Preview paused because charging effects are off.',style:const TextStyle(color:Colors.white54,fontSize:10))
   ]))
  ])),
  const SizedBox(height:12),
  effect(Icons.water_drop,'Galaxy S5 Era','Animated green liquid battery with rising bubbles'),
  effect(Icons.circle_outlined,'Galaxy S6 Era','Circular charging animation'),
  effect(Icons.waves,'Galaxy S8 Era','Refined edge-to-edge glow'),
  effect(Icons.auto_awesome,'Modern One UI','Minimal charging indicator'),
  const SizedBox(height:8),
  card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Row(children:[const Expanded(child:Text('U-Glow AOD',style:TextStyle(fontWeight:FontWeight.bold,fontSize:15))),Switch(value:aodEnabled,onChanged:(v)=>setState(()=>aodEnabled=v),activeColor:activeAccent)]),
   Text(aodEnabled?'AOD-style screen enabled for the in-app preview.':'Turn on to customize and preview your dim always-on-style screen.',style:const TextStyle(color:Colors.white60,fontSize:11,height:1.45)),
   const SizedBox(height:12),
   AnimatedSwitcher(duration:const Duration(milliseconds:300),child:aodEnabled?
    Container(key:const ValueKey('aod-on'),width:double.infinity,padding:const EdgeInsets.symmetric(vertical:25,horizontal:16),decoration:BoxDecoration(color:const Color(0xFF02050B),borderRadius:BorderRadius.circular(22),border:Border.all(color:activeAccent.withValues(alpha:.35))),child:Column(children:[
     CustomPaint(size:const Size(38,40),painter:InfinityUGlyphPainter(color:activeAccent,glow:.45)),const SizedBox(height:13),
     Text(TimeOfDay.now().format(context),style:const TextStyle(fontSize:42,fontWeight:FontWeight.w300,letterSpacing:2,color:Colors.white)),const SizedBox(height:3),
     Text(DateTime.now().toLocal().toString().split(' ').first,style:const TextStyle(fontSize:9,letterSpacing:1.5,color:Colors.white54)),const SizedBox(height:17),
     Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(charging?Icons.bolt_rounded:Icons.battery_5_bar_rounded,color:charging?aqua:activeAccent,size:16),const SizedBox(width:7),Text(charging?'CHARGING  ${battery<0?'--':battery}%':'BATTERY  ${battery<0?'--':battery}%',style:TextStyle(color:charging?aqua:activeAccent,fontSize:10,fontWeight:FontWeight.w700,letterSpacing:1))])
    ])):
    Container(key:const ValueKey('aod-off'),width:double.infinity,padding:const EdgeInsets.all(22),decoration:BoxDecoration(color:Colors.black26,borderRadius:BorderRadius.circular(20)),child:const Column(children:[Icon(Icons.visibility_off_outlined,color:Colors.white38,size:28),SizedBox(height:8),Text('AOD preview is off',style:TextStyle(color:Colors.white54,fontSize:12))]))
   ),
   const SizedBox(height:10),
   SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:aodEnabled?()=>showAodDemo():null,icon:const Icon(Icons.fullscreen),label:const Text('Open full-screen AOD preview'))),
   const Text('This creates a dim full-screen experience while the display is on. Android does not expose the A15’s display hardware AOD mode to ordinary apps.',style:TextStyle(color:Colors.white54,fontSize:10,height:1.4))
  ])),
  const SizedBox(height:12),
  card(const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Screen-wake accent',style:TextStyle(fontWeight:FontWeight.bold)),SizedBox(height:7),Text('Decorative effects can respond to supported screen events. Android does not let ordinary apps detect fingerprint success itself.',style:TextStyle(color:Colors.white60,fontSize:12,height:1.5))]))
 ]);
 Widget _chargingPreview(){
  final Color c = !chargingEffectsEnabled
      ? Colors.white24
      : effectStyle == 'Galaxy S5 Era'
          ? const Color(0xFF67E58A)
          : effectStyle == 'Galaxy S6 Era'
              ? const Color(0xFF79B9FF)
              : effectStyle == 'Galaxy S8 Era'
                  ? const Color(0xFFB39BFF)
                  : activeAccent;
  final bool s5Liquid = effectStyle == 'Galaxy S5 Era';
  final bool circular = effectStyle == 'Galaxy S6 Era';
  if (s5Liquid) {
    return AnimatedBuilder(
      animation: glowController,
      builder: (context, child) => Opacity(
        opacity: chargingEffectsEnabled ? 1 : .28,
        child: CustomPaint(
          size: const Size(240, 112),
          painter: S5LiquidBatteryPainter(
            progress: (charging && battery >= 0 ? battery : 65) / 100,
            phase: glowController.value,
            color: c,
          ),
        ),
      ),
    );
  }
  final Widget indicator = circular
      ? SizedBox(
          width: 74,
          height: 74,
          child: CircularProgressIndicator(
            value: charging ? ((battery < 0 ? 65 : battery) / 100) : .65,
            strokeWidth: 5,
            color: c,
            backgroundColor: Colors.white10,
          ),
        )
      : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bolt_rounded, color: c, size: 27),
            const SizedBox(width: 9),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  effectStyle == 'Galaxy S5 Era'
                      ? 'POWER ON'
                      : effectStyle == 'Galaxy S8 Era'
                          ? 'EDGE GLOW'
                          : 'CHARGING',
                  style: TextStyle(
                    color: c,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  charging
                      ? 'BATTERY ${battery < 0 ? '--' : '$battery%'}'
                      : 'BATTERY 65%',
                  style: const TextStyle(color: Colors.white70, fontSize: 9),
                ),
              ],
            ),
          ],
        );
  return SizedBox(
    height: 112,
    width: double.infinity,
    child: Center(
      child: AnimatedOpacity(
        opacity: chargingEffectsEnabled ? 1 : .28,
        duration: const Duration(milliseconds: 250),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: circular ? 104 : 230,
          height: circular ? 104 : 72,
          decoration: BoxDecoration(
            color: const Color(0xFF0A1422),
            borderRadius: BorderRadius.circular(circular ? 60 : 25),
            border: Border.all(color: c, width: circular ? 3 : 1.5),
            boxShadow: [
              BoxShadow(
                color: c.withValues(alpha: chargingEffectsEnabled ? .22 : 0),
                blurRadius: 22,
                spreadRadius: 2,
              ),
            ],
          ),
          child: circular
              ? Stack(
                  alignment: Alignment.center,
                  children: [
                    indicator,
                    Icon(Icons.bolt_rounded, color: c, size: 29),
                  ],
                )
              : indicator,
        ),
      ),
    ),
  );
 }
 Future<void> showAodDemo() async {await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>AodDemoScreen(accent:activeAccent,battery:battery,charging:charging)));}
 Widget advanced()=>ListView(padding:const EdgeInsets.all(18),children:[eyebrow('DEVICE CARE'),heading('Advanced'),toggle('Low-power behavior','Pause animations when hidden',saver,(v){setState(()=>saver=v);syncMotion();}),toggle('Reduce motion','Use simpler transitions',!motion,(v){setState(()=>motion=!v);syncMotion();}),card(const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Performance notes',style:TextStyle(fontWeight:FontWeight.bold)),SizedBox(height:8),Text('Designed to avoid constant polling and heavy blur. The overlay still uses memory, battery, and GPU time while visible. On budget hardware, keep effects subtle.',style:TextStyle(color:Colors.white60,fontSize:12,height:1.5)),SizedBox(height:12),Text('Target device: Samsung Galaxy A15 5G. Android permission behavior varies by One UI version.',style:TextStyle(color:Colors.white60,fontSize:12,height:1.5))]))]);
 Widget nav(){
  const labels=['Home','Appearance','Permissions','Effects','Advanced'];
  const icons=[Icons.home,Icons.palette,Icons.tune,Icons.auto_awesome,Icons.settings];
  return Container(
    padding:const EdgeInsets.symmetric(vertical:8),
    decoration:BoxDecoration(color:navSurface,border:const Border(top:BorderSide(color:Colors.white10))),
    child:Row(children:List.generate(5,(i){
      return Expanded(child:InkWell(
        onTap:()=>setState(()=>tab=i),
        child:AnimatedContainer(
          duration:const Duration(milliseconds:220),
          margin:const EdgeInsets.symmetric(horizontal:3),
          padding:const EdgeInsets.symmetric(vertical:6),
          decoration:BoxDecoration(color:tab==i?activeAccent.withValues(alpha:.13):Colors.transparent,borderRadius:BorderRadius.circular(18)),
          child:Column(mainAxisSize:MainAxisSize.min,children:[
            AnimatedScale(scale:tab==i?1.12:1,duration:const Duration(milliseconds:180),child:Icon(icons[i],size:19,color:tab==i?activeAccent:Colors.white38)),
            const SizedBox(height:4),
            Text(labels[i],style:TextStyle(fontSize:9,fontWeight:tab==i?FontWeight.bold:FontWeight.normal,color:tab==i?Colors.white:Colors.white38))
          ])
        )
      ));
    }))
  );
 }

 Widget eyebrow(String s)=>Text(s,style:TextStyle(color:activeAccent,fontSize:9,fontWeight:FontWeight.w800,letterSpacing:1.7));
 Widget heading(String s)=>Padding(padding:const EdgeInsets.only(top:8,bottom:13),child:Text(s,style:const TextStyle(fontSize:23,fontWeight:FontWeight.w800)));
 Widget card(Widget w)=>AnimatedContainer(duration:const Duration(milliseconds:240),padding:EdgeInsets.all(oneUI?19:15),decoration:BoxDecoration(gradient:oneUI?const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF24344B),Color(0xFF192638)]):null,color:oneUI?null:cardBg,borderRadius:BorderRadius.circular(cardRadius),border:Border.all(color:cardBorder)),child:w);
 Widget note(String s)=>Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:accent.withValues(alpha:.09),borderRadius:BorderRadius.circular(15),border:Border.all(color:accent.withValues(alpha:.2))),child:Text(s,style:const TextStyle(color:Colors.white70,fontSize:12,height:1.45)));
 Widget pill(String s,Color c)=>Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:c.withValues(alpha:.13),borderRadius:BorderRadius.circular(20)),child:Text(s,style:TextStyle(color:c,fontSize:8,fontWeight:FontWeight.bold,letterSpacing:.8)));
 Widget stat(IconData i,String t,String v,String sub)=>card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(i,color:activeAccent),const SizedBox(height:8),Text(t,style:const TextStyle(color:Colors.white38,fontSize:9)),Text(v,style:const TextStyle(fontSize:21,fontWeight:FontWeight.w800)),Text(sub,style:const TextStyle(color:Colors.white38,fontSize:10))]));
 Widget toggle(String t,String s,bool v,ValueChanged<bool> cb)=>Padding(padding:const EdgeInsets.only(bottom:9),child:card(Row(children:[Container(width:38,height:38,decoration:BoxDecoration(color:activeAccent.withValues(alpha:.12),borderRadius:BorderRadius.circular(oneUI?14:12)),child:Icon(Icons.tune,color:activeAccent)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t,style:TextStyle(fontWeight:FontWeight.bold,fontSize:oneUI?14:13)),Text(s,style:const TextStyle(color:Colors.white54,fontSize:10))])),Switch(value:v,onChanged:cb,activeColor:activeAccent)])));
 Widget permission(IconData i,String t,String s,String b,String method,String key)=>Padding(padding:const EdgeInsets.only(bottom:9),child:card(Row(children:[Icon(i,color:accent),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:12)),Text(s,style:const TextStyle(color:Colors.white38,fontSize:10)),const SizedBox(height:5),Row(children:[Icon(permissionFlags[key]==true?Icons.check_circle:Icons.cancel,color:permissionFlags[key]==true?aqua:Colors.orangeAccent,size:14),const SizedBox(width:5),Text(permissionFlags[key]==true?'Allowed':'Not allowed',style:TextStyle(color:permissionFlags[key]==true?aqua:Colors.orangeAccent,fontSize:10,fontWeight:FontWeight.w700))])])),TextButton(onPressed:()=>action(method),child:Text(b,style:TextStyle(color:activeAccent,fontSize:10)))])));
 Widget effect(IconData i,String t,String s){
  final selected=effectStyle==t;
  return Padding(
    padding:const EdgeInsets.only(bottom:9),
    child:InkWell(
      borderRadius:BorderRadius.circular(cardRadius),
      onTap:(){
        setState((){
          effectStyle=t;
          animationPreset=t=='Galaxy S5 Era'?'Pulse':t=='Galaxy S6 Era'?'Elastic':t=='Galaxy S8 Era'?'Soft glow':'Minimal';
          if(t=='Galaxy S5 Era')accent=const Color(0xFF67E58A);
          else if(oneUI)accent=const Color(0xFF78A9FF);
        });
      },
      child:AnimatedContainer(
        duration:const Duration(milliseconds:220),
        padding:const EdgeInsets.all(15),
        decoration:BoxDecoration(color:cardBg,borderRadius:BorderRadius.circular(cardRadius),border:Border.all(color:selected?activeAccent:Colors.white10,width:selected?1.5:1)),
        child:Row(children:[
          Icon(i,color:selected?activeAccent:Colors.white54,size:24),
          const SizedBox(width:12),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(t,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:13)),
            Text(s,style:const TextStyle(color:Colors.white54,fontSize:10)),
            Text(selected?'SELECTED • PREVIEW UPDATED':'TAP TO PREVIEW',style:TextStyle(color:activeAccent,fontSize:8,fontWeight:FontWeight.bold))
          ])),
          if(selected) Icon(Icons.check_circle,color:activeAccent,size:19)
        ])
      )
    )
  );
 }

 Widget choice(String t,String s)=>RadioListTile<String>(contentPadding:EdgeInsets.zero,dense:true,value:t,groupValue:themeName,onChanged:(v)=>setState(()=>themeName=v!),title:Text(t,style:const TextStyle(fontSize:13)),subtitle:Text(s,style:const TextStyle(fontSize:10,color:Colors.white38)),activeColor:accent);
 Widget slider(String t,double v,double min,double max,ValueChanged<double> cb)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t+'  '+v.round().toString(),style:const TextStyle(fontSize:11,color:Colors.white70)),Slider(value:v.clamp(min,max),min:min,max:max,onChanged:cb,activeColor:accent)]);
}

class S5LiquidBatteryPainter extends CustomPainter {
 final double progress;
 final double phase;
 final Color color;
 S5LiquidBatteryPainter({required this.progress,required this.phase,required this.color});
 @override
 void paint(Canvas canvas, Size size) {
  final body=Rect.fromLTWH(65,18,108,68);
  final radius=RRect.fromRectAndRadius(body,const Radius.circular(15));
  final outline=Paint()..color=color.withValues(alpha:.95)..style=PaintingStyle.stroke..strokeWidth=3;
  final cap=RRect.fromRectAndRadius(Rect.fromLTWH(175,38,8,28),const Radius.circular(3));
  canvas.drawRRect(radius,outline);
  canvas.drawRRect(cap,Paint()..color=color);
  canvas.save();
  canvas.clipRRect(RRect.fromRectAndRadius(body.deflate(4),const Radius.circular(11)));
  final level=progress.clamp(.02,1.0).toDouble();
  final fillTop=body.bottom-8-(body.height-16)*level;
  final wave=Path()..moveTo(body.left,fillTop);
  for(double x=body.left;x<=body.right+2;x+=2){
   final y=fillTop+math.sin((x-body.left)/body.width*math.pi*2+phase*math.pi*2)*3.2;
   wave.lineTo(x,y);
  }
  wave..lineTo(body.right,body.bottom)..lineTo(body.left,body.bottom)..close();
  canvas.drawPath(wave,Paint()..color=color.withValues(alpha:.8));
  final bubblePaint=Paint()..color=Colors.white.withValues(alpha:.8);
  for(int i=0;i<5;i++){
   final x=body.left+14+((i*19+phase*37)%78);
   final y=body.bottom-9-((phase*48+i*13)%math.max(12.0,(body.height-18)*progress.clamp(.02,1.0)));
   canvas.drawCircle(Offset(x,y),1.4+(i%2)*.7,bubblePaint);
  }
  canvas.restore();
  final text=TextPainter(text:TextSpan(text:'${(progress*100).round()}%',style:TextStyle(color:Colors.white,fontSize:13,fontWeight:FontWeight.w700,letterSpacing:1)),textDirection:TextDirection.ltr)..layout();
  text.paint(canvas,Offset((size.width-text.width)/2,92));
  final bolt=TextPainter(text:const TextSpan(text:'⚡',style:TextStyle(fontSize:25,color:Color(0xFFB9FFC8))),textDirection:TextDirection.ltr)..layout();
  bolt.paint(canvas,Offset((size.width-bolt.width)/2,39));
 }
 @override
 bool shouldRepaint(covariant S5LiquidBatteryPainter old)=>old.progress!=progress||old.phase!=phase||old.color!=color;
}

class InfinityUGlyphPainter extends CustomPainter{
 final Color color; final double glow;
 InfinityUGlyphPainter({required this.color,required this.glow});
 @override void paint(Canvas canvas,Size size){
  final rect=Rect.fromLTWH(size.width*.16,size.height*.08,size.width*.68,size.height*.82);
  final path=Path()..moveTo(rect.left,rect.top)..lineTo(rect.left,rect.bottom*.62)..quadraticBezierTo(rect.left,rect.bottom,rect.center.dx,rect.bottom)..quadraticBezierTo(rect.right,rect.bottom,rect.right,rect.bottom*.62)..lineTo(rect.right,rect.top);
  final halo=Paint()..color=color.withValues(alpha:.18+glow*.18)..style=PaintingStyle.stroke..strokeWidth=7..strokeCap=StrokeCap.round;
  canvas.drawPath(path,halo);
  final crisp=Paint()..color=color..style=PaintingStyle.stroke..strokeWidth=2.2..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
  canvas.drawPath(path,crisp);
  final lens=Paint()..color=const Color(0xFF02050B);
  canvas.drawCircle(Offset(size.width/2,size.height*.19),2.2,lens);
  final glint=Paint()..color=Colors.white.withValues(alpha:.55);
  canvas.drawCircle(Offset(size.width/2-.7,size.height*.19-.7),.7,glint);
 }
 @override bool shouldRepaint(covariant InfinityUGlyphPainter old)=>old.color!=color||old.glow!=glow;
}


class AodDemoScreen extends StatelessWidget {
 final Color accent;
 final int battery;
 final bool charging;
 const AodDemoScreen({
  super.key,
  required this.accent,
  required this.battery,
  required this.charging,
 });

 @override
 Widget build(BuildContext context) {
  final String level = battery < 0 ? '--' : '$battery%';
  return Scaffold(
   backgroundColor: const Color(0xFF02050B),
   body: GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => Navigator.of(context).pop(),
    child: SafeArea(
     child: Center(
      child: Column(
       mainAxisSize: MainAxisSize.min,
       children: [
        CustomPaint(
         size: const Size(42, 46),
         painter: InfinityUGlyphPainter(color: accent, glow: .45),
        ),
        const SizedBox(height: 24),
        Text(
         TimeOfDay.now().format(context),
         style: const TextStyle(
          color: Colors.white,
          fontSize: 58,
          fontWeight: FontWeight.w300,
          letterSpacing: 2,
         ),
        ),
        const SizedBox(height: 8),
        Text(
         DateTime.now().toLocal().toString().split(' ').first,
         style: const TextStyle(
          color: Colors.white54,
          fontSize: 12,
          letterSpacing: 1.5,
         ),
        ),
        const SizedBox(height: 28),
        Row(
         mainAxisSize: MainAxisSize.min,
         children: [
          Icon(
           charging ? Icons.bolt_rounded : Icons.battery_5_bar_rounded,
           color: charging ? aqua : accent,
          ),
          const SizedBox(width: 8),
          Text(
           charging ? 'CHARGING  $level' : 'BATTERY  $level',
           style: TextStyle(
            color: charging ? aqua : accent,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
           ),
          ),
         ],
        ),
        const SizedBox(height: 42),
        const Text(
         'TAP ANYWHERE TO CLOSE',
         style: TextStyle(
          color: Colors.white30,
          fontSize: 9,
          letterSpacing: 1.4,
         ),
        ),
       ],
      ),
     ),
    ),
   ),
  );
 }
}

