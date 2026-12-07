# وِرد (Wird) — القرآن الكريم والأذكار ومواقيت الصلاة

تطبيق إسلامي شامل ومجاني بتصميم عربي RTL أصيل (نسخة Flutter من تطبيق الويب وِرد)، يجمع المصحف الشريف، التلاوات الصوتية مع مزامنة الآيات، الأذكار اليومية، مكتبة الأدعية، المسبحة، مواقيت الصلاة وإشعارات الأذان والقبلة، خطة الختمة، الإحصائيات، السيرة النبوية، البودكاست، وإذاعات القرآن المباشرة.

- **Package ID:** `com.ward.quran`
- **Version:** `1.0.0+1`
- **Flutter SDK:** `3.47.9` (Dart `^3.13.7`)
- **Android SDK:** `minSdk 24` · `targetSdk 36`

---

## المعمارية والبنية البرمجية

يتّبع التطبيق بنية Feature-First مع فصل الطبقات (`data` / `domain` / `presentation`):

```text
lib/
├── core/
│   ├── constants/      # النصوص، ثوابت API، مفاتيح التخزين
│   ├── data/           # StaticDataLoader وقراءة ملفات JSON المضمنة
│   ├── di/             # حقن التبعيات (GetIt)
│   ├── network/        # DioClient (المهل، إعادة المحاولة التلقائية، Result)
│   ├── responsive/     # نقاط التوقف Compact / Medium / Expanded والشبكات المرنة
│   ├── router/         # GoRouter ومسارات التطبيق الـ 19
│   ├── storage/        # Hive (الكاش الدائم والزمني) + PrefsService
│   ├── theme/          # WardColors، WardTypography (Cairo + Amiri)، WardTokens
│   ├── utils/          # تطبيع النصوص العربية ArabicTextUtils والوقت والهجري
│   └── widgets/        # AppError، AppLoading، SectionCard، EmptyState
└── features/
    ├── audio/          # WardAudioHandler (audio_service + just_audio)، توقيت الآيات، التحميلات
    ├── azkar/          # الأذكار مع إعادة التعيين اليومية التلقائية ومصادر التخريج
    ├── duas/           # مكتبة الأدعية المصنفة مع البحث المطبّع والمشاركة
    ├── home/           # لوحة اليوم، الآية اليومية، استكمال القراءة، الصلاة والختمة
    ├── khatma/         # خطط ختم القرآن (15/30/60/90 يومًا) والتسجيل اليدوي
    ├── mushaf/         # المصحف (604 صفحة RTL بالرسم العثماني مع التمرير والتخزين المسبق)
    ├── podcasts/       # البودكاست الديني + إذاعات MP3Quran المباشرة
    ├── prayer/         # مواقيت الصلاة (AlAdhan + adhan_dart)، القبلة، جدولة 7 أيام للأذان
    ├── quran/          # فهرس 114 سورة، القارئ، التفسير الميسّر، البحث، الآيات المحفوظة
    ├── seerah/         # السيرة النبوية المختصرة والتسلسل الزمني
    ├── settings/       # الإعدادات، المظهر، الخصوصية (/more/privacy)
    ├── shell/          # الهيكل المتجاوب (NavigationBar / Rail / Drawer) + المشغل المصغر
    ├── stats/          # الإحصائيات المحلية وتقدم القراءة
    └── tasbeeh/        # عداد التسبيح والأهداف والاهتزاز التفاعلي
```

---

## مصادر البيانات وسياسة التخزين المؤقت

