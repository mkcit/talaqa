/// نصوص الواجهة. الواجهة عربية فقط، فتكفي فئة واحدة الآن، وتنتقل إلى ملفات
/// .arb إن احتجنا لغة ثانية.
abstract final class S {
  /// اسم المستوى كما يراه المتعلم: المراحل الداخلية (A2.1، B1.2) تظهر باسم مستواها (A2، B1).
  static String level(String code) => code == 'Pre-A1' ? 'Pre A1' : code.split('.').first;

  /// رقم الوحدة داخل المستوى: النصف الثاني من المستوى (A2.2 مثلاً) يكمل ترقيم الأول،
  /// فوحدته الأولى هي الوحدة 9. كل نصف ثماني وحدات بحسب المنهج.
  static int unitNumber(String code, int order) => code.endsWith('.2') ? order + 8 : order;

  static const appName = 'طلاقة';

  // التنقل
  static const navToday = 'الرئيسية';
  static const navReview = 'المراجعة';
  static const navProgress = 'التقدم';
  static const navMore = 'المزيد';

  // الرئيسية
  static const startToday = 'ابدأ جلسة اليوم';
  static const minimumSession = 'جلسة 10 دقائق';
  static const levelCardTitle = 'مستواك الحالي';
  static const levelUnknown = 'يُحدَّد بعد اختبار تحديد المستوى';
  static const streakTitle = 'سلسلة الأيام';
  static String streakValue(int current, int best, bool today) => switch ((current, today)) {
    (0, _) => 'ابدأ اليوم: خطوة واحدة من جلسة تكفي',
    (_, false) => '${_days(current)} · تعلّم اليوم لتستمر',
    _ => '${_days(current)} · الأفضل ${_days(best)}',
  };
  static String _days(int n) => switch (n) {
    1 => 'يوم واحد',
    2 => 'يومان',
    >= 3 && <= 10 => '$n أيام',
    _ => '$n يوماً',
  };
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
      '${level(stage)} · الوحدة ${unitNumber(stage, unit)} «$topic» · الدرس $lesson من $count: $title';
  static String stepOf(int i, int n) => 'الخطوة $i من $n';

  // مشغّل الجلسة
  static const closeSession = 'إغلاق الجلسة والعودة لاحقاً';
  static const next = 'التالي';
  static const previous = 'السابق';
  static const finishSession = 'أنهِ الجلسة';
  static const timeUp = 'انتهى الوقت المقترح لهذه الخطوة. أكمل براحتك أو انتقل للتالية.';
  static const showTranscript = 'إظهار النص';
  static const hideTranscript = 'إخفاء النص';
  static const chunksInText = 'عبارات هذا النص · اضغط لترى المعنى';
  static const noticingHint = 'تعلّم عبارات الدرس واحدة واحدة.';
  static const example = 'مثال';
  static const personalSentence = 'جملتك الشخصية';
  static const conversationGoal = 'هدفك في هذا الموقف';
  static const copyPartner = 'انسخ التعليمات وافتح Claude';
  static const copied = 'نُسخ النص. افتح تطبيق Claude والصقه، ثم تحدث بالصوت أو بالكتابة.';
  static String fluencyRound(int n, int m) => 'المحاولة $n: $m دقائق';
  static const finalTaskTitle = 'المهمة الختامية';
  static const rubricTitle = 'ستُقيَّم في';
  static const reflectWorked = 'ما الذي نجح اليوم؟';
  static const reflectMissing = 'ما العبارة التي احتجتها ولم تجدها؟';
  static const reflectMissingHint = 'اكتبها بالعربية؛ ستصبح بطاقة';
  static const reflectMood = 'كيف تشعر بعد الجلسة؟';
  static const sessionDone = 'أحسنت!';
  static String sessionDoneLesson(String title) => 'أنهيت جلسة «$title».';
  static const sessionDoneMinimum = 'أنهيت الجلسة القصيرة، واحتُسب اليوم في سلسلة أيامك.';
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
  static const noReviewsNow = 'لا توجد مراجعات الآن. كل عبارة تتعلّمها في الدروس تصير بطاقة تراجعها هنا في وقتها.';
  static String reviewsDone(int n) => 'أحسنت، أنهيت $n مراجعة الآن.';
  static String reviewProgress(int i, int n) => '$i من $n';
  static const addToCards = 'أضف إلى بطاقاتي';
  static const addedToCards = 'أُضيفت إلى بطاقاتك';
  static const alreadyInCards = 'موجودة في بطاقاتك من قبل';

