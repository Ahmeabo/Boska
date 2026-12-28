import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

const navy = Color(0xFF101C32), navy2 = Color(0xFF1A2B48), gold = Color(0xFFD7AE58), bg = Color(0xFFF4F5F7), ink = Color(0xFF172033), muted = Color(0xFF7B8493);
void main() => runApp(const DoorakApp());

class DoorakApp extends StatefulWidget { const DoorakApp({super.key}); @override State<DoorakApp> createState() => _DoorakAppState(); }
class _DoorakAppState extends State<DoorakApp> {
  bool en = false, confirmed = false; String role = 'customer'; int tab = 0, bookings = 1;
  String tr(String a, String b) => en ? b : a;
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'DOORAK', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: bg, colorScheme: ColorScheme.fromSeed(seedColor: navy, primary: navy, secondary: gold)),
    home: Directionality(textDirection: en ? TextDirection.ltr : TextDirection.rtl, child: Scaffold(
      appBar: AppBar(backgroundColor: navy, foregroundColor: Colors.white, title: const Text('DOORAK', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        actions: [
          PopupMenuButton<String>(icon: const Icon(Icons.account_circle_outlined), onSelected: (v) => setState(() {role=v;tab=0;}), itemBuilder: (_) => [
            PopupMenuItem(value:'customer',child:Text(tr('واجهة العميل','Customer view'))),
            PopupMenuItem(value:'barber',child:Text(tr('واجهة الحلاق','Barber view'))),
            PopupMenuItem(value:'admin',child:Text(tr('لوحة الإدارة','Admin dashboard')))]),
          TextButton(onPressed:()=>setState(()=>en=!en),child:Text(en?'عربي':'EN',style:const TextStyle(color:gold,fontWeight:FontWeight.bold)))
        ]),
      body: Column(children:[
        Container(width:double.infinity,color:const Color(0xFFFFF2D5),padding:const EdgeInsets.symmetric(horizontal:14,vertical:8),
          child:Row(children:[const Icon(Icons.visibility_outlined,color:Color(0xFF946B20),size:17),const SizedBox(width:7),Expanded(child:Text(tr('نسخة تجريبية للعرض — البيانات والحجوزات محاكاة','Investor demo — all data and bookings are simulated'),style:const TextStyle(color:Color(0xFF79591E),fontSize:11,fontWeight:FontWeight.w600)))])),
        Expanded(child:_page())
      ]),
      bottomNavigationBar: NavigationBar(backgroundColor:Colors.white,selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),indicatorColor:gold.withOpacity(.2),
        destinations: role=='customer' ? [NavigationDestination(icon:const Icon(Icons.home_outlined),label:tr('الرئيسية','Home')),NavigationDestination(icon:const Icon(Icons.map_outlined),label:tr('الخريطة','Map')),NavigationDestination(icon:const Icon(Icons.calendar_month_outlined),label:tr('حجوزاتي','Bookings')),NavigationDestination(icon:const Icon(Icons.person_outline),label:tr('حسابي','Profile'))]
        : role=='barber' ? [NavigationDestination(icon:const Icon(Icons.dashboard_outlined),label:tr('اليوم','Today')),NavigationDestination(icon:const Icon(Icons.groups_outlined),label:tr('الدور','Queue')),NavigationDestination(icon:const Icon(Icons.person_outline),label:tr('حسابي','Profile'))]
        : [NavigationDestination(icon:const Icon(Icons.space_dashboard_outlined),label:tr('ملخص','Overview')),NavigationDestination(icon:const Icon(Icons.storefront_outlined),label:tr('الصالونات','Salons')),NavigationDestination(icon:const Icon(Icons.analytics_outlined),label:tr('التقارير','Reports'))])
    )));
  Widget _page()=> role=='customer' ? (tab==1?_mapPage():tab==2?_bookings():tab==3?_profile():_customer()) : role=='barber' ? (tab==1?_queue():tab==2?_profile():_barber()) : (tab==1?_salons():tab==2?_reports():_admin());
  Widget _customer()=>ListView(padding:const EdgeInsets.all(18),children:[
    _heading(tr('أهلاً بك 👋','Welcome 👋')),Text(tr('احجز دورك عند حلاقك المفضل بدون انتظار.','Book your barber without the waiting.'),style:const TextStyle(color:muted)),
    const SizedBox(height:18),Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:const LinearGradient(colors:[navy,navy2]),borderRadius:BorderRadius.circular(20)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(tr('وقتك أغلى من الانتظار','Your time matters'),style:const TextStyle(color:gold,fontWeight:FontWeight.bold)),const SizedBox(height:8),
      Text(tr('احجز موعدك أو تابع الدور المباشر','Book an appointment or join the live queue'),style:const TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:14),
      FilledButton.icon(onPressed:_book,icon:const Icon(Icons.add),label:Text(tr('احجز الآن','Book now')),style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:navy))])),
    const SizedBox(height:22),_section(tr('صالونات قريبة منك','Nearby barbershops')),
    _salon('The Gentlemen',tr('شارع الجامعة، إربد','University St, Irbid'),'4.9','2.5'),_salon('Classic Barber',tr('الحصن، إربد','Al-Husn, Irbid'),'4.8','3'),_salon('Royal Cut',tr('وسط البلد، إربد','Downtown, Irbid'),'4.7','2')
  ]);
  Widget _salon(String name,String address,String rating,String price)=>Card(elevation:0,color:Colors.white,margin:const EdgeInsets.only(top:9),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),child:ListTile(
    leading:Container(width:48,height:48,decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(13)),child:const Icon(Icons.content_cut,color:gold)),
    title:Text(name,style:const TextStyle(fontWeight:FontWeight.bold,color:ink)),subtitle:Text('$address  •  ★ $rating  •  $price JOD',style:const TextStyle(color:muted,fontSize:11)),
    trailing:IconButton(onPressed:_book,icon:const Icon(Icons.arrow_forward_ios,size:16,color:navy))));
  Widget _mapPage()=>Column(children:[
    Padding(padding:const EdgeInsets.fromLTRB(16,16,16,10),child:Row(children:[
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        _heading(tr('الصالونات على الخريطة','Barbershops on the map')),
        Text(tr('استكشف مواقع صالونات إربد القريبة','Explore nearby barbershops in Irbid'),style:const TextStyle(color:muted,fontSize:12))
      ])),
      const Icon(Icons.location_on_outlined,color:gold,size:28)
    ])),
    Expanded(child:FlutterMap(
      options:MapOptions(initialCenter:LatLng(32.5556,35.8500),initialZoom:13),
      children:[
        TileLayer(urlTemplate:'https://tile.openstreetmap.org/{z}/{x}/{y}.png',userAgentPackageName:'com.doorak.app'),
        MarkerLayer(markers:[
          Marker(point:LatLng(32.5568,35.8515),width:130,height:58,child:_mapMarker('The Gentlemen')),
          Marker(point:LatLng(32.5485,35.8560),width:130,height:58,child:_mapMarker('Classic Barber')),
          Marker(point:LatLng(32.5587,35.8395),width:130,height:58,child:_mapMarker('Royal Cut')),
        ])
      ])),
    Container(color:Colors.white,padding:const EdgeInsets.symmetric(horizontal:14,vertical:10),child:Row(children:[
      const Icon(Icons.info_outline,color:muted,size:16),const SizedBox(width:7),
      Expanded(child:Text(tr('مواقع تجريبية تقريبية لأغراض العرض.','Approximate demo locations for presentation only.'),style:const TextStyle(color:muted,fontSize:10)))
    ]))
  ]);
  Widget _mapMarker(String name)=>GestureDetector(onTap:()=>_notice(name),child:Column(mainAxisSize:MainAxisSize.min,children:[
    Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(8),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.18),blurRadius:5)]),child:Text(name,style:const TextStyle(color:Colors.white,fontSize:9,fontWeight:FontWeight.bold))),
    const Icon(Icons.location_on,color:gold,size:27)
  ]));
  Widget _bookings()=>ListView(padding:const EdgeInsets.all(18),children:[_heading(tr('حجوزاتي','My bookings')),_bookingTile('The Gentlemen',tr('قص شعر + لحية','Haircut + beard'),confirmed?tr('مؤكد','Confirmed'):tr('بانتظار التأكيد','Awaiting confirmation'),'05:30 PM')]);
  Widget _barber()=>ListView(padding:const EdgeInsets.all(18),children:[_heading(tr('مرحباً، أحمد','Welcome, Ahmad')),Text(tr('ملخص عملك لهذا اليوم','Your business today'),style:const TextStyle(color:muted)),const SizedBox(height:16),Row(children:[Expanded(child:_stat(tr('حجوزات اليوم','Today bookings'),'$bookings',Icons.calendar_today)),const SizedBox(width:10),Expanded(child:_stat(tr('بانتظارهم','Waiting'),'3',Icons.people_outline))]),const SizedBox(height:20),_section(tr('الحجوزات القادمة','Upcoming appointments')),_queueTile('محمد خالد',tr('قص شعر','Haircut'),'05:30 PM',tr('قيد الانتظار','Waiting')),_queueTile('عمر أحمد',tr('حلاقة ذقن','Beard trim'),'06:00 PM',tr('قيد الانتظار','Waiting')),_queueTile('سامي يوسف',tr('قص شعر','Haircut'),'06:30 PM',tr('مؤكد','Confirmed'))]);
  Widget _queue()=>ListView(padding:const EdgeInsets.all(18),children:[_heading(tr('إدارة الدور المباشر','Live queue')),Text(tr('إدارة انتظار العملاء وتحديث حالتهم.','Manage customer waiting status.'),style:const TextStyle(color:muted)),_queueTile('محمد خالد',tr('قص شعر','Haircut'),'05:30 PM',tr('التالي','Next')),_queueTile('عمر أحمد',tr('حلاقة ذقن','Beard trim'),'06:00 PM',tr('بانتظار دوره','Waiting')),_queueTile('سامي يوسف',tr('قص شعر','Haircut'),'06:30 PM',tr('لاحقاً','Later')),FilledButton.icon(onPressed:()=>_notice(tr('تم تحديث حالة الدور التجريبية','Demo queue updated')),icon:const Icon(Icons.check),label:Text(tr('إنهاء الخدمة الحالية','Complete current service')))]);
  Widget _admin()=>ListView(padding:const EdgeInsets.all(18),children:[_heading(tr('لوحة الإدارة','Admin dashboard')),Text(tr('نظرة عامة على أداء منصة دورك','DOORAK platform overview'),style:const TextStyle(color:muted)),const SizedBox(height:16),Row(children:[Expanded(child:_stat(tr('الصالونات','Salons'),'24',Icons.storefront)),const SizedBox(width:10),Expanded(child:_stat(tr('الحجوزات','Bookings'),'186',Icons.event_available))]),const SizedBox(height:10),Row(children:[Expanded(child:_stat(tr('العملاء','Customers'),'1,240',Icons.people)),const SizedBox(width:10),Expanded(child:_stat(tr('نسبة الإكمال','Completion'),'92%',Icons.trending_up))]),const SizedBox(height:20),_section(tr('أحدث النشاطات','Recent activity')),_activity(tr('حجز جديد — The Gentlemen','New booking — The Gentlemen'),'05:12 PM'),_activity(tr('انضم صالون Classic Barber','Classic Barber joined'),'04:40 PM'),_activity(tr('تم إكمال حجز','Booking completed'),'04:15 PM')]);
  Widget _salons()=>ListView(padding:const EdgeInsets.all(18),children:[_heading(tr('إدارة الصالونات','Manage salons')),_salon('The Gentlemen',tr('إربد • نشط','Irbid • Active'),'4.9','156 bookings'),_salon('Classic Barber',tr('إربد • نشط','Irbid • Active'),'4.8','98 bookings'),_salon('Royal Cut',tr('إربد • بانتظار التفعيل','Irbid • Pending'),'4.7','64 bookings')]);
  Widget _reports()=>ListView(padding:const EdgeInsets.all(18),children:[_heading(tr('التقارير والمؤشرات','Reports & insights')),_stat(tr('إجمالي الحجوزات التجريبية','Demo bookings total'),'1,842',Icons.insights),const SizedBox(height:12),_stat(tr('متوسط تقييم الصالونات','Average salon rating'),'4.8 / 5',Icons.star),const SizedBox(height:12),_stat(tr('نمو شهري افتراضي','Illustrative monthly growth'),'+18%',Icons.show_chart),const SizedBox(height:12),Text(tr('الأرقام افتراضية لأغراض العرض فقط.','Figures are illustrative and for demonstration only.'),style:const TextStyle(color:muted,fontSize:12))]);
  Widget _profile()=>ListView(padding:const EdgeInsets.all(18),children:[_heading(tr('الحساب التجريبي','Demo profile')),const CircleAvatar(radius:35,backgroundColor:navy,child:Icon(Icons.person,color:gold,size:35)),const SizedBox(height:12),Text(tr('أحمد محمد','Ahmad Mohammad'),textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.bold,color:ink,fontSize:18)),Text(tr('إربد، الأردن','Irbid, Jordan'),textAlign:TextAlign.center,style:const TextStyle(color:muted)),const SizedBox(height:20),ListTile(leading:const Icon(Icons.language),title:Text(tr('اللغة','Language')),subtitle:Text(en?'English':'العربية'),onTap:()=>setState(()=>en=!en)),ListTile(leading:const Icon(Icons.info_outline),title:Text(tr('حول دورك','About DOORAK')),subtitle:Text(tr('حجزك.. في مكانك','Your booking, right where you are')))]);
  Widget _heading(String s)=>Padding(padding:const EdgeInsets.only(bottom:6),child:Text(s,style:const TextStyle(fontSize:23,fontWeight:FontWeight.w900,color:ink)));
  Widget _section(String s)=>Padding(padding:const EdgeInsets.only(bottom:7),child:Text(s,style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold,color:ink)));
  Widget _stat(String label,String value,IconData icon)=>Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:gold),const SizedBox(height:10),Text(value,style:const TextStyle(fontSize:23,fontWeight:FontWeight.w900,color:navy)),Text(label,style:const TextStyle(color:muted,fontSize:11))]));
  Widget _queueTile(String name,String service,String time,String status)=>Card(elevation:0,color:Colors.white,child:ListTile(leading:const CircleAvatar(backgroundColor:navy,child:Icon(Icons.person,color:gold)),title:Text(name,style:const TextStyle(fontWeight:FontWeight.bold,color:ink)),subtitle:Text('$service • $time'),trailing:Text(status,style:const TextStyle(color:Color(0xFF9A742E),fontSize:11,fontWeight:FontWeight.bold))));
  Widget _bookingTile(String name,String service,String status,String time)=>Card(elevation:0,color:Colors.white,child:ListTile(leading:const Icon(Icons.event_available,color:gold),title:Text(name,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('$service • $time'),trailing:Text(status,style:const TextStyle(color:navy,fontSize:11))));
  Widget _activity(String s,String time)=>ListTile(contentPadding:EdgeInsets.zero,leading:const CircleAvatar(backgroundColor:Color(0xFFEDE5D5),child:Icon(Icons.bolt,color:navy)),title:Text(s,style:const TextStyle(fontSize:13,color:ink)),trailing:Text(time,style:const TextStyle(fontSize:11,color:muted)));
  void _book()=>showDialog(context:context,builder:(c)=>AlertDialog(title:Text(tr('تأكيد حجز تجريبي','Confirm demo booking')),content:Text(tr('حجز قص شعر لدى The Gentlemen الساعة 05:30 مساءً.','Book a haircut at The Gentlemen at 5:30 PM.')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(tr('إلغاء','Cancel'))),FilledButton(onPressed:(){setState((){bookings++;confirmed=true;});Navigator.pop(c);_notice(tr('تم إنشاء الحجز التجريبي','Demo booking created'));},child:Text(tr('تأكيد الحجز','Confirm')))]));
  void _notice(String s)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s),backgroundColor:navy));
}
