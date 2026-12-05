/// Centralized Arabic UI strings and accessibility labels for Ward (وِرد).
abstract final class AppStrings {
  static const String appName = 'وِرد';
  static const String appTagline = 'القرآن الكريم والأذكار والسيرة ومواقيت الصلاة';
  static const String appHeroBadge = 'سكينةٌ لقلبك في كل يوم';

  // Primary navigation tabs
  static const String navHome = 'الرئيسية';
  static const String navQuran = 'القرآن';
  static const String navAzkar = 'الأذكار';
  static const String navPrayer = 'الصلاة';
  static const String navMore = 'المزيد';

  // Semantics for primary navigation
  static const String semNavHome = 'الانتقال إلى الرئيسية';
  static const String semNavQuran = 'الانتقال إلى فهرس القرآن الكريم';
  static const String semNavAzkar = 'الانتقال إلى الأذكار اليومية';
  static const String semNavPrayer = 'الانتقال إلى مواقيت الصلاة';
  static const String semNavMore = 'الانتقال إلى المزيد من الأقسام';

  // More / secondary destination titles
  static const String destMushaf = 'المصحف';
  static const String destMushafDesc = 'تصفّح صفحات المصحف الشريف بالرسم العثماني';
  static const String destReading = 'القراءة';
  static const String destReadingDesc = 'قراءة السور مع التفسير والبحث وحفظ الموضع';
  static const String destDuas = 'الأدعية';
  static const String destDuasDesc = 'مكتبة الأدعية الشاملة من القرآن والسنة';
  static const String destSeerah = 'السيرة';
  static const String destSeerahDesc = 'السيرة النبوية المختصرة بمحطاتها الموثقة';
  static const String destPodcasts = 'البودكاست';
  static const String destPodcastsDesc = 'البودكاست الديني والإذاعات المباشرة';
  static const String destTasbeeh = 'التسبيح';
  static const String destTasbeehDesc = 'عداد التسبيح اليومي والأهداف المخصصة';
  static const String destKhatma = 'الختمة';
  static const String destKhatmaDesc = 'خطّة ختم القرآن الكريم ومتابعة الإنجاز';
  static const String destStats = 'الإحصائيات';
  static const String destStatsDesc = 'ملخص إنجازك اليومي في القراءة والأذكار';
  static const String destSaved = 'المحفوظات';
  static const String destSavedDesc = 'آياتك المحفوظة وعلامات القراءة';
  static const String destSettings = 'الإعدادات';
  static const String destSettingsDesc = 'المظهر وحجم خط القرآن وتفضيلات التطبيق';

  // Core states & actions
  static const String loading = 'جاري التحميل...';
  static const String errorTitle = 'تعذّر إتمام الطلب';
  static const String errorDefault = 'حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى.';
  static const String retry = 'إعادة المحاولة';
  static const String emptyTitle = 'لا توجد بيانات لعرضها';
  static const String emptyDefault = 'ستظهر العناصر هنا عند توفرها.';
  static const String backLabel = 'رجوع';
  static const String closeLabel = 'إغلاق';

  // Placeholder screen copy
  static const String placeholderBadge = 'قيد البناء';
  static const String placeholderNote =
      'هذه الواجهة المبدئية جزء من هيكل التطبيق الأساسي، وسيتم تفعيل بياناتها الكاملة في المهام التالية.';

  // Settings
  static const String settingsTitle = 'الإعدادات';
  static const String themeSectionTitle = 'المظهر العام';
  static const String themeSectionSubtitle = 'اختر وضع العرض المناسب لك';
  static const String themeSystem = 'تلقائي (حسب النظام)';
  static const String themeLight = 'الوضع النهاري';
  static const String themeDark = 'الوضع الليلي';
  static const String toggleThemeSemantic = 'تبديل مظهر التطبيق';
  static const String quranFontSectionTitle = 'حجم خط القرآن الكريم';
  static const String quranFontSample =
      '﴿ أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ ﴾';
  static const String quranFontRef = 'سورة الرعد · الآية ٢٨';
  static const String decreaseFont = 'تصغير الخط';
  static const String increaseFont = 'تكبير الخط';
  static const String resetFont = 'إعادة للافتراضي';
  static const String openDesignGallery = 'معرض نظام التصميم';
  static const String openDesignGalleryDesc =
      'عرض جميع الألوان والخطوط والمكونات وحالاتها';
  static const String themeChangedToast = 'تم تحديث المظهر وحفظه.';
  static const String fontChangedToast = 'تم حفظ حجم الخط.';

  // Design gallery
  static const String designGalleryTitle = 'معرض نظام التصميم';
  // Temporary Task 2 debug screen strings
  static const String debugDataTitle = 'اختبار طبقة البيانات والكاش';
  static const String debugDataDesc =
      'شاشة مؤقتة لاختبار جلب السور والمصحف والتفسير والتوقيتات والعمل دون إنترنت';
  static const String debugDataFetchAll = 'جلب وتحديث البيانات';
  static const String debugDataClearCache = 'مسح الكاش';
  static const String debugDataCacheCleared = 'تم مسح الكاش المحلي.';
  static const String debugDataFromCache = 'من الكاش المحلي';
  static const String debugDataFromNetwork = 'من الشبكة';
  static const String galleryColorsTitle = 'لوحة الألوان';
  static const String galleryMushafTitle = 'نموذج صفحة المصحف';
  static const String galleryTypographyTitle = 'سُلّم الخطوط';
  static const String galleryStatesTitle = 'حالات المكونات والشارات';
  static const String galleryControlsTitle = 'عناصر التحكم والتفاعل';
  static const String gallerySampleButton = 'زر رئيسي';
  static const String gallerySampleOutlined = 'زر ثانوي';
  static const String gallerySampleTextBtn = 'زر نصي';
  static const String gallerySampleInputHint = 'ابحث في السور أو الأذكار...';
  static const String gallerySampleSnackBar = 'رسالة تنبيه بتصميم وِرد';
  static const String galleryShowSheet = 'عرض نافذة متجاوبة';
  static const String galleryShowSnackBar = 'عرض تنبيه';
}