  // شاشات المرحلة القادمة

  // المزيد
  static const systemCheck = 'فحص النظام';
  static const systemCheckSubtitle = 'تحقق من أن الصوت والميكروفون والتخزين تعمل على هذا الجهاز';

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
  static const micFailed =
      'لم أصل إلى الميكروفون. اسمح للتطبيق باستخدامه من إعدادات الجهاز أو المتصفح، ثم أعد المحاولة.';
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
  static String roundResult(String clock, int words, int wpm) =>
      'المدة $clock، $words كلمة تقريباً، نحو $wpm كلمة في الدقيقة';
  static String roundLocked(int n) => 'تُفتح بعد المحاولة ${n - 1}';
  static const finalTaskRecord = 'سجّل المهمة';
  static const finalTaskSaved = 'حُفظت مهمتك.';
  static const sayIt = 'قُلها بصوتك';
  static const suggested = 'مقترح';
  static String matchPct(int pct) => 'طابقتَ $pct٪ من العبارة';

  // ─── التقييمات (الدفعة 4) ───
  static const evalWaiting = 'بانتظار التقييم';
  static const evalNone = 'لا شيء ينتظر التقييم. المهمة الختامية والمحادثات الملصوقة تصل إلى هنا.';
  static const evalStep1 = '1. انسخ الطلب وافتح Claude';
  static const evalStep1Hint = 'ينسخ كل ما ينتظر في نص واحد. الصقه في محادثة جديدة مع Claude.';
  static const evalCopyOpen = 'انسخ الكل وافتح Claude';
  static const evalCopied = 'نُسخ الطلب. الصقه في محادثة جديدة مع Claude، ثم انسخ كتلة الكود من رده.';
  static const evalCopyFailed = 'لم يسمح الجهاز بالنسخ. حاول مرة أخرى.';
  static const evalStep2 = '2. الصق رد Claude';
  static const evalPasteHint = 'الصق هنا كتلة الكود من رد Claude';
  static const evalPasteFromClipboard = 'الصق من الحافظة';
  static const evalSave = 'احفظ التقييم';
  static const evalProblems = 'لم أستطع قبول النص:';
  static const evalUnknownIds = 'بعض النتائج لعناصر غير منتظرة، فتجاهلتها:';
  static String evalSaved(int n, int cards) =>
      'حُفظ تقييم $n${cards > 0 ? '، وأُضيفت $cards بطاقات تصحيح من أخطائك' : ''}.';
  static const evalFoundInClipboard = 'وجدتُ نتيجة تقييم في الحافظة. أستوردها؟';
  static const evalImport = 'استورد';
  static const cancel = 'إلغاء';
  static const evalHistory = 'التقييمات السابقة';
  static const evalStrengths = 'نقاط قوتك';
  static const evalTopErrors = 'أهم الأخطاء';
  static const evalSuggested = 'عبارة مقترحة';
  static const evalDimensions = 'تقدير الأبعاد';
  static String contextLabel(String t) => switch (t) {
    'task' => 'المهمة الختامية',
    'conversation' => 'محادثة',
    'placement' => 'اختبار تحديد المستوى',
    _ => 'تسجيل',
  };
  static const pasteConversation = 'الصق نص المحادثة';
  static const pasteConversationHint = 'بعد انتهاء المحادثة في Claude، انسخ نصها كاملاً والصقه هنا';
  static const saveForEvaluation = 'احفظ للتقييم';
  static const conversationQueued = 'حُفظت المحادثة، وتنتظر التقييم في «التقييمات المعلّقة».';
  static const taskQueued = 'تنتظر مهمتك التقييم في «التقييمات المعلّقة».';

