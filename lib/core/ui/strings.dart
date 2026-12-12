/// نصوص الواجهة. الواجهة عربية فقط، فتكفي فئة واحدة الآن، وتنتقل إلى ملفات
/// .arb إن احتجنا لغة ثانية.
abstract final class S {
  static const appName = 'طلاقة';

  // التنقل
  static const navToday = 'اليوم';
  static const navReview = 'المراجعة';
  static const navProgress = 'التقدم';
  static const navMore = 'المزيد';

  // الرئيسية
  static const startToday = 'ابدأ جلسة اليوم';
  static const minimumSession = 'جلسة 10 دقائق';
  static const levelCardTitle = 'مستواك الحالي';
  static const levelUnknown = 'يُحدَّد بعد اختبار تحديد المستوى';
  static const streakTitle = 'سلسلة الأيام';
  static const dueReviews = 'مراجعات مستحقة';
  static const pendingEvaluations = 'تقييمات معلّقة';
  static const comingInPhase1 = 'تعمل في المرحلة 1';

  static const resumeSession = 'أكمل جلستك';
  static const stageFinished = 'أنهيت كل الوحدات المكتوبة حتى الآن';
  /// تمييز العدد بالعربية: دقيقة، دقيقتان، 3–10 دقائق، 11 فأكثر دقيقة.
  static String minutes(int n) => switch (n % 100) {
        _ when n == 1 => 'دقيقة',
        _ when n == 2 => 'دقيقتان',
        >= 3 && <= 10 => '$n دقائق',
        _ => '$n دقيقة',
      };
  static String unitLesson(String stage, int unit, String topic, int lesson, int count, String title) =>
      '$stage · الوحدة $unit «$topic» · الجلسة $lesson من $count: $title';
  static String stepOf(int i, int n) => 'الخطوة $i من $n';

  // مشغّل الجلسة
  static const closeSession = 'إغلاق الجلسة والعودة لاحقاً';
  static const next = 'التالي';
  static const finishSession = 'أنهِ الجلسة';
  static const timeUp = 'انتهى الوقت المقترح لهذه الخطوة. أكمل براحتك أو انتقل للتالية.';
  static const comingInBatch4 = 'لصق الحوار وتقييمه يُضاف في الدفعة 4 (التقييمات المعلّقة).';
  static const showTranscript = 'إظهار النص';
  static const hideTranscript = 'إخفاء النص';
  static const listenTwice = 'استمع مرتين: الأولى بلا نص، والثانية مع النص والعبارات المبرزة.';
  static const chunksInText = 'عبارات هذا النص · اضغط لترى المعنى';
  static const noticingHint = 'اكتب جملة عنك أنت تستخدم فيها العبارة. ستصبح بطاقتك الشخصية.';
  static const personalSentence = 'جملتك الشخصية';
  static const shadowingHint = 'كرر كل جملة بصوت عالٍ مع الصوت في الوقت نفسه.';
  static const guidedHint = 'أجب عن كل سؤال بصوت عالٍ مستخدماً عبارات اليوم.';
  static const conversationGoal = 'هدفك في هذا الموقف';
  static const copyPartner = 'انسخ نص الشريك وافتح Claude';
  static const copied = 'نُسخ النص. افتح تطبيق Claude والصقه، ثم تحدث بالصوت أو بالكتابة.';
  static const fluencyHint = 'قل القصة نفسها ثلاث مرات: في 4 دقائق، ثم 3، ثم 2. ستلاحظ أنك تسرع في كل مرة.';
  static String fluencyRound(int n, int m) => 'المحاولة $n: $m دقائق';
  static const finalTaskTitle = 'المهمة الختامية';
  static const rubricTitle = 'ستُقيَّم في';
  static const reflectWorked = 'ما الذي نجح اليوم؟';
  static const reflectMissing = 'ما العبارة التي احتجتها ولم تجدها؟';
  static const reflectMissingHint = 'اكتبها بالعربية؛ ستصبح بطاقة';
  static const reflectMood = 'كيف تشعر بعد الجلسة؟';
  static const sessionDone = 'أحسنت!';
  static String sessionDoneLesson(String title) => 'أنهيت جلسة «$title».';
  static const sessionDoneMinimum = 'أنهيت جلسة الحد الأدنى، واحتُسب اليوم يوماً نشطاً.';
  static String sessionDuration(int n) => 'المدة: ${minutes(n)}';
  static const backHome = 'العودة إلى الرئيسية';

  // المراجعة
  static String hours(int n) => switch (n % 100) {
        _ when n == 1 => 'ساعة',
        _ when n == 2 => 'ساعتان',
        >= 3 && <= 10 => '$n ساعات',
        _ => '$n ساعة',
      };
  static String days(int n) => switch (n % 100) {
        _ when n == 1 => 'يوم',
        _ when n == 2 => 'يومان',
        >= 3 && <= 10 => '$n أيام',
        _ => '$n يوماً',
      };

