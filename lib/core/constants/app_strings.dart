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

  // Quran index & reader (Task 3)
  static const String quranSubtitle =
      'اختر سورتك، ابحث في الآيات، واقرأ بتدبّر مع التفسير والترجمة.';
  static const String searchSurahHint = 'ابحث عن سورة...';
  static const String filterAllSurahs = 'كل السور';
  static const String filterMeccan = 'مكية';
  static const String filterMedinan = 'مدنية';
  static const String filterFavorites = 'المفضلة ♥';
  static const String loadingSurahs = 'جارٍ تحميل فهرس السور...';
  static const String noMatchingSurah = 'لم نعثر على سورة بهذا الاسم.';
  static const String noFavoriteSurahs = 'لم تضف سورًا للمفضلة بعد.';
  static const String addedToFavorites = 'أُضيفت السورة للمفضلة.';
  static const String removedFromFavorites = 'أُزيلت السورة من المفضلة.';
  static const String toggleFavoriteSemantic = 'تبديل مفضلة السورة';
  static const String openSurahSemantic = 'فتح السورة في القارئ';
  static const String savedBookmarkBadge = 'علامتك المحفوظة';
  static const String lastReadBadge = 'آخر موضع قراءة';
  static const String resumeReading = 'استكمل القراءة';
  static const String searchQuranCta = 'ابحث في نص القرآن';
  static const String searchQuranHint =
      'ابحث عن كلمة أو عبارة في القرآن كله...';
  static const String searchButton = 'بحث';
  static const String searchMinChars = 'اكتب حرفين على الأقل للبحث.';
  static const String searchingQuran = 'جارٍ البحث في القرآن الكريم...';
  static const String searchNoResults = 'لم نعثر على نتائج مطابقة.';
  static const String searchIdleMessage =
      'اكتب كلمة أو جزءًا من آية للبحث في المصحف الشريف.';

  // Reader
  static const String readerSectionLabel = 'اقرأ بتدبّر';
  static const String loadingSurahText = 'جارٍ تحميل آيات السورة...';
  static const String bismillahText = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';
  static const String previousSurah = 'السورة السابقة';
  static const String nextSurah = 'السورة التالية';
  static const String readerSettings = 'إعدادات القراءة';
  static const String showTafsirToggle =
      'إظهار التفسير الميسّر عند اختيار الآية';
  static const String translationLabel = 'ترجمة المعاني';
  static const String translationNone = 'بدون ترجمة';
  static const String translationEnSahih = 'English — Sahih International';
  static const String translationFrHamidullah = 'Français — Hamidullah';
  static const String translationLoadFailed =
      'تعذّر تحميل الترجمة الآن؛ سيظهر النص العربي.';
  static const String saveBookmark = 'حفظ موضع القراءة';
  static const String copySurah = 'نسخ السورة';
  static const String listenSurahDisabled = 'استمع إلى السورة (قريبًا)';
  static const String listenSurahSoonNote =
      'سيتم تفعيل مشغل التلاوة في المرحلة القادمة.';
  static const String readerFooterHint =
      'اضغط على أي آية لعرض خياراتها (التفسير، الحفظ، النسخ، والمشاركة).';

  // Ayah action bar & tafsir
  static const String ayahActionTafsir = 'تفسير الآية';
  static const String ayahActionSave = 'حفظ';
  static const String ayahActionSaved = 'محفوظة';
  static const String ayahActionCopy = 'نسخ';
  static const String ayahActionShare = 'مشاركة';
  static const String ayahActionBookmark = 'وضع علامة';
  static const String copiedToast = 'تم النسخ.';
  static const String ayahSavedToast = 'حُفظت الآية في آياتك المحفوظة.';
  static const String ayahRemovedToast = 'أزيلت الآية من المحفوظات.';
  static const String bookmarkSavedPrefix = 'تم حفظ موضعك';
  static const String noAyahsToCopy = 'لا توجد آيات محملة للنسخ.';
  static const String loadingTafsir = 'جارٍ تحميل التفسير الميسّر...';
  static const String tafsirSourceNote =
      'التفسير الميسّر — مصدر البيانات: مشروع القرآن الكريم الرقمي (AlQuran Cloud).';
  static const String shareAyahSubject = 'آية من القرآن الكريم';

  // Saved ayahs
  static const String savedAyahsTitle = 'آياتي المحفوظة';
  static const String savedAyahsSubtitle =
      'الآيات التي أضفتها إلى المفضلة؛ اضغط على أي آية للانتقال إليها في القارئ.';
  static const String savedAyahsEmpty =
      'لم تحفظ آيات بعد. اختر أي آية من قارئ القرآن واضغط «حفظ».';
  static const String openInReader = 'عرض في القارئ';
  static const String removeLabel = 'إزالة';

  // Mushaf page reader (Task 4)
  static const String mushafHeaderTitle = 'وِرد · المصحف الشريف';
  static const String mushafIndexTitle = 'فهرس المصحف والانتقال السريع';
  static const String mushafTabPage = 'صفحة';
  static const String mushafTabSurah = 'سورة';
  static const String mushafTabJuz = 'جزء';
  static const String mushafPrevPage = 'الصفحة السابقة';
  static const String mushafNextPage = 'الصفحة التالية';
  static const String mushafGoToBookmark = 'علامتي المحفوظة';
  static const String mushafBookmarkShort = 'علامتي';
  static const String mushafNoBookmarkYet = 'لم تحفظ علامة قراءة بعد.';
  static const String mushafSelectAyahPrompt =
      'اضغط على أي آية لتحديدها وحفظ العلامة أو عرض التفسير.';
  static const String mushafFontSettings = 'خط المصحف';
  static const String mushafFontPreviewSample =
      'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَـٰنِ ٱلرَّحِیمِ';
  static const String mushafFocusModeOn = 'وضع القراءة الهادئ';
  static const String mushafFocusModeOff = 'إنهاء الوضع الهادئ';
  static const String mushafPageInputLabel = 'رقم الصفحة (١ - ٦٠٤)';
  static const String mushafInvalidPage = 'أدخل رقم صفحة صحيحًا من ١ إلى ٦٠٤.';
  static const String mushafGoAction = 'انتقل';
  static const String mushafLoadingPage = 'جارٍ تحميل صفحة المصحف...';
  static const String mushafJuzLabelPrefix = 'الجزء';
  static const String mushafPagePrefix = 'صفحة';

  // Audio player & offline downloads (Task 5)
  static const String playerTitle = 'مشغل التلاوة';
  static const String playerNowReciting = 'الآن تتلو';
  static const String playerReciterLabel = 'القارئ';
  static const String playerPlay = 'تشغيل التلاوة';
  static const String playerPause = 'إيقاف التلاوة مؤقتًا';
  static const String playerPrevSurah = 'السورة السابقة';
  static const String playerNextSurah = 'السورة التالية';
  static const String playerPrevAyah = 'الآية السابقة';
  static const String playerNextAyah = 'الآية التالية';
  static const String playerRewind10 = 'تراجع ١٠ ثوانٍ';
  static const String playerForward10 = 'تقديم ١٠ ثوانٍ';
  static const String playerSpeed = 'السرعة';
  static const String playerVolume = 'الصوت';
  static const String playerRepeatSurah = 'تكرار السورة';
  static const String playerRepeatAyah = 'تكرار الآية';
  static const String playerRepeatCount = 'إعادة';
  static const String playerRepeatTimes = 'مرة';
  static const String playerPlayFromHere = 'استمع من هنا';
  static const String playerListenSurah = 'استمع إلى السورة';
  static const String playerDurationUnavailable = 'غير متاحة';
  static const String playerConnecting = 'جارٍ الاتصال بالتلاوة...';
  static const String playerPlayingStatus = 'تُتلى الآن';
  static const String playerPausedStatus = 'التلاوة متوقفة مؤقتًا.';
  static const String playerReadyPrompt = 'اضغط تشغيل للاستماع إلى السورة.';
  static const String playerOfflinePlaying = 'تشغيل من الملف المحفوظ دون إنترنت.';
  static const String playerError =
      'تعذّر تحميل التلاوة من الخادم حاليًا. تحقق من الإنترنت أو جرّب قارئًا آخر.';
  static const String playerNoTimings =
      'التنقل بين الآيات غير متاح لهذا القارئ لعدم توفر توقيت الآيات.';
  static const String playerNoAyahTiming =
      'توقيت هذه الآية غير متاح للقارئ الحالي.';
  static const String playerFirstAyah = 'هذه أول آية في السورة.';
  static const String playerLastAyah = 'وصلت إلى نهاية السورة.';
  static const String playerTimingsAvailableNote =
      'التنقل والتكرار حسب توقيت الآيات المتاح لهذا القارئ.';
  static const String playerControlsNote =
      'استخدم الأزرار للتشغيل والتنقل بين السور.';
  static const String playerExpand = 'توسيع المشغل';
  static const String playerPlayingNowBadge = 'يتلى الآن';

  // Audio downloads
  static const String destDownloads = 'التحميلات الصوتية';
  static const String destDownloadsDesc = 'إدارة تلاوات السور المحفوظة للاستماع دون إنترنت';
  static const String downloadSurah = 'تحميل السورة للاستماع دون إنترنت';
  static const String downloadedBadge = 'محمّلة محليًا';
  static const String cancelDownload = 'إلغاء التحميل';
  static const String downloadStartedToast = 'بدأ تحميل التلاوة...';
  static const String downloadCompletedToast = 'تم حفظ التلاوة للاستماع دون إنترنت.';
  static const String downloadCancelledToast = 'تم إلغاء التحميل.';
  static const String downloadFailedToast = 'تعذر تحميل التلاوة. تحقق من الاتصال.';
  static const String downloadDeletedToast = 'تم حذف الملف الصوتي.';
  static const String downloadsEmpty =
      'لا توجد تلاوات محمّلة بعد. افتح المشغل واضغط على «تحميل السورة» للحفظ.';
  static const String downloadsActiveSection = 'تحميلات جارية';
  static const String downloadsSavedSection = 'السور المحفوظة';
  static const String downloadsPlayOffline = 'تشغيل';
}