  // ─── لوحة التقدم ───
  static const progressEmpty =
      'تقييم مستوى كلامك يظهر هنا بعد أول تسجيل صوتي لك في خطوة «ردّد بعد المتحدث» أو «أجب بصوتك».';
  static const yourLevel = 'مستواك الآن';
  static String inStage(String code, int pct) => 'في المستوى ${level(code)}: $pct٪';
  static String confidenceLabel(String c) => 'الثقة: $c';
  static const lowConfidenceHint = 'الثقة منخفضة لقلة التسجيلات في آخر أسبوعين؛ تزيد مع كل جلسة.';
  static String weakestHint(String d) => 'أضعف بُعد: $d. التركيز عليه يرفع مستواك أكثر من غيره.';
  static const levelPending = 'يكتمل المستوى الكلي حين تتوفر الأبعاد الستة. ينقصك:';
  static const levelPendingHow =
      'النطق يأتي من المحاكاة، والطلاقة والدقة والثروة والتفاعل والتماسك من تقييم المهمة الختامية أو المحادثة في «التقييمات المعلّقة».';
  static const dimensionsNow = 'الأبعاد الستة';
  static const radarLegend = 'المساحة الملوّنة: الآن. الخط الرمادي: أول يوم.';
  static const levelOverTime = 'المستوى عبر الأيام';
  static const needsReview = 'بحاجة لمراجعة: اختلف التقييم الآلي عن المؤشرات';
  static const beforeAfter = 'قبل وبعد';
  static const beforeAfterHint = 'استمع إلى أول تسجيل لك ثم إلى آخر تسجيل.';
  static const beforeAfterWaiting = 'يظهر هنا حين يكون لديك تسجيلان من المهمة الختامية أو تمرين 4/3/2.';
  static String recordingOn(String label, DateTime d) => '$label · ${d.year}/${d.month}/${d.day}';
  static const before = 'أول تسجيل';
  static const after = 'آخر تسجيل';
  static const play = 'تشغيل';
  static const stop = 'إيقاف';

  // ─── اختبار تحديد المستوى ───
  static const placementTitle = 'اختبار تحديد المستوى';
  static const placementIntro =
      'ثلاث خطوات في نحو 15 دقيقة: هدفك، ثم اختبار مفردات سريع، ثم ثلاث مهام كلام قصيرة تُحفظ كتسجيل بداية تقارن به تقدمك لاحقاً.';
  static const placementGoal = 'لماذا تتعلم الإنجليزية؟';
  static const placementGoalHint = 'مثلاً: أتحدث بثقة في العمل';
  static const placementDaily = 'كم دقيقة تستطيع يومياً؟';
  static const placementStart = 'ابدأ';
  static const vocabTitle = 'هل تعرف معنى هذه الكلمة؟';
  static const iKnow = 'أعرفها';
  static const iDontKnow = 'لا أعرفها';
  static String itemOf(int i, int n) => '$i من $n';
  static const speakingTitle = 'مهام الكلام';
  static String taskOf(int i, int n) => 'المهمة $i من $n';
  static const recorded = 'سُجّلت ✓';
  static const skip = 'تخطَّ';
  static const placementResult = 'النتيجة الأولية';
  static String vocabEstimate(int n) => 'تقدير مفرداتك: نحو $n كلمة';
  static String startStage(String s) => 'المستوى المقترح للبداية: ${level(s)}';
  static const unreliable = 'قلتَ «أعرفها» لكثير من الكلمات المخترعة، فالتقدير غير موثوق. أعد الاختبار لاحقاً بتأنٍّ.';
  static const placementNextSteps =
      'هذا تقدير أوّلي من المفردات والاستماع. ستكتمل صورة مستواك حين تقيّم مهام الكلام من «التقييمات المعلّقة»، ويظهر في «التقدم».';
  static const done = 'تم';
  static const takePlacement = 'اضغط لإجراء اختبار تحديد المستوى';
  static String placementStage(String s) => 'تقدير البداية: ${level(s)}';

  // ─── سرعة الصوت ───
  static const speechSpeed = 'سرعة الصوت';
  static const speechSpeedSubtitle = 'لكل الأصوات: النصوص والمحاكاة والأسئلة والبطاقات';
  static String speedValue(String x, int wpm) => '×$x · نحو $wpm كلمة في الدقيقة';
  static const speedStageNote = 'السرعة ×1 هي سرعة مرحلتك. «ببطء» يبقى أبطأ من اختيارك دائماً.';
  static const tryIt = 'جرّب';
  static const stageSpeed = 'سرعة المستوى';
  static const slower = 'أبطأ';
  static const faster = 'أسرع';

  // ─── المحادثة الصوتية مع Claude ───
  static const voiceHowTitle = 'تحدّث مع Claude بصوته';
  static const voiceSteps = [
    'اضغط الزر أعلاه: تُنسخ تعليمات الموقف ويُفتح Claude.',
    'في محادثة جديدة الصق التعليمات وأرسلها، وسيرد بكلمة Ready.',
    'اضغط زر الصوت في المحادثة نفسها وتكلّم بالإنجليزية، فيرد عليك Claude بصوته.',
    'عند الانتهاء أغلق وضع الصوت واكتب: النص — فيكتب Claude المحادثة كاملة.',
    'انسخ كتلة الكود، وعد إلى هنا والصقها للتقييم.',
  ];

