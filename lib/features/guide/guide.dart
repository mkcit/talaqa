import 'package:curriculum/curriculum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/database.dart';
import '../../core/providers.dart';
import '../../core/ui/strings.dart';

/// شرح تدريب واحد: لماذا يفعله المتعلم، وماذا يفعل بالترتيب.
/// أسماء الأزرار في الخطوات مأخوذة من [S] نفسها، فلا يختلف الشرح عن الشاشة.
typedef Guide = ({String goal, List<String> steps});

/// شرح خطوة الدرس. switch بلا حالة افتراضية: نوع تدريب جديد لا يُبنى التطبيق إلا بشرح له.
Guide guideFor(LessonStep step, Unit unit) => switch (step.type) {
  StepType.srsWarmup => reviewGuide,
  StepType.comprehensibleInput => (
    goal: 'أن تفهم الإنجليزية من سماعها، كما ستسمعها في موقف حقيقي.',
    steps: [
      'اضغط «${S.hideTranscript}» ثم «${S.listenAll}». التقط الفكرة العامة، ولا تتوقف عند كل كلمة.',
      if (unit.inputTexts.any((t) => t.id == step.ref && t.questions.isNotEmpty))
        'أجب عن أسئلة «${S.comprehensionTitle}» مما سمعته.',
      'اضغط «${S.showTranscript}» واستمع مرة ثانية وأنت تقرأ. العبارات الملوّنة هي عبارات هذا الدرس.',
      'في آخر الصفحة اضغط أي عبارة لترى معناها، وأضفها إلى بطاقاتك إن أردت.',
    ],
  ),
  StepType.noticing => (
    goal: 'أن تحفظ عبارات كاملة جاهزة للكلام، بدل أن تترجم كلمة بعد كلمة.',
    steps: [
      'استمع إلى العبارة، واقرأ معناها ومثالها.',
      'قلها بصوت عالٍ مرتين أو ثلاثاً.',
      'اكتب جملة عنك فيها هذه العبارة، أو قلها بالميكروفون. هذه الخطوة اختيارية، لكنها أفضل ما يثبّت العبارة.',
      'اضغط «${S.nextPhrase}» حتى تنهي العبارات كلها. ستعود إليك في المراجعة بعد أيام.',
    ],
  ),
  StepType.grammar => (
    goal: 'أن تفهم القاعدة التي بُنيت عليها عبارات الدرس، فتركّب بها جملاً من عندك.',
    steps: [
      'اقرأ صيغة القاعدة ثم شرحها.',
      'استمع إلى الأمثلة وقلها بصوت عالٍ.',
      if (unit.noteAr != null) 'اقرأ «${S.arabicNoteTitle}»: فيه خطأ شائع عند من لغته العربية.',
      'في «${S.wordOrderTitle}» كوّن الجملة: المس الكلمات بالترتيب الصحيح.',
    ],
  ),
  StepType.shadowing => (
    goal: 'أن يصير نطقك أوضح، وأن تتكلم بإيقاع المتحدث وسرعته.',
    steps: [
      'اضغط «${S.listen}» عند الجملة الأولى. إن كانت سريعة عليك فاضغط «${S.listenSlow}».',
      'أعد تشغيلها وقلها مع الصوت في الوقت نفسه.',
      'اضغط «${S.record}» وقل الجملة وحدك، ثم أوقف التسجيل.',
      'انظر إلى ألوان الكلمات: تبيّن لك ما سُمع واضحاً وما لم يُسمع. اضغط «${S.repeat}» لتحسّنها، ثم انتقل إلى الجملة التالية.',
    ],
  ),
  StepType.guidedProduction => (
    goal: 'أن تجيب بجمل من عندك وبسرعة، دون أن تحضّر الجواب.',
    steps: [
      'اضغط «${S.askAndAnswer}»: تسمع السؤال، ثم يبدأ التسجيل وحده.',
      'أجب بصوت عالٍ بجملة أو جملتين، واستعمل عبارات الدرس.',
      'أوقف التسجيل، واقرأ ما سمعه التطبيق منك.',
      'اضغط «${S.repeat}» وأجب إجابة أطول أو أسرع، ثم انتقل إلى السؤال التالي.',
    ],
  ),
  StepType.freeConversation => (
    goal: 'أن تستعمل ما تعلّمته في حوار حقيقي لا تعرف فيه ما سيقوله الطرف الآخر.',
    steps: [
      'اقرأ الموقف وهدفك فيه، والعبارات المكتوبة تحته.',
      'اضغط «${S.copyPartner}»، ثم اتبع الخطوات المكتوبة تحت الزر لتتحدث معه بالصوت.',
      'حاول أن تستعمل ثلاثاً من العبارات على الأقل. لا توقفك الأخطاء: أكمل الكلام.',
      'بعد المحادثة الصق نصها هنا واضغط «${S.saveForEvaluation}».',
    ],
  ),
  StepType.fluency432 => (
    goal: 'أن تتكلم بلا توقف: تقول الكلام نفسه ثلاث مرات، وفي كل مرة بوقت أقصر.',
    steps: [
      'اقرأ الموضوع وفكّر فيه نصف دقيقة، دون أن تكتب ما ستقوله.',
      'في المحاولة الأولى اضغط «${S.record}» وتكلّم حتى 4 دقائق.',
      'قل الكلام نفسه في 3 دقائق، ثم في دقيقتين.',
      'قارن عدد الكلمات في الدقيقة بين المحاولات: كلما زاد، زادت طلاقتك.',
    ],
  ),
  StepType.finalTask => (
    goal: 'أن تعرف هل تستطيع استعمال ما تعلّمته في الوحدة كلها وحدك.',
    steps: [
      'اقرأ المهمة، ثم اقرأ «${S.rubricTitle}» لتعرف المطلوب.',
      'رتّب أفكارك دقيقة، دون أن تكتب الكلام كاملاً.',
      'اضغط «${S.finalTaskRecord}» وتكلّم، ثم أوقف التسجيل. يمكنك أن تعيد المحاولة.',
      'بعد الدرس افتح «${S.pendingEvaluations}» في الرئيسية لتحصل على تقييم مهمتك.',
    ],
  ),
  StepType.reflection => (
    goal: 'أن تعرف ما نفعك اليوم وما ينقصك.',
    steps: [
      'اكتب شيئاً واحداً نجح معك.',
      'اكتب بالعربية عبارة احتجت إليها ولم تعرفها.',
      'اختر شعورك من 1 (متعب) إلى 5 (ممتاز).',
    ],
  ),
};