| المصدر | الغرض | استراتيجية التخزين |
| :--- | :--- | :--- |
| [AlQuran Cloud API](https://alquran.cloud/api) | نص السور، صفحات المصحف (604 صفحة بالرسم العثماني)، التفسير الميسّر (`ar.muyassar`)، والبحث | تخزين دائم على الجهاز (`Hive`) عند أول فتح (Cache-First) مع الجلب المسبق للصفحات المجاورة `±2` |
| [MP3Quran API](https://www.mp3quran.net/ar/api) | ملفات تلاوة 10 قرّاء، توقيت الآيات (`ayat_timing`)، والإذاعات المباشرة (`radios`) | تخزين دائم لقراءات التوقيت، وتحميل اختياري لملفات MP3 محليًا عبر `AudioDownloadsRepository` |
| [AlAdhan API](https://aladhan.com/prayer-times-api) | جداول المواقيت الشهرية وزاوية القبلة | تخزين جدول الشهر كاملًا محليًا، مع الرجوع للحساب الفلكي المحلي عبر `adhan_dart` عند انقطاع الشبكة |
| `assets/data/*.json` | الآية اليومية، الأذكار، الأدعية، السيرة النبوية، والبودكاست | مضمنة بالكامل داخل حزمة التطبيق وتعمل 100% دون إنترنت |
| `PrefsService` (`SharedPreferences`) | المظهر، حجم الخط، المفضلات، آخر قراءة، العلامة المرجعية، الأذكار، التسبيح، الختمة | تخزين محلي خالص على الجهاز فقط |

---

## جدول تدقيق العمل دون إنترنت (Offline Audit)

تم اختبار بناء الإصدار (`com.ward.quran` — `app-release.apk`) فعليًا على المحاكي `emulator-5554` مع تفعيل **وضع الطيران الكامل (`airplane_mode_on=1`)** وتعطيل Wi-Fi وبيانات الهاتف، ومراجعة مخرجات كل شاشة وسجل النظام (`logcat`):

| الشاشة / الميزة | السلوك عند انقطاع الإنترنت (وضع الطيران) | الحالة |
| :--- | :--- | :--- |
| **الرئيسية (`Home`)** | تعمل بالكامل محليًا (الترحيب، آية اليوم، بطاقة آخر قراءة، وعداد الصلاة) | تعمل بالكامل |
| **فهرس القرآن (`QuranIndex`)** | يعرض جميع السور الـ 114 من البيانات المضمنة مع التصفية والبحث المحلي في أسماء السور | يعمل بالكامل |
| **قراءة سورة مخزّنة مسبقًا** | تفتح السورة المخزّنة في `Hive` (مثل الفاتحة بعد فتحها سابقًا) وتعمل القراءة والتلاوة المحمّلة محليًا | تعمل بالكامل |
| **قراءة سورة غير مخزّنة** | لا تظهر شاشة فارغة؛ تعرض واجهة الخطأ `AppError` مع زر **إعادة المحاولة** | تدهور متدرج سليم |
| **البحث في نص القرآن** | عند البحث دون اتصال يظهر `AppError` مع زر **إعادة المحاولة** بدل الشاشة الفارغة | تدهور متدرج سليم |
| **الآيات المحفوظة (`SavedAyahs`)** | تقرأ وتدير البيانات المحفوظة محليًا في `PrefsService` | تعمل بالكامل |
| **المصحف (`Mushaf`)** | الصفحات المفتوحة مسبقًا والمخزّنة تفتح دون شبكة؛ الصفحات غير المخزّنة تعرض `AppError` مع زر **إعادة المحاولة** | تدهور متدرج سليم |
| **الأذكار (`Azkar`) والأدعية (`Duas`) والتسبيح (`Tasbeeh`)** | تعمل جميعها بالكامل من ملفات JSON المضمنة مع حفظ العدادات والتصفير اليومي محليًا | تعمل بالكامل |
| **الصلاة والقبلة (`Prayer`)** | تعرض المواقيت من الكاش الشهري أو عبر الحساب الفلكي المحلي (`adhan_dart`)، وتعمل بوصلة القبلة دون شبكة | تعمل بالكامل |
| **الختمة (`Khatma`) والإحصائيات (`Stats`)** | تعمل بالكامل من التخزين المحلي (`PrefsService`) | تعمل بالكامل |
| **السيرة النبوية (`Seerah` & Detail)** | تعمل جميع المحطات والنصوص والتنقل السابق/التالي دون إنترنت | تعمل بالكامل |
| **التحميلات الصوتية (`Downloads`)** | تعرض التلاوات المحملة وتسمح بتشغيلها أو تعرض حالة خلو التحميلات بوضوح | تعمل بالكامل |
| **البودكاست والإذاعات (`Podcasts`)** | قائمة البودكاست المضمنة تعمل بالكامل دون إنترنت، وقسم الإذاعات المباشرة يعرض `AppError` مع **إعادة المحاولة** | تدهور متدرج سليم |
| **الإعدادات والخصوصية (`Settings` & `Privacy`)** | تعمل بالكامل محليًا | تعمل بالكامل |

---

## التشغيل المحلي والتطوير

### المتطلبات
- Flutter SDK (`>= 3.47.x`) و Android SDK
- **ملاحظة خاصة بنظام Windows:** إذا كان مسار المجلد الأب يحتوي على أحرف غير لاتينية (مثل `ورد`)، يفضّل ربط المسار بحرف قرص مؤقت قبل أوامر Gradle/Flutter:
  ```powershell
  subst W: "d:\flutter_course\ورد"
  cd W:\quran
  flutter pub get
  flutter run
  ```

### الفحص والاختبارات
```powershell
flutter analyze --no-pub
flutter test --no-pub
```

---

## إعداد وبناء نسخة الإصدار لأندرويد (Release)

1. انسخ ملف القالب [`android/key.properties.example`](android/key.properties.example) إلى `android/key.properties` (مُضاف إلى `.gitignore` ولا يُرفع أبدًا إلى المستودع):
   ```properties
   storePassword=YOUR_STORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=upload
   storeFile=ward-release.jks
   ```
2. أنشئ مفتاح التوقيع إذا لم يكن موجودًا داخل `android/app/ward-release.jks`:
   ```powershell
   keytool -genkeypair -v -keystore android/app/ward-release.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
   ```
3. يفعّل [`android/app/build.gradle.kts`](android/app/build.gradle.kts) تصغير الشيفرة والموارد (`isMinifyEnabled = true`, `isShrinkResources = true`) مع [`android/app/proguard-rules.pro`](android/app/proguard-rules.pro) للحفاظ على فئات `audio_service`, `just_audio`, Media3, `flutter_local_notifications`, و`PrayerSystemChangeReceiver`.
4. أوامر البناء:
   ```powershell
   flutter build apk --release --no-pub
   flutter build appbundle --release --no-pub
   ```
   > **ملاحظة بيئة البناء:** يتطلب أمر `flutter build appbundle --release` وجود أداة `apkanalyzer` مكتملة داخل `Android/Sdk/cmdline-tools/latest/bin/` للتحقق البعدي من تجريد رموز `.so`.

---

## سياسة الخصوصية

- صفحة الخصوصية داخل التطبيق: المسار `/more/privacy` ([`PrivacyScreen`](lib/features/settings/presentation/screens/privacy_screen.dart)).
- نسخة الويب المستقلة الجاهزة للاستضافة المباشرة (مثل GitHub Pages): [`docs/privacy.html`](docs/privacy.html).
- يؤكد التطبيق: لا توجد حسابات مستخدمين ولا إعلانات ولا تتبع، التفضيلات محفوظة محليًا فقط، الموقع الجغرافي يُطلب فقط عند ضغط المستخدم ويُرسل حصريًا إلى AlAdhan API، والتلاوات تُبث من خوادم MP3Quran.

---

## قائمة التحقق النهائية (Verification & Remaining Platform Notes)

- [x] `flutter analyze --no-pub` — `No issues found!`
- [x] `flutter test --no-pub` — جميع الاختبارات ناجحة (`77/77`) متضمنة مصفوفات الاستجابة ذات الـ 42 حالة (`Compact / Medium / Expanded`، الفاتح والداكن، ومعامل خط `1.0x / 1.3x`) واختبار دخان لجميع المسارات الـ 19 وشاشة الخصوصية ورياضيات الختمة ومحاكاة 5 دقائق (1,500 نبضة) لحالة الصوت.
- [x] بناء `app-release.apk` موقّعًا ومصغّرًا بـ R8 والتحقق من شهادة التوقيع عبر `apksigner` ومراجعة أذونات الـ Manifest المدمجة.
- [x] بناء `app-release.aab` الموقّع والتحقق عبر `jarsigner` ومن وجود `BUNDLE-METADATA/com.android.tools.build.debugsymbols/*/*.so.sym` داخل الأرشيف؛ *تنبيه بيئة الجهاز:* خروج `flutter build appbundle` نفسه برمز `1` سببه نقص ملف `cmdline-tools/latest/bin/apkanalyzer` على جهاز التطوير الحالي بعد نجاح مخرجات Gradle.
- [x] اختبار نسخة الإصدار (`com.ward.quran`) فعليًا على المحاكي `emulator-5554` مع تشغيل الصوت والتحقق من `media_session` والذاكرة (`~108 MB TOTAL PSS` بعد 15 ثانية تشغيل) وتدقيق وضع الطيران الكامل.
- [ ] **التحقق على نظام iOS / جهاز حقيقي فعلي:** لم يُبنَ أو يُختبر تطبيق iOS لكون بيئة التطوير الحالية تعمل على نظام Windows (لا تتوفر Xcode)، كما أن اختبار الـ 5 دقائق الصوتي نُفّذ بمحاكاة 1,500 نبضة في الاختبار الآلي إضافةً إلى تشغيل حيّ لمدة 15 ثانية على محاكي أندرويد بنسخة الإصدار.