  // ─── اختيار المرحلة ───
  static const stageTitle = 'المستوى';
  static const stagePickerHint = 'اختر المستوى الذي تتعلم منه. تقدمك في كل مستوى محفوظ، ويمكنك التنقل بينها متى شئت.';
  static String stageChanged(String code) => 'انتقلت إلى المستوى ${level(code)}.';

  static String phraseOf(int i, int n) => 'العبارة $i من $n';
  static const personalSentenceHint =
      'جملة عنك تستعمل فيها العبارة (اختياري): اكتبها أو قلها بالميكروفون. تصبح بطاقتك للمراجعة.';
  static const dictate = 'قل الجملة';
  static const prevPhrase = 'العبارة السابقة';
  static const nextPhrase = 'العبارة التالية';
  static const whatYouDid = 'ما أنجزته';
  static const statLessons = 'دروس مكتملة';
  static const statDays = 'أيام تعلّم';
  static const statBest = 'أطول سلسلة';
  static const statCards = 'عبارات في المراجعة';
  static const listeningTitle = 'الاستماع';
  static String vocabLevel(String code) => 'المفردات: ${level(code)}';
  static String listeningLevel(String code) => 'الاستماع: ${level(code)}';
  static const listeningLowered = 'بدأنا من مستوى استماعك لأنه أدنى من مفرداتك: الفهم بالسمع هو أساس المحادثة.';
  static const newWords = 'كلمات جديدة في النص';
  static const comprehensionTitle = 'هل فهمت؟';
  static const comprehensionHint = 'أجب بعد أن تستمع. جرّب أولاً دون قراءة النص.';
  static String comprehensionScore(int right, int total) => '$right من $total';
  static const comprehensionRetry = 'ليست هذه. استمع مرة أخرى واختر غيرها.';
  static const arabicNoteTitle = 'تنبيه للمتعلم العربي';
  static const wordOrderTitle = 'رتّب الكلمات';
  static const wordOrderHint = 'المس الكلمات بالترتيب الصحيح. المس كلمة في المربع لإرجاعها.';
  static const wordOrderRight = 'صحيح!';
  static const wordOrderWrong = 'الترتيب غير صحيح.';
  static const tryAgain = 'حاول مرة أخرى';
  static const recycledTitle = 'وعبارات من وحدات سابقة (حاول أن تستعملها):';
  static const emptyStepSkipped = 'لا عبارات للمراجعة اليوم، فانتقلنا إلى الخطوة التالية.';
  static const reviewLoadFailed = 'تعذّر تحميل بطاقات المراجعة. تابع بـ«التالي»، وستعود المراجعة في الجلسة القادمة.';

  // المستويات
  static const testYourLevel = 'اختبر\nمستواك';
  static const testYourLevelHint = 'لا تعرف من أين تبدأ؟ اختبر مستواك أولاً، أو اختر مستوى من الدوائر.';
  static String yourLevelIs(String code) => 'نتيجة اختبارك: ${level(code)} · اضغط الدائرة لتعيد الاختبار';
  static const levelCurrent = 'تتعلّمه الآن';
  static String continueLesson(String code, int unit, int lesson, String title) =>
      'أكمل درسك · ${level(code)} · الوحدة ${unitNumber(code, unit)} · الدرس $lesson: $title';
  static String todayLesson(String code, int unit, int lesson, String title, int minutes) =>
      'درس اليوم · ${level(code)} · الوحدة ${unitNumber(code, unit)} · الدرس $lesson: $title · ${S.minutes(minutes)}';
  static const levelSuggested = 'مقترح لك';
  static const comingSoon = 'قريباً';
  static const levelUnits = 'وحدات المستوى';
  static String levelTitle(String code) => 'المستوى ${level(code)}';
  static String unitTitle(String code, int order, String topic) => 'الوحدة ${unitNumber(code, order)}: $topic';
  static String levelPart(int i) => i == 1 ? 'الجزء الأول' : 'الجزء الثاني';
  static String lessonsDone(int done, int total) => '$done من $total دروس مكتملة';

