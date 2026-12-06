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

  // Prayer times, Adhan & Qibla (Task 6)
  static const String prayerHeroLabel = 'على مواقيت الطاعة';
  static const String prayerPageTitle = 'مواقيت الصلاة والأذان والقبلة';
  static const String prayerPageSubtitle =
      'مواقيت بتوقيت ١٢ ساعة (صباحًا/مساءً) مع تنبيه قبل الصلاة وصوت الأذان واتجاه القبلة.';
  static const String prayerTodayLabel = 'مواقيت اليوم';
  static const String prayerChooseCityHeading = 'حدد مدينتك';
  static const String prayerNextLabel = 'الصلاة القادمة:';
  static const String prayerCityHint = 'اسم المدينة';
  static const String prayerCountryHint = 'الدولة';
  static const String prayerShowTimes = 'عرض المواقيت';
  static const String prayerChooseFromList = 'اختر مدينة جاهزة';
  static const String prayerCityPickerTitle = 'اختر مدينة';
  static const String prayerCityPickerSearch = 'ابحث عن مدينة أو دولة...';
  static const String prayerUseCurrentLocation = 'استخدم موقعي الحالي تلقائيًا ←';
  static const String prayerCalculatingLocation = 'جاري تحديد موقعك الحالي...';
  static const String prayerCurrentLocationLabel = 'موقعك الحالي';
  static const String prayerLocationServiceDisabled =
      'خدمة الموقع متوقفة على الجهاز. شغّل GPS أو اختر المدينة يدويًا.';
  static const String prayerLocationDenied =
      'لم تسمح بالوصول للموقع. يمكنك إدخال المدينة يدويًا.';
  static const String prayerLocationDeniedForever =
      'إذن الموقع مرفوض بشكل دائم. افتح إعدادات التطبيق لمنحه أو أدخل المدينة يدويًا.';
  static const String prayerOpenAppSettings = 'فتح إعدادات الإذن';
  static const String prayerCalculationMethodLabel = 'طريقة الحساب';
  static const String prayerMadhabLabel = 'مذهب العصر';
  static const String prayerMadhabShafi = 'الجمهور (الشافعي والمالكي والحنبلي)';
  static const String prayerMadhabHanafi = 'المذهب الحنفي';
  static const String prayerLocalFallbackNote =
      'تم الحساب محليًا دون إنترنت عبر الحساب الفلكي.';
  static const String prayerMethodNotePrefix = 'طريقة الحساب: ';
  static const String prayerMethodNoteSuffix =
      '. راجع الجهة الرسمية في مدينتك عند اختلاف التوقيت.';
  static const String prayerAlAdhanDisclaimer =
      'الحساب عبر خدمة AlAdhan مع حفظ الشهر كاملًا للعمل دون إنترنت؛ قد تختلف المواقيت دقيقة أو دقيقتين باختلاف الجهة المحلية.';
  static const String prayerEnterCityCountryToast =
      'اكتب اسم المدينة والدولة أولًا.';

  // Prayer names
  static const String prayerFajr = 'الفجر';
  static const String prayerSunrise = 'الشروق';
  static const String prayerDhuhr = 'الظهر';
  static const String prayerAsr = 'العصر';
  static const String prayerMaghrib = 'المغرب';
  static const String prayerIsha = 'العشاء';

  // Adhan & Notification box
  static const String adhanSectionTitle = 'تنبيهات الصلاة والأذان';
  static const String adhanTestBtn = 'تجربة الأذان';
  static const String adhanStopBtn = 'إيقاف الأذان';
  static const String adhanNotifyToggle = 'تفعيل إشعار قبل الصلاة وعند دخول الوقت';
  static const String adhanPerPrayerTitle = 'تنبيهات كل صلاة';
  static const String adhanLeadLabel = 'التنبيه المسبق';
  static const String adhanLead0 = 'عند وقت الأذان فقط';
  static const String adhanLead5 = 'قبل الأذان بـ ٥ دقائق';
  static const String adhanLead10 = 'قبل الأذان بـ ١٠ دقائق';
  static const String adhanLead15 = 'قبل الأذان بـ ١٥ دقيقة';
  static const String adhanSoundToggle = 'تشغيل صوت الأذان عند دخول الوقت';
  static const String adhanVoiceLabel = 'صوت المؤذن';
  static const String adhanVoiceA1 = 'أذان مشاري العفاسي';
  static const String adhanVoiceA2 = 'أذان المسجد الحرام';
  static const String adhanVoiceA4 = 'أذان مكة';
  static const String adhanVoiceA9 = 'أذان المدينة المنورة';
  static const String adhanVoiceChime = 'نغمة تنبيه هادئة';
  static const String adhanBackgroundNote =
      'تُجدول الإشعارات محليًا للـ ٧ أيام القادمة بمقاطع صوتية مدمجة (أقل من ٣٠ ثانية) لتعمل حتى مع إغلاق التطبيق أو انقطاع الإنترنت.';
  static const String adhanTestNotificationBtn = 'إرسال إشعار تجريبي';
  static const String adhanTestNotificationTitle = 'تنبيه صلاة تجريبي · وِرد';
  static const String adhanTestNotificationBody =
      'إشعار تجريبي للتأكد من عمل الصوت والتنبيهات على جهازك بنجاح.';
  static const String adhanTestToast = 'جارٍ تشغيل تجربة الأذان...';
  static const String adhanStoppedToast = 'تم إيقاف الأذان.';
  static const String adhanScheduledToast = 'تمت جدولة تنبيهات الصلاة لـ ٧ أيام.';
  static const String adhanPermissionDeniedToast =
      'لم يُمنح إذن الإشعارات؛ لن تظهر تنبيهات الأذان خارج التطبيق.';
  static const String adhanExactAlarmTitle = 'صلاحية المنبّه الدقيق غير مفعّلة';
  static const String adhanExactAlarmBody =
      'لضمان وصول الأذان في وقته بالدقة التامة على أندرويد ١٢+، اسمح بإذن التنبيهات الدقيقة.';
  static const String adhanExactAlarmBtn = 'تفعيل المنبّه الدقيق';
  static const String adhanNotificationPermTitle = 'إذن الإشعارات مطلوب';
  static const String adhanNotificationPermBody =
      'اسمح بعرض الإشعارات على أندرويد ١٣+ حتى تصلك تنبيهات الصلاة والأذان.';
  static const String adhanNotificationPermBtn = 'منح الإذن';
  static const String adhanBatteryTitle = 'نصائح موثوقية الأذان في الخلفية';
  static const String adhanBatterySubtitle =
      'استثنِ تطبيق وِرد من تحسين البطارية لتفادي تأخير الإشعارات عند إغلاق الشاشة.';
  static const String adhanBatteryAction = 'فتح إعدادات البطارية';
  static const String adhanBatteryOk = 'التطبيق مستثنى من تقييد البطارية.';
  static const String adhanBatteryGuideBtn = 'دليل إعدادات الشركات المصنعة';

  // Qibla card
  static const String qiblaSectionLabel = 'اتجاه القبلة';
  static const String qiblaHeading = 'وجهتك إلى الكعبة';
  static const String qiblaNorthShort = 'ش';
  static const String qiblaEastShort = 'ق';
  static const String qiblaSouthShort = 'ج';
  static const String qiblaWestShort = 'غ';
  static const String qiblaDefaultResult = 'حدد مدينتك أو موقعك لحساب اتجاه القبلة.';
  static const String qiblaFromMyLocationBtn = 'احسب اتجاه القبلة من موقعي';
  static const String qiblaDegreesNote =
      'تُعرض الزاوية بالدرجات مع عقارب الساعة من الشمال الحقيقي.';
  static const String qiblaAlignedBadge = 'أنت الآن في اتجاه القبلة ✓';
  static const String qiblaSensorUnavailable =
      'مستشعر البوصلة غير متاح على هذا الجهاز؛ يُعرض الاتجاه الثابت من الشمال الحقيقي.';
  static const String qiblaCalibrationHint =
      'لتحسين الدقة، حرّك الهاتف في الهواء على شكل علامة ∞ بعيدًا عن المعادن.';

  // Azkar, Duas & Tasbeeh (Task 7)
  static const String azkarHeroLabel = 'حصن يومك';
  static const String azkarPageTitle = 'الأذكار اليومية';
  static const String azkarPageSubtitle =
      'أذكار الصباح والمساء والنوم وما بعد الصلاة وسائر الأحوال، موثقة بمصادرها وتكراراتها.';
  static const String azkarResetCategoryBtn = 'إعادة عدادات القسم';
  static const String azkarResetCategoryToast = 'تمت إعادة عدادات هذا القسم.';
  static const String azkarCompleteAllBtn = 'إتمام';
  static const String azkarItemCompletedToast = 'أكملت عدد تكرار هذا الذكر.';
  static const String azkarItemMarkedDoneToast = 'تم إتمام الذكر.';
  static const String azkarDayResetToast = 'بدأ يوم جديد؛ تم تصفير عدادات الأذكار اليومية.';
  static const String azkarSourcePrefix = 'المصدر: ';
  static const String azkarOpenSourceSemantic = 'فتح مصدر الذكر في المتصفح';
  static const String azkarCopyToast = 'تم نسخ النص.';

  static const String duasHeroLabel = 'ادعُ بقلب حاضر';
  static const String duasPageTitle = 'مكتبة الأدعية الشاملة';
  static const String duasPageSubtitle =
      'أدعية مختارة من القرآن الكريم والسنة النبوية الصحيحة مصنفة حسب حاجتك اليومية.';
  static const String duasSearchHint = 'ابحث في الأدعية...';
  static const String duasFilterAll = 'الكل';
  static const String duasEmptySearch = 'لا توجد أدعية تطابق بحثك.';
  static const String duasCopyBtn = 'نسخ الدعاء';
  static const String duasShareBtn = 'مشاركة';
  static const String duasFootnote =
      'جميع النصوص المأثورة مرفقة بمصدرها من القرآن الكريم أو كتب السنة للمراجعة والتحقق.';
  static const String duasLinkErrorToast = 'تعذّر فتح الرابط الخارجي.';

  static const String tasbeehHeroLabel = 'سبّح واذكر';
  static const String tasbeehPageTitle = 'عداد التسبيح';
  static const String tasbeehPageSubtitle =
      'عداد تفاعلي يحفظ تقدمك على هذا الجهاز مع حلقة متابعة.';
  static const String tasbeehChooseDhikrLabel = 'اختر الذكر';
  static const String tasbeehTargetLabel = 'الهدف';
  static const String tasbeehTarget33 = '٣٣ تسبيحة';
  static const String tasbeehTarget99 = '٩٩ تسبيحة';
  static const String tasbeehTarget100 = '١٠٠ تسبيحة';
  static const String tasbeehTargetOpen = 'مفتوح';
  static const String tasbeehOpenCounterSubtitle = 'عدّ مفتوح';
  static const String tasbeehTapBtn = 'سبّح ＋';
  static const String tasbeehTapAreaHint = 'اضغط هنا للتسبيح بيد واحدة';
  static const String tasbeehResetBtn = 'إعادة العداد';
  static const String tasbeehResetToast = 'تمت إعادة العداد.';
  static const String tasbeehNoteDisclaimer =
      'العداد للتذكير الشخصي، وليس عبادة محددة بعدد إلا ما ثبت به الدليل.';

  // Home, Khatma, Stats & Expanded Settings (Task 8)
  static const String homeGreetingMorning = 'صباح الخير والطاعة';
  static const String homeGreetingEvening = 'مساء الخير والسكينة';
  static const String homeHeroTitle = 'اجعل لقلبك وِردًا لا ينقطع.';
  static const String homeHeroSubtitle =
      'اقرأ المصحف الشريف، استمع لتلاوات خاشعة، حافظ على أذكارك، وتابع مواقيت الصلاة وختمتك في مساحة واحدة.';
  static const String homeDailyVerseSectionLabel = 'آيةٌ تضيء يومك';
  static const String homeDailyVerseNextBtn = 'آية أخرى ↻';
  static const String homeContinueReadingTitle = 'استكمل القراءة';
  static const String homeStartReadingHint = 'ابدأ تلاوتك اليومية من المصحف أو القارئ.';
  static const String homeOpenReaderBtn = 'فتح القارئ';
  static const String homeOpenMushafBtn = 'فتح المصحف';
  static const String homeAzkarTodayTitle = 'أذكار اليوم';
  static const String homeKhatmaTitle = 'تقدم الختمة';
  static const String homeQuickActionsTitle = 'اختصارات سريعة';
  static const String homeOpenAzkarBtn = 'تصفّح الأذكار';
  static const String homeOpenKhatmaBtn = 'متابعة الختمة';
  static const String homeOpenPrayerBtn = 'تفاصيل المواقيت والقبلة';

  // Khatma
  static const String khatmaHeroLabel = 'خطوة كل يوم';
  static const String khatmaPageTitle = 'خطّة ختم القرآن';
  static const String khatmaPageSubtitle =
      'حدد المدة التي تناسبك، وسجّل صفحاتك اليومية بسهولة.';
  static const String khatmaDurationPrompt = 'أريد ختم القرآن خلال';
  static const String khatmaInputLabel = 'أو أدخل عدد الصفحات التي قرأتها';
  static const String khatmaSaveProgressBtn = 'حفظ تقدمي';
  static const String khatmaUndoBtn = 'تراجع عن آخر إضافة';
  static const String khatmaResetBtn = 'بدء خطة جديدة';
  static const String khatmaResetConfirmTitle = 'بدء خطة جديدة';
  static const String khatmaResetConfirmBody =
      'هل تريد بدء خطة ختمة جديدة وإعادة التقدم إلى صفر؟';
  static const String khatmaResetConfirmAction = 'نعم، ابدأ من جديد';
  static const String khatmaCancelAction = 'إلغاء';
  static const String khatmaCompletedMsg =
      'ما شاء الله، أتممت الختمة المسجلة! تقبّل الله منك، يمكنك بدء خطة جديدة.';
  static const String khatmaSavedMsg =
      'التقدم محفوظ على هذا الجهاز. أضف ما قرأته اليوم لمتابعة خطتك.';
  static const String khatmaInvalidPagesToast =
      'أدخل عددًا صحيحًا من الصفحات أكبر من صفر.';
  static const String khatmaResetToast = 'بدأت خطة جديدة.';
  static const String khatmaUndoToast = 'تم التراجع عن آخر إضافة.';
  static const String khatmaQuickAdd1 = '+١ صفحة';
  static const String khatmaQuickAdd5 = '+٥ صفحات';
  static const String khatmaQuickAdd10 = '+حزب (١٠)';
  static const String khatmaQuickAdd20 = '+جزء (٢٠)';

  // Stats
  static const String statsHeroLabel = 'رحلتك مع وِرد';
  static const String statsPageTitle = 'ملخص إنجازك';
  static const String statsPageSubtitle =
      'ملخص محلي محفوظ على هذا الجهاز دون الحاجة لتسجيل حساب.';
  static const String statsSavedAyahsLabel = 'آية محفوظة';
  static const String statsKhatmaPagesLabel = 'صفحة في خطة الختمة';
  static const String statsFavoriteSurahsLabel = 'سورة مفضلة';
  static const String statsKhatmaDaysLabel = 'مدة خطة الختمة';
  static const String statsAzkarDoneLabel = 'أذكار اليوم المكتملة';
  static const String statsTasbeehTotalLabel = 'إجمالي التسبيحات';
  static const String statsWeeklyTitle = 'نشاط الختمة خلال ٧ أيام';
  static const String statsWeeklyEmpty = 'سجّل صفحاتك في خطة الختمة ليظهر نشاط الأسبوع هنا.';
  static const String statsReadingStatusTitle = 'موضع القراءة الحالي';

  // Expanded Settings
  static const String settingsMushafFontTitle = 'حجم خط المصحف';
  static const String settingsReciterDefaultTitle = 'القارئ الافتراضي للتلاوة';
  static const String settingsShowTafsirLabel = 'إظهار التفسير الميسّر تلقائيًا عند اختيار الآية';
  static const String settingsTranslationLabel = 'ترجمة معاني القرآن';
  static const String settingsPrayerEntryTitle = 'إعدادات الصلاة والأذان والقبلة';
  static const String settingsPrayerEntryDesc =
      'تحديد المدينة وطريقة الحساب ومذهب العصر وأصوات الأذان';
  static const String settingsPrivacyTitle = 'سياسة الخصوصية والمصادر المعتمدة';
  static const String settingsPrivacyDesc =
      'بياناتك محفوظة محليًا بالكامل مع توثيق المصادر الشرعية والتقنية';
  static const String settingsVersionTitle = 'إصدار التطبيق';
  static const String settingsVersionValue = 'وِرد · 1.0.0+1';
  static const String privacyScreenTitle = 'سياسة الخصوصية والمصادر المعتمدة';
  static const String privacyBadgeLabel = 'الشفافية والخصوصية';
  static const String privacyUpdatedLabel = 'آخر تحديث: ٢٠٢٦';
  static const String privacyNoDataHeading = '١. عدم جمع البيانات الشخصية والتخزين المحلي';
  static const String privacyNoDataBody =
      'تطبيق وِرد مجاني بالكامل ولا يطلب إنشاء حساب أو تسجيل دخول، ولا يحتوي على إعلانات أو أدوات تتبع إعلانية. جميع تفضيلاتك (المظهر العام، حجم الخط، القارئ الافتراضي، السور المفضلة، الآيات المحفوظة، علامة القراءة، تقدم الأذكار، التسبيح، وخطة الختمة) تُحفظ محليًا على جهازك فقط.';
  static const String privacyLocationHeading = '٢. إذن الموقع الجغرافي (حسب الطلب فقط)';
  static const String privacyLocationBody =
      'لا يُطلب إذن الوصول إلى موقعك الجغرافي تلقائيًا أبدًا؛ بل فقط عند ضغطك على زر «استخدم موقعي الحالي» أو «احسب اتجاه القبلة من موقعي». تُرسل الإحداثيات مباشرة إلى خادم AlAdhan API فقط لحساب مواقيت الصلاة واتجاه القبلة، ولا تُخزن على أي خادم خاص بنا.';
  static const String privacyNotificationHeading = '٣. إذن الإشعارات والتنبيهات الدقيقة';
  static const String privacyNotificationBody =
      'يُستخدم إذن الإشعارات والمنبّهات الدقيقة — فقط بعد تفعيلك للتنبيهات — لجدولة تنبيهات الصلاة والأذان محليًا على جهازك للـ ٧ أيام القادمة للعمل حتى مع إغلاق التطبيق أو انقطاع الإنترنت.';
  static const String privacyAudioHeading = '٤. بث التلاوات والإذاعات الإسلامية';
  static const String privacyAudioBody =
      'تُبث ملفات التلاوة الصوتية وتوقيتات الآيات وبث الإذاعات الإسلامية المباشرة مباشرة من خوادم MP3Quran، مع إمكانية تنزيل السور داخل مساحة التطبيق للاستماع دون إنترنت.';
  static const String privacySourcesHeading = '٥. المصادر الشرعية والتقنية المعتمدة';
  static const String privacyCacheHeading = '٦. العمل دون إنترنت والذاكرة المحلية';
  static const String privacyCacheBody =
      'يحفظ التطبيق نصوص القرآن الكريم وصفحات المصحف والتفسير الميسّر محليًا بشكل دائم بعد أول قراءة، كما يحفظ جدول مواقيت الصلاة الشهري بالكامل، وتبقى الأذكار والأدعية والسيرة النبوية والبودكاست مدمجة داخل التطبيق للعمل في وضع الطيران.';

  // Seerah, Podcasts & Radios (Task 9)
  static const String seerahHeroLabel = 'خير البشر ﷺ';
  static const String seerahPageTitle = 'السيرة النبوية المختصرة';
  static const String seerahPageSubtitle =
      'محطات مضيئة من حياة النبي محمد ﷺ منذ المولد إلى الوفاة، مع العِبر والدروس العملية.';
  static const String seerahFilterAll = 'كل المراحل';
  static const String seerahEraMakkah = 'العهد المكي';
  static const String seerahEraMadinah = 'بناء الدولة بالمدينة';
  static const String seerahEraConquests = 'الغزوات والفتح';
  static const String seerahLessonsTitle = 'أبرز الدروس المستفادة';
  static const String seerahSourceNote =
      'مرجع مختصر: كتب السيرة النبوية الموثوقة (الرحيق المختوم وصحيح السيرة).';
  static const String seerahPrevEvent = 'المحطة السابقة';
  static const String seerahNextEvent = 'المحطة التالية';
  static const String seerahOpenDetailsHint = 'اقرأ التفاصيل والدروس ←';
  static const String seerahEmptyMsg = 'لا توجد محطات في هذه المرحلة.';

  static const String podcastsHeroLabel = 'غذاء الروح والعقل';
  static const String podcastsPageTitle = 'البودكاست الديني والإذاعات المباشرة';
  static const String podcastsPageSubtitle =
      'استمع مباشرةً لإذاعات القرآن الكريم والسيرة النبوية، أو تصفّح أبرز البودكاستات الدينية الموثوقة.';
  static const String podcastsRecommendedHeading = 'بودكاست وسلاسل دينية موصى بها';

  static const String radioLiveLabel = 'بث صوتي مباشر · MP3Quran';
  static const String radioDefaultTitle = 'اختر إذاعة إسلامية للاستماع المباشر';
  static const String radioDefaultPrompt =
      'اضغط على أي إذاعة أدناه لبدء الاستماع المباشر.';
  static const String radioLoadingStations = 'جارٍ تحميل الإذاعات الإسلامية...';
  static const String radioStationsError =
      'تعذر تحميل الإذاعات المباشرة حاليًا؛ يمكنك متابعة البودكاست أدناه.';
  static const String radioRetryBtn = 'إعادة المحاولة';
  static const String radioPlayBtn = 'تشغيل الإذاعة';
  static const String radioPauseBtn = 'إيقاف مؤقت';
  static const String radioStopBtn = 'إيقاف';
  static const String radioLiveBadge = 'بث مباشر ▶';
  static const String radioPlayingBadge = 'يعمل الآن';
  static const String radioStreamError =
      'تعذر تشغيل البث المباشر حاليًا؛ جرّب إذاعة أخرى أو تحقق من الاتصال.';
  static const String radioResumeError = 'تعذر استئناف البث الآن.';
  static const String radioStoppedStatus = 'تم إيقاف البث المباشر.';
  static const String radioBroadcastAlbum = 'وِرد · الإذاعات الإسلامية';
}
