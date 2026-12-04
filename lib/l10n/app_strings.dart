import 'package:flutter/material.dart';

/// Simple localization map for Salka (English + Arabic).
class S {
  final Locale locale;
  S(this.locale);

  static S of(BuildContext context) => Localizations.of<S>(context, S)!;

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  bool get isAr => locale.languageCode == 'ar';

  String t(String key) {
    final row = _strings[key];
    if (row == null) return key;
    return isAr ? row[1] : row[0];
  }

  String fareEGP(num v) =>
      isAr ? '${v.toStringAsFixed(v % 1 == 0 ? 0 : 1)} ج.م' : 'EGP ${v.toStringAsFixed(v % 1 == 0 ? 0 : 1)}';

  String minutes(int m) => isAr ? '$m دقيقة' : '$m min';

  String km(double k) => isAr ? '$k كم' : '${k} km';

  String pointsLabel(int p) => isAr ? '$p نقطة' : '$p pts';

  String timeRange(String a, String b) => isAr ? '$b – $a' : '$a–$b';
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();
  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);
  @override
  Future<S> load(Locale locale) async => S(locale);
  @override
  bool shouldReload(_SDelegate old) => false;
}

final Map<String, List<String>> _strings = {
  // App / general
  'app_name': ['Salka', 'سلّك'],
  'tagline': ['Multimodal transport across Greater Cairo', 'تنقّل بكل سهولة في أنحاء القاهرة الكبرى'],
  'continue_btn': ['Continue', 'متابعة'],
  'skip': ['Skip', 'تخطي'],
  'save': ['Save', 'حفظ'],
  'cancel': ['Cancel', 'إلغاء'],
  'submit': ['Submit', 'إرسال'],
  'close': ['Close', 'إغلاق'],
  'ok': ['OK', 'حسناً'],
  'confirm': ['Confirm', 'تأكيد'],
  'back': ['Back', 'رجوع'],
  'search': ['Search', 'بحث'],
  'swap': ['Swap origin and destination', 'تبديل نقطة البداية والوجهة'],

  // Onboarding
  'onboard1_title': ['Plan smarter trips', 'خطّط رحلات أذكى'],
  'onboard1_body': ['Metro, LRT, BRT, buses, microbuses and walking — all in one trip.', 'المترو والLRT والBRT والأوتوبيس والميكروباص والمشي — كلها في رحلة واحدة.'],
  'onboard2_title': ['Community verified', 'موثّق من المجتمع'],
  'onboard2_body': ['Scouts add and update real fares and routes so info stays fresh.', 'الكشّافين بيضيفوا وبيحدّثوا الخطوط والأسعار الحقيقية علشان المعلومات تفضل دقيقة.'],
  'onboard3_title': ['Navigate live', 'ملاحة مباشرة'],
  'onboard3_body': ['Step-by-step guidance with off-route alerts and instant re-routing.', 'إرشاد خطوة بخطوة مع تنبيهات الخروج عن المسار وإعادة التخطيط فورًا.'],
  'get_started': ['Get started', 'ابدأ الآن'],

  // Auth
  'login': ['Log in', 'تسجيل الدخول'],
  'signup': ['Sign up', 'إنشاء حساب'],
  'welcome_back': ['Welcome back', 'أهلاً بعودتك'],
  'create_account': ['Create your account', 'أنشئ حسابك'],
  'email': ['Email', 'البريد الإلكتروني'],
  'phone': ['Phone number', 'رقم الموبايل'],
  'password': ['Password', 'كلمة المرور'],
  'full_name': ['Full name', 'الاسم الكامل'],
  'or': ['or', 'أو'],
  'google_signin': ['Continue with Google', 'المتابعة باستخدام جوجل'],
  'role_question': ['How will you use Salka?', 'إزاي هتستخدم سلّك؟'],
  'rider': ['Rider', 'راكب'],
  'rider_desc': ['Search and navigate routes', 'ابحث عن الخطوط وتنقّل بينها'],
  'scout': ['Scout', 'كشّاف'],
  'scout_desc': ['Add & update routes, earn points', 'أضف وحدّث الخطوط واكسب نقاط'],
  'have_account': ['Already have an account? Log in', 'عندك حساب بالفعل؟ سجّل الدخول'],
  'no_account': ["New here? Create an account", 'جديد هنا؟ أنشئ حساب'],
  'demo_hint': ['Demo build — any credentials work', 'نسخة تجريبية — أي بيانات تعمل'],

  // Home
  'where_to': ['Where to?', 'رايح على فين؟'],
  'home_shortcut': ['Home', 'المنزل'],
  'work_shortcut': ['Work', 'الشغل'],
  'current_location': ['Current location', 'موقعي الحالي'],
  'nearby_lines': ['Nearby lines', 'الخطوط القريبة'],
  'map_placeholder_note': ['Interactive map coming soon — placeholder view', 'الخريطة التفاعلية قريبًا — عرض مبدئي'],

  // Nav bar
  'nav_home': ['Home', 'الرئيسية'],
  'nav_favorites': ['Favorites', 'المفضلة'],
  'nav_trips': ['Trips', 'رحلاتي'],
  'nav_profile': ['Profile', 'حسابي'],

  // Route search
  'route_search': ['Route search', 'ابحث عن خط'],
  'origin': ['Origin', 'من'],
  'destination': ['Destination', 'إلى'],
  'choose_place': ['Choose a place', 'اختار مكان'],
  'my_current_location': ['My current location', 'موقعي الحالي'],
  'criteria': ['Preferences', 'تفضيلات'],
  'fastest': ['Fastest', 'الأسرع'],
  'cheapest': ['Cheapest', 'الأرخص'],
  'least_walking': ['Least walking', 'أقل مشي'],
  'fewest_transfers': ['Fewest transfers', 'أقل تحويلات'],
  'find_routes': ['Find routes', 'ابحث عن خطوط'],
  'leave_now': ['Leave now', 'السفر الآن'],

  // Results
  'routes_found': ['{n} routes found', 'تم العثور على {n} خطوط'],
  'total_time': ['Total time', 'الوقت الكلي'],
  'fare': ['Fare', 'التكلفة'],
  'walking': ['Walking', 'المشي'],
  'transfers': ['transfers', 'تحويلات'],
  'transfer_1': ['1 transfer', 'تحويل واحد'],
  'transfers_n': ['{n} transfers', '{n} تحويلات'],
  'no_transfers': ['No transfers', 'بدون تحويل'],
  'why_this': ['Why this route?', 'ليه الخط ده؟'],
  'view_details': ['View details', 'شوف التفاصيل'],

  // Reliability badges
  'verified': ['Verified', 'موثّق'],
  'unverified': ['Unverified', 'غير موثّق'],
  'stale': ['Stale', 'قديم'],
  'new_label': ['New', 'جديد'],

  // Modes
  'mode_metro': ['Metro', 'المترو'],
  'mode_lrt': ['LRT', 'LRT'],
  'mode_brt': ['BRT', 'BRT'],
  'mode_bus': ['Bus', 'أوتوبيس'],
  'mode_microbus': ['Microbus', 'ميكروباص'],
  'mode_walk': ['Walk', 'مشي'],
  'mode_monorail': ['Monorail', 'المونوريل'],

  // Route details
  'route_details': ['Route details', 'تفاصيل الخط'],
  'steps': ['Steps', 'الخطوات'],
  'modify_route': ['Modify route', 'تعديل الخط'],
  'replace_mode': ['Replace mode', 'استبدال وسيلة'],
  'avoid_mode': ['Avoid mode', 'تجنّب وسيلة'],
  'replace_with': ['Replace with', 'استبدل بـ'],
  'start_navigation': ['Start navigation', 'ابدأ الملاحة'],
  'report_issue': ['Report issue', 'ابلّغ عن مشكلة'],
  'add_favorite': ['Add to favorites', 'أضف للمفضلة'],
  'remove_favorite': ['Remove from favorites', 'إزالة من المفضلة'],
  'line': ['Line', 'الخط'],
  'ride_from': ['From', 'من'],
  'ride_to': ['To', 'إلى'],
  'platform': ['Platform', 'الرصيف'],
  'estimated_arrival': ['Est. arrival', 'الوصول المتوقع'],

  // Navigation screen
  'live_navigation': ['Live navigation', 'الملاحة المباشرة'],
  'next_stop': ['Next stop', 'المحطة التالية'],
  'then': ['Then', 'وبعدها'],
  'arrive_at': ['Arrive at', 'الوصول إلى'],
  'off_route_title': ['You are off route', 'انت خارج المسار'],
  'off_route_body': ['It looks like you moved away from the planned path.', 'يبدو أنك ابتعدت عن المسار المخطط.'],
  'reroute': ['Re-route', 'إعادة التخطيط'],
  'end_trip': ['End trip', 'إنهاء الرحلة'],
  'walk_m': ['Walk {m} m', 'امشِ {m} متر'],
  'ride_stops_n': ['Ride {n} stops', 'اركب {n} محطات'],
  'get_off_at': ['Get off at', 'انزل في'],

  // Trip complete
  'trip_complete': ['Trip complete!', 'تمام! خلصت الرحلة'],
  'rate_route': ['Rate this route', 'قيّم الخط'],
  'rate_scout': ['Rate the Scout', 'قيّم الكشّاف'],
  'rate_scout_optional': ['Optional — reward the scout who added this route', 'اختياري — كافئ الكشّاف اللي ضاف الخط ده'],
  'tag_time_accurate': ['Time accurate', 'الوقت دقيق'],
  'tag_fare_accurate': ['Fare accurate', 'السعر دقيق'],
  'tag_easy_transfer': ['Easy transfer', 'تحويل سهل'],
  'submit_rating': ['Submit rating', 'إرسال التقييم'],
  'thanks_rating': ['Thanks! Your feedback keeps routes fresh 🙌', 'شكرًا! تقييمك بيخلي المعلومات دقيقة 🙌'],
  'skip_for_now': ['Skip for now', 'تخطّي دلوقتي'],

  // Favorites & history
  'favorites': ['Favorites', 'المفضلة'],
  'favorites_empty': ['No favorites yet. Tap the heart on any route to save it.', 'مفيش مفضلات لسه. دوس على القلب في أي خط علشان تحفظه.'],
  'trip_history': ['Trip history', 'سجل الرحلات'],
  'history_empty': ['Your completed trips will appear here.', 'رحلاتك المنتهية هتظهر هنا.'],
  're_run': ['Search this route again', 'ابحث عن الخط ده تاني'],
  'today': ['Today', 'النهارده'],
  'yesterday': ['Yesterday', 'امبارح'],

  // Report issue
  'report_issue_title': ['Report an issue', 'ابلّغ عن مشكلة'],
  'issue_wrong_fare': ['Wrong fare', 'السعر غلط'],
  'issue_route_stopped': ['Route stopped running', 'الخط وقف'],
  'issue_stop_moved': ['Stop moved', 'المحطة اتنقلت'],
  'issue_other': ['Other', 'مشكلة تانية'],
  'issue_details': ['Details (optional)', 'تفاصيل (اختياري)'],
  'issue_hint': ['Tell us what you saw…', 'قولنا شفت إيه…'],
  'report_sent': ['Report sent — thank you!', 'تم إرسال البلاغ — شكرًا!'],

  // Profile
  'profile': ['Profile', 'الملف الشخصي'],
  'points': ['Points', 'النقاط'],
  'level': ['Level', 'المستوى'],
  'level_newcomer': ['Newcomer', 'مبتدئ'],
  'level_scout': ['Scout', 'كشّاف'],
  'level_trusted': ['Trusted Scout', 'كشّاف موثوق'],
  'level_expert': ['Cairo Expert', 'خبير القاهرة'],
  'badges': ['Badges', 'الأوسمة'],
  'badge_first_route': ['First Route', 'أول خط'],
  'badge_verified_5': ['5 Verified', '٥ موثّقة'],
  'badge_helper': ['Helper', 'مساعد'],
  'badge_city_master': ['City Master', 'سيد المدينة'],
  'language': ['Language', 'اللغة'],
  'account_type': ['Account type', 'نوع الحساب'],
  'become_scout': ['Become a Scout', 'ابقى كشّاف'],
  'become_scout_desc': ['Add routes, help the community, earn points', 'ضيف خطوط وساعد المجتمع واكسب نقاط'],
  'logout': ['Log out', 'تسجيل الخروج'],
  'next_level': ['{p} points to next level', '{p} نقطة للمستوى الجاي'],
  'routes_contributed': ['Routes contributed', 'خطوط أضفتها'],
  'reports_updating': ['Reports updating', 'بلاغات بتتحدّث'],

  // Scout screens
  'add_route': ['Add route', 'أضف خط'],
  'record_gps': ['Record GPS trace', 'سجّل مسار GPS'],
  'pick_stops': ['Pick stops on map', 'حدّد المحطات على الخريطة'],
  'recording': ['Recording…', 'جارٍ التسجيل…'],
  'stop_recording': ['Stop recording', 'أوقف التسجيل'],
  'tap_map_add_stops': ['Tap the map to add stops in order', 'دوس على الخريطة علشان تضيف المحطات بالترتيب'],
  'clear_stops': ['Clear', 'امسح'],
  'route_name': ['Route name', 'اسم الخط'],
  'route_name_hint': ['e.g. Microbus: Nasr City ⇄ Ramses', 'مثال: ميكروباص: مدينة نصر ⇄ رمسيس'],
  'mode': ['Mode', 'الوسيلة'],
  'fare_egp': ['Fare (EGP)', 'التكلفة (ج.م)'],
  'notes': ['Notes', 'ملاحظات'],
  'notes_hint': ['Frequency, pickup points, tips…', 'عدد المرات، أماكن الركوب، نصائح…'],
  'submission_saved': ['Submitted for review — thanks!', 'تم الإرسال للمراجعة — شكرًا!'],
  'my_submissions': ['My submissions', 'طلباتي'],
  'status_pending': ['Pending', 'قيد المراجعة'],
  'status_verified': ['Verified', 'موثّقة'],
  'status_rejected': ['Rejected', 'مرفوضة'],
  'submissions_empty': ['Routes you add will appear here with their review status.', 'الخطوط اللي تضيفها هتظهر هنا مع حالة المراجعة.'],
  'earned_points': ['+{p} pts when verified', '+{p} نقطة عند التوثيق'],

  // Admin
  'admin_review': ['Review queue', 'قائمة المراجعة'],
  'admin_only': ['Admin', 'مسؤول'],
  'approve': ['Approve', 'قبول'],
  'reject': ['Reject', 'رفض'],
  'approved_msg': ['Approved — now visible to riders', 'تم القبول — الخط بقى ظاهر للركاب'],
  'rejected_msg': ['Rejected', 'تم الرفض'],
  'queue_empty': ['Nothing to review 🎉', 'مفيش حاجة للمراجعة 🎉'],
  'submitted_by': ['Submitted by', 'أضافه'],

  // Places (placeholder data)
  'pl_tahrir': ['Tahrir Square', 'ميدان التحرير'],
  'pl_ramses': ['Ramses Station', 'محطة رمسيس'],
  'pl_nasr': ['Nasr City', 'مدينة نصر'],
  'pl_maadi': ['Maadi', 'المعادي'],
  'pl_giza': ['Giza', 'الجيزة'],
  'pl_heliopolis': ['Heliopolis', 'مصر الجديدة'],
  'pl_october': ['6 October City', 'السادس من أكتوبر'],
  'pl_cairoair': ['Cairo International Airport', 'مطار القاهرة الدولي'],
  'pl_newcapital': ['New Cairo', 'القاهرة الجديدة'],
  'pl_elmarg': ['El Marg', 'المرج'],
  'pl_dokki': ['Dokki', 'الدقي'],
  'pl_shorouk': ['New Capital', 'العاصمة الإدارية'],
};