  // التثبيت
  static const installTitle = 'ثبّت التطبيق';
  static const installSubtitle = 'ليفتح كتطبيق مستقل ولا تضيع بياناتك';
  static const installWhy =
      'ثبّت «طلاقة» على الشاشة الرئيسية: يفتح كتطبيق مستقل، ويحفظ تقدّمك. على الآيفون يحذف سفاري بيانات المواقع غير المثبّتة إذا لم تُفتح أسبوعاً.';
  static const installIphone = 'على الآيفون (سفاري)';
  static const installIphoneSteps = [
    'افتح الرابط في سفاري (ليس من داخل واتساب أو تطبيق آخر).',
    'اضغط زر المشاركة (المربع والسهم للأعلى) أسفل الشاشة.',
    'اختر «إضافة إلى الشاشة الرئيسية»، ثم «إضافة».',
    'افتح «طلاقة» من الأيقونة الجديدة دائماً، لا من سفاري.',
  ];
  static const installWindows = 'على اللابتوب (Edge أو Chrome)';
  static const installWindowsSteps = [
    'افتح الرابط في Edge أو Chrome.',
    'في Edge: القائمة ⋯ ثم «التطبيقات» ثم «تثبيت هذا الموقع كتطبيق». في Chrome: أيقونة التثبيت في آخر شريط العنوان.',
    'اضغط «تثبيت»، فتظهر «طلاقة» في قائمة ابدأ وعلى سطح المكتب.',
  ];
  static const installSync =
      'كل جهاز يحفظ تقدّمه وحده. للانتقال بين الآيفون واللابتوب استعمل «نسخة احتياطية» من «المزيد».';

  // النسخ الاحتياطي
  static const backupTitle = 'نسخة احتياطية';
  static const backupSubtitle = 'احفظ تقدّمك أو انقله بين الآيفون واللابتوب';
  static const backupIntro =
      'يُحفظ تقدّمك كله في ملف واحد: الجلسات والبطاقات والتقييمات ونصوص تسجيلاتك (دون الصوت المسجَّل).';
  static const backupNever = 'لم تحفظ نسخة بعد.';
  static String backupLast(String when) => 'آخر نسخة: $when';
  static const backupSave = 'حفظ نسخة احتياطية';
  static const restoreFromFile = 'استعادة من ملف';
  static const backupSaved = 'حُفظت النسخة.';
  static const backupFailed = 'تعذّر حفظ النسخة.';
  static const backupNotValid = 'تعذّرت قراءة الملف.';
  static const restoreConfirmTitle = 'استبدال بيانات هذا الجهاز؟';
  static String restoreConfirmBody(String when, int sessions, int cards) =>
      'النسخة من $when. فيها: $sessions جلسة مكتملة، و$cards بطاقة مراجعة.\n\nستحل محل كل بيانات هذا الجهاز، ولا يمكن التراجع. إن كان على هذا الجهاز تقدّم لم تنقله بعد فاحفظ نسخة منه أولاً.';
  static const restoreConfirm = 'استبدال';
  static const restoreFailed = 'تعذّرت الاستعادة، ولم يتغير شيء.';
  static const restoreReopen = 'اكتملت الاستعادة. أغلق التطبيق وافتحه من جديد.';
  static const backupHowTitle = 'للانتقال بين الآيفون واللابتوب:';
  static const backupHowSteps = [
    'على الجهاز الذي تعلّمت عليه آخر مرة: «حفظ نسخة احتياطية». على الآيفون اختر «حفظ في الملفات» أو أرسلها لنفسك بواتساب أو تيليجرام.',
    'على الجهاز الآخر: «استعادة من ملف» واختر الملف نفسه.',
    'تعلّم على جهاز واحد في كل مرة، وانقل النسخة كلما بدّلت الجهاز.',
  ];

  // التذكير اليومي
  static const reminderTitle = 'تذكير يومي';
  static const reminderSubtitle = 'موعد ثابت للجلسة في تقويم جهازك';
  static const reminderIntro =
      'يُضاف موعد يومي متكرر إلى تقويم جهازك، فيرن تنبيه في الوقت الذي تختاره حتى لو كان التطبيق مغلقاً.';
  static String reminderCurrent(String t) => 'أضفت تذكيراً للساعة $t.';
  static String reminderAt(String t) => 'الوقت: $t';
  static const reminderAdd = 'أضف إلى التقويم';
  static const reminderFailed = 'تعذّر فتح التقويم.';
  static const reminderSteps = [
    'على الآيفون يفتح سفاري الموعد: اضغط «إضافة الكل» أو «إضافة إلى التقويم».',
    'على اللابتوب يُنزَّل ملف: افتحه فيُضاف إلى تقويم ويندوز أو Outlook.',
    'لتغيير الوقت: احذف الموعد القديم «طلاقة: جلسة الإنجليزية» من التقويم، ثم أضف الجديد من هنا.',
  ];