  /// متى تعود البطاقة، كما يُكتب تحت أزرار التقييم.
  static String interval(Duration d) {
    if (d.inHours < 1) return minutes(d.inMinutes < 1 ? 1 : d.inMinutes);
    if (d.inDays < 1) return hours(d.inHours);
    return days(d.inDays);
  }

  static String reviewCounts(int due, int fresh) => '$due مستحقة · $fresh جديدة اليوم';
  static const sayInEnglish = 'قلها بالإنجليزية بصوت عالٍ';
  static const whatDoesItMean = 'ماذا تعني؟';
  static const completeSentence = 'أكمل الجملة بصوت عالٍ';
  static const fixSentence = 'صحّح هذه الجملة بصوت عالٍ';
  static const showHint = 'تلميح';
  static const showAnswer = 'أظهر الإجابة';
  static const howWasIt = 'كيف كان تذكّرك؟';
  static const keyboardHint = 'المسافة: أظهر الإجابة · 1–4: التقييم';
  static const noReviewsNow = 'لا توجد مراجعات الآن. البطاقات الجديدة تُصنع من عبارات خطوة «الملاحظة».';
  static String reviewsDone(int n) => 'أحسنت، أنهيت $n مراجعة الآن.';
  static String reviewProgress(int i, int n) => '$i من $n';
  static const addToCards = 'أضف إلى بطاقاتي';
  static const addedToCards = 'أُضيفت إلى بطاقاتك';
  static const alreadyInCards = 'موجودة في بطاقاتك من قبل';

  // شاشات المرحلة القادمة
  static const progressPlaceholder = 'لوحة التقدم والرسم الراداري تأتيان في المرحلة 1.';

  // المزيد
  static const systemCheck = 'فحص النظام';
  static const systemCheckSubtitle = 'تحقق من أن كل أجزاء المرحلة 0 تعمل على هذا الجهاز';

  // فحص النظام
  static const checkPlatform = 'الجهاز';
  static const checkConfig = 'إعدادات القياس';
  static const checkContent = 'محتوى المنهج';
  static const checkDatabase = 'قاعدة البيانات';
  static const checkEngine = 'محرك القياس على المثال المحسوب';
  static const addTestEvent = 'أضف حدث اختبار';
  static const ok = 'سليم';
  static const failed = 'فشل';
  static const loading = 'جارٍ التحميل…';

  // ─── الصوت (الدفعة 3) ───
  static const audioUnavailable = 'الصوت غير متاح على هذا الجهاز الآن: اقرأ بصوت عالٍ وتابع.';
  static const listen = 'استمع';
  static const listenSlow = 'ببطء';
  static const listenAll = 'استمع للنص كاملاً';
  static const record = 'سجّل';
  static const repeat = 'كرّر';
  static String stopRecording(String clock) => 'أوقف  $clock';
  static const processing = 'أجهّز ما سمعته…';
  static const micFailed = 'لم أصل إلى الميكروفون. اسمح للتطبيق باستخدامه من إعدادات الجهاز أو المتصفح، ثم أعد المحاولة.';
  static const retry = 'أعد المحاولة';
  static const noRecognizer = 'التعرّف على الكلام غير متاح على هذا الجهاز بعد: يُحفظ تسجيلك، وتقيّم نفسك.';
  static const heardNothing = 'لم أسمع كلاماً إنجليزياً. اقترب من الميكروفون وأعد المحاولة.';
  static const youSaid = 'سمعتُ:';
  static String clarity(int pct) => 'الوضوح $pct٪';
  static const legendMatched = 'نُطقت';
  static const legendSubstituted = 'سُمعت مختلفة';
  static const legendMissing = 'لم تُسمع';
  static const askAndAnswer = 'اسمع السؤال وأجب';
  static String latency(String sec) => 'بدأتَ الكلام بعد $sec ثانية';
  static const savedNoTranscript = 'حُفظ التسجيل.';
  static String roundResult(String clock, int words, int wpm) => 'المدة $clock، $words كلمة تقريباً، نحو $wpm كلمة في الدقيقة';
  static String roundLocked(int n) => 'تُفتح بعد المحاولة ${n - 1}';
  static const finalTaskRecord = 'سجّل المهمة';
  static const finalTaskSaved = 'حُفظت مهمتك. تقييمها بالمعايير مع Claude يُضاف في الدفعة 4.';
  static const sayIt = 'قُلها بصوتك';
  static const suggested = 'مقترح';
  static String matchPct(int pct) => 'طابقتَ $pct٪ من العبارة';
}