const Guide reviewGuide = (
  goal: 'أن تثبّت العبارات قبل أن تنساها، فتجدها حاضرة حين تتكلم.',
  steps: [
    'اقرأ البطاقة، وحاول أن تتذكر الجواب قبل أن تراه.',
    'قله بصوت عالٍ. إن ظهر زر «${S.sayIt}» فاضغطه ليسمعك التطبيق.',
    'اضغط «${S.showAnswer}» وقارنه بما قلت.',
    'اختر كيف كان تذكّرك. ما تتذكره بسهولة يعود بعد مدة أطول، وما تنساه يعود قريباً.',
  ],
);

const Guide placementVocabGuide = (
  goal: 'أن نقدّر كم كلمة تعرف، لنقترح لك مستوى مناسباً.',
  steps: [
    'اقرأ الكلمة وحدها.',
    'اضغط «${S.iKnow}» إن كنت تعرف معناها فعلاً، وإلا فاضغط «${S.iDontKnow}».',
    'لا تخمّن: بعض الكلمات مخترعة لا معنى لها، والتخمين يُخصم من النتيجة.',
  ],
);

const Guide placementListeningGuide = (
  goal: 'أن نعرف ما تفهمه بالسمع، لأنه أساس المحادثة.',
  steps: [
    'اضغط «${S.listenAll}». يمكنك أن تستمع مرتين.',
    'اختر جواباً لكل سؤال، ثم اضغط «${S.next}».',
    'لن ترى الجواب الصحيح: هذا اختبار لا درس. ينتهي هذا الجزء حين يصعب عليك النص.',
  ],
);

const Guide placementSpeakingGuide = (
  goal: 'أن نحفظ كلامك اليوم، لتقارن به تقدّمك لاحقاً.',
  steps: [
    'اقرأ المهمة وفكّر فيها قليلاً.',
    'اضغط «${S.record}» وتكلّم دقيقة أو أكثر، ثم أوقف التسجيل. لا بأس بالأخطاء.',
    'اضغط «${S.next}»، أو «${S.skip}» إن لم تستطع الكلام الآن.',
  ],
);

/// التدريبات التي أخفى المتعلم شرحها. الشرح ظاهر دائماً حتى يخفيه بنفسه.
class GuidePrefs extends ValueNotifier<Set<String>> {
  GuidePrefs([super.hidden = const {}, this._save]);
  final Future<void> Function(String)? _save;

  Future<void> toggle(String id) async {
    value = value.contains(id) ? ({...value}..remove(id)) : {...value, id};
    await _save?.call(value.join(','));
  }
}

final guidePrefsProvider = FutureProvider<GuidePrefs>((ref) async {
  final db = ref.watch(databaseProvider);
  final key = learnerKey('hiddenGuides', await ref.watch(learnerIdProvider.future));
  final row = await (db.select(db.appSettings)..where((s) => s.key.equals(key))).getSingleOrNull();
  return GuidePrefs(
    {...?row?.value.split(',').where((x) => x.isNotEmpty)},
    (v) => db.into(db.appSettings).insertOnConflictUpdate(AppSettingsCompanion.insert(key: key, value: v)),
  );
});

/// بطاقة الشرح أعلى كل تدريب: الهدف ظاهر دائماً، والخطوات تُخفى بعد أن يعتادها المتعلم.
class GuideCard extends StatefulWidget {
  const GuideCard({super.key, required this.id, required this.guide, this.prefs});
  final String id;
  final Guide guide;
  final GuidePrefs? prefs;

  @override
  State<GuideCard> createState() => _GuideCardState();
}

class _GuideCardState extends State<GuideCard> {
  /// بلا إعدادات محفوظة (الاختبارات، أو قبل تحميلها) يبقى الاختيار في الشاشة فقط.
  late final _local = GuidePrefs();

  @override
  void dispose() {
    _local.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final prefs = widget.prefs ?? _local;
    return ValueListenableBuilder(
      valueListenable: prefs,
      builder: (context, hidden, _) {
        final open = !hidden.contains(widget.id);
        return Card(
          color: c.secondaryContainer,
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: c.onSecondaryContainer, fontSize: 16, height: 1.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      Icon(Icons.flag_rounded, color: c.onSecondaryContainer),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              const TextSpan(
                                text: '${S.guideGoal}: ',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              TextSpan(text: widget.guide.goal),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (open) ...[
                    const Text(S.guideSteps, style: TextStyle(fontWeight: FontWeight.w700)),
                    for (final (i, s) in widget.guide.steps.indexed)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10,
                        children: [
                          SizedBox(
                            width: 24,
                            child: Text(
                              '${i + 1}.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Expanded(child: Text(s)),
                        ],
                      ),
                  ],
                  TextButton.icon(
                    onPressed: () => prefs.toggle(widget.id),
                    icon: Icon(open ? Icons.expand_less_rounded : Icons.help_outline_rounded),
                    label: Text(open ? S.guideHide : S.guideShow),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