  // حزم الصوت
  static const audioPacks = 'صوت المراحل';
  static const audioPacksSubtitle = 'تنزيل صوت كل مرحلة ليعمل دون إنترنت';
  static const audioPacksHint =
      'صوت كل مرحلة يُنزَّل مرة واحدة ثم يعمل دون إنترنت. قبل تنزيله تُقرأ الجمل بصوت الجهاز.';
  static String packSize(int bytes) => '${(bytes / 1048576).round()} ميغابايت';
  static const packInstalled = 'منزَّل';
  static const packOutdated = 'يوجد تحديث';
  static const packMissing = 'غير منزَّل';
  static const packDownload = 'تنزيل';
  static const packUpdate = 'تحديث';
  static const packRemove = 'حذف';
  static const packCancel = 'إلغاء';
  static const packLater = 'لاحقاً';
  static String packAskTitle(String code) => 'صوت المستوى ${level(code)}';
  static String packAskBody(int bytes) =>
      'صوت هذا المستوى غير منزَّل بعد (${packSize(bytes)}). نزّله الآن ليعمل الصوت الطبيعي دون إنترنت؟';
  static String packProgress(int got, int? total) =>
      total == null ? 'جارٍ التنزيل: ${packSize(got)}' : 'جارٍ التنزيل: ${packSize(got)} من ${packSize(total)}';
  static const packExtracting = 'جارٍ التجهيز…';
  static const packDone = 'اكتمل تنزيل الصوت.';
  static const packFailed = 'تعذّر التنزيل. تأكد من الاتصال وحاول مرة أخرى.';
  static const packRemoved = 'حُذف صوت المستوى.';
  static String startAtStage(String code) => 'ابدأ من المستوى ${level(code)}';
  static const stageUnitsNote = 'الوحدة الأولى من كل مرحلة جاهزة الآن، وتُضاف الوحدات الباقية تباعاً.';
  // حسابات الأسرة
  static const whoIsLearning = 'من يتعلّم الآن؟';
  static const addProfile = 'إضافة حساب';
  static const editProfile = 'تعديل الحساب';
  static const switchProfile = 'تبديل الحساب';
  static const profileName = 'الاسم';
  static const profileAvatar = 'اختر رمزاً';
  static const profileIsParent = 'حساب أحد الوالدين';
  static const profileIsParentHint = 'يتعلّم مثل غيره، ويفتح لوحة متابعة الأبناء برمز.';
  static const profileHide = 'إخفاء الحساب';
  static const profileHideHint = 'يبقى سجله محفوظاً، ولا يظهر في الاختيار.';
  static const profileHidden = 'أُخفي الحساب.';
  static const save = 'حفظ';
  static const edit = 'تعديل';
  static const parentBadge = 'أحد الوالدين';
  static String learningAs(String name) => 'يتعلّم الآن: $name';

  // وقت التدريب والأنشطة
  static const trainingTime = 'وقت التدريب';
  static const today = 'اليوم';
  static const thisWeek = 'آخر 7 أيام';
  static const activitiesDone = 'الأنشطة التي أنجزتها';
  static const activitiesOf = 'الأنشطة المنجزة';
  static const cardsReviewedLabel = 'مراجعة بطاقات';
  static const comprehensionLabel = 'أسئلة الفهم';
  static String comprehensionCorrect(int c, int t) => '$c من $t صحيحة';
  static const noActivityYet = 'لم يبدأ التدريب بعد.';
  static const weekdaysShort = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];

  // لوحة الوالدين
  static const parentDashboard = 'لوحة الوالدين';
  static const parentDashboardSubtitle = 'وقت التدريب والإنجاز والمهارات لكل فرد';
  static const enterPin = 'أدخل رمز الوالدين';
  static const createPin = 'اختر رمزاً من 4 أرقام للوالدين';
  static const confirmPin = 'أعد إدخال الرمز';
  static const pinMismatch = 'الرمزان غير متطابقين.';
  static const pinWrong = 'الرمز غير صحيح.';
  static const changePin = 'تغيير رمز الوالدين';
  static const pinChanged = 'تغيّر الرمز.';
  static String pinStep(int n) => 'الخطوة $n من 2';
  static const pinNext = 'التالي';
  static const pinOpen = 'دخول';
  static const pinShow = 'إظهار الرمز';
  static const pinHide = 'إخفاء الرمز';
  static const levelNow = 'المستوى';
  static const lessonsDoneLabel = 'دروس مكتملة';
  static const streakLabel = 'أيام متتالية';
  static const skillsLabel = 'المهارات';
  static const skillsNotYet = 'تظهر بعد أول تسجيلات وتقييمات.';
  static const neverActive = 'لم يبدأ بعد';
  static String lastActiveDays(int d) => switch (d) {
    0 => 'تدرّب اليوم',
    1 => 'آخر تدريب أمس',
    2 => 'آخر تدريب قبل يومين',
    _ => 'آخر تدريب قبل $d أيام',
  };
  static String inactiveAlert(String name, int d) => '$name لم يتدرّب منذ $d أيام.';
  static const otherDevice = 'على جهاز آخر';
  static const membersOnThisDevice = 'أفراد الأسرة';

  // المزامنة عبر GitHub
  static const syncTitle = 'مزامنة الأسرة عبر GitHub';
  static const syncSubtitle = 'لمتابعة أبناء يتعلّمون على أجهزة أخرى';
  static const syncRepo = 'المستودع الخاص (owner/name)';
  static const syncToken = 'رمز الوصول (fine-grained token)';
  static const syncTokenHint = 'يُحفظ على هذا الجهاز فقط، ولا يدخل في النسخة الاحتياطية.';
  static const syncNow = 'زامن الآن';
  static const syncSaved = 'حُفظت إعدادات المزامنة.';
  static const syncOff = 'المزامنة غير مفعّلة على هذا الجهاز.';
  static String syncLast(String when) => 'آخر مزامنة: $when';
  static String syncDone(int up, int down) => 'رُفع $up حدثاً، ووصل $down حدثاً جديداً.';
  static String syncFailed(String why) => 'تعذّرت المزامنة: $why';
  static const syncRemove = 'إيقاف المزامنة على هذا الجهاز';
  static const syncHelp =
      'أنشئ مستودعاً خاصاً على GitHub، ثم رمز وصول محدوداً بهذا المستودع وحده بصلاحية Contents: Read and write. أدخلهما هنا في كل جهاز من أجهزة الأسرة.';

  // العمر وشاشة الأطفال
  static const profileAge = 'العمر';
  static String ageGroup(String g) => switch (g) {
    'little' => 'من 2 إلى 5 سنوات',
    'young' => 'من 6 إلى 8 سنوات',
    'older' => 'من 9 إلى 12 سنة',
    _ => '13 فأكثر',
  };
  static String ageGroupHint(String g) => switch (g) {
    'little' => 'صور كبيرة وصوت، بلا قراءة ولا درجات. الأفضل أن يجلس معه أحد الكبار.',
    'young' => 'ألعاب كلمات قصيرة بالصور: استماع وقراءة ونطق.',
    'older' => 'ألعاب كلمات وجمل وتركيب حروف، مع درس اليوم من المستوى المناسب.',
    _ => 'الشاشة الكاملة: المستويات والدروس والمراجعة.',
  };
  static const kidsRoundsLabel = 'ألعاب الكلمات';
  static const kidsPack = 'ألعاب الأطفال';
  static const kidsPackAsk = 'صوت ألعاب الأطفال';
  static String kidsPackBody(int bytes) =>
      'صوت الألعاب غير منزَّل بعد (${packSize(bytes)}). تنزيله الآن يجعله يعمل بالصوت الطبيعي دون إنترنت.';
  static String kidsHello(String name) => 'أهلاً $name';
  static String kidsStars(int n) => 'عدد النجوم: $n';
  static const kidsParents = 'للوالدين';
  static const kidsHoldToExit = 'للخروج: ضغطة طويلة';
  static const kidsLesson = 'درس اليوم';
  static const kidsLessonHint = 'نتوقف متى نشاء ونكمل لاحقاً';
  static const kidsReview = 'مراجعتي';
  static const kidsProgress = 'تقدّمي';
  static const kidsGames = 'ألعاب الكلمات';
  static String kidsActivity(String a) => switch (a) {
    'look' => 'صور وكلمات',
    'listen' => 'أسمع وأختار',
    'read' => 'أقرأ وأختار',
    'spell' => 'أركّب الكلمة',
    _ => 'أقول وأسمع صوتي',
  };
  static const kidsHearAgain = 'أسمع مرة ثانية';
  static const kidsNext = 'التالي';
  static const kidsPickHeard = 'أين الصورة التي سمعتها؟';
  static const kidsPickRead = 'أين صورة هذه الكلمة؟';
  static const kidsSpellAsk = 'ما حروف هذه الكلمة؟';
  static const kidsRecord = 'أقولها الآن';
  static const kidsStop = 'انتهيت';
  static const kidsMyVoice = 'صوتي';
  static const kidsNotSaved = 'الصوت لا يُحفظ ولا يُرسل.';
  static const kidsMicFailed = 'الميكروفون لا يعمل الآن. نقولها بصوت عالٍ ثم نكمل.';
  static const kidsRoundDone = 'أحسنت!';
  static const kidsStarWon = 'نجمة جديدة';
  static const kidsAlmost = 'جولة أخرى وتأتي النجمة';
  static const kidsPlayAgain = 'جولة أخرى';
  static const kidsBack = 'رجوع';

  // كلمة مرور الحساب
  static const password = 'كلمة المرور';
  static const passwordOptional = 'كلمة المرور (اختيارية)';
  static const passwordRepeat = 'كلمة المرور مرة ثانية';
  static String passwordOf(String name) => 'حساب $name';
  static String passwordNewFor(String name) => 'كلمة مرور لحساب $name';
  static String passwordNewHint(int min) => 'حروف أو أرقام، $min على الأقل.';
  static String passwordShort(int min) => 'كلمة المرور قصيرة. أقل طول هو $min.';
  static const passwordMismatch = 'الكلمتان غير متطابقتين.';
  static const passwordWrong = 'كلمة المرور غير صحيحة.';
  static const passwordForgot = 'نسيت كلمة المرور؟';
  static const passwordNoPin = 'لا يوجد رمز للوالدين على هذا الجهاز. تُعاد كلمة المرور من لوحة الوالدين.';
  static const passwordReset = 'كلمة مرور جديدة';
  static const passwordRemove = 'إلغاء كلمة المرور';
  static const passwordChange = 'تغيير كلمة المرور';
  static const passwordSet = 'وضع كلمة مرور للحساب';
  static const passwordSaved = 'حُفظت كلمة المرور.';
  static const passwordShow = 'إظهار كلمة المرور';
  static const passwordHide = 'إخفاء كلمة المرور';
  static const pinByParentOnly = 'رمز الوالدين يضعه أحد الوالدين من حسابه أولاً.';

  // العودة إلى درس سابق
  static const previousLesson = 'الدرس السابق';
  static String reviewPrevious(String title) => 'راجع الدرس السابق: $title';
  static const lessonsHint = 'اضغط أي درس مكتمل لتعود إليه. درسك الحالي يبقى مكانه.';
  static const lessonLocked = 'يُفتح بعد إكمال الدرس الذي قبله';
  static const reviewFromStart = 'راجع الدرس من أوله';
  static const reviewPickStep = 'أو اختر تدريباً منه';
  static const finishReview = 'أنهِ المراجعة';
  static String reviewDone(String title) => 'راجعت درس «$title». درسك الحالي ينتظرك حيث توقفت.';
  static const backToLesson = 'عودة';

  // شرح كل تدريب
  static const guideGoal = 'الهدف';
  static const guideSteps = 'المطلوب منك';
  static const guideHide = 'إخفاء الشرح';
  static const guideShow = 'كيف أتدرّب؟';
  static String kidsHow(String a) => switch (a) {
    'look' => 'أنظر إلى الصورة، وأسمع الكلمة، ثم أقولها.',
    'listen' => 'أسمع الكلمة، ثم ألمس صورتها.',
    'read' => 'أقرأ الكلمة، ثم ألمس صورتها.',
    'spell' => 'أسمع الكلمة، ثم ألمس حروفها بالترتيب.',
    _ => 'أسمع الكلمة، وأقولها، ثم أسمع صوتي.',
  };
  static String kidsWhy(String a) => switch (a) {
    'look' => 'لأتعلم كلمات جديدة',
    'listen' => 'لأفهم الكلمة حين أسمعها',
    'read' => 'لأقرأ الكلمة وحدي',
    'spell' => 'لأكتب الكلمة صحيحة',
    _ => 'لأنطق الكلمة بوضوح',
  };
}
