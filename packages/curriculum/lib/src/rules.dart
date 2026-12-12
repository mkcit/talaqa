/// قواعد بنية المحتوى من `assets/config/content.rules.json`.
class ContentRules {
  const ContentRules({
    required this.schemaVersion,
    required this.chunksPerUnitMin,
    required this.chunksPerUnitMax,
    required this.patternsPerUnit,
    required this.inputTextsPerUnit,
    required this.scenariosPerUnit,
    required this.lessonsPerUnit,
    required this.lessonMinutes,
    required this.chunksPerNoticing,
    required this.unitsPerStage,
    required this.canDosPerStageMin,
    required this.canDosPerStageMax,
    required this.rubricScores,
    required this.stageCodes,
    required this.cefrLevels,
    required this.chunkFunctions,
  });

  final int schemaVersion;
  final int chunksPerUnitMin;
  final int chunksPerUnitMax;
  final int patternsPerUnit;
  final int inputTextsPerUnit;
  final int scenariosPerUnit;
  final int lessonsPerUnit;
  final int lessonMinutes;
  final int chunksPerNoticing;
  final int unitsPerStage;
  final int canDosPerStageMin;
  final int canDosPerStageMax;
  final List<int> rubricScores;
  final Set<String> stageCodes;
  final Set<String> cefrLevels;
  final Set<String> chunkFunctions;

  factory ContentRules.fromJson(Map<String, dynamic> j) {
    int i(String k) {
      final v = j[k];
      if (v is int) return v;
      throw FormatException('قواعد المحتوى: "$k" يجب أن يكون عدداً صحيحاً');
    }

    ({int min, int max}) range(String k) {
      final v = j[k];
      if (v is Map && v['min'] is int && v['max'] is int) {
        return (min: v['min'] as int, max: v['max'] as int);
      }
      throw FormatException('قواعد المحتوى: "$k" يجب أن يحوي min و max');
    }

    List<T> list<T>(String k) {
      final v = j[k];
      if (v is List && v.every((e) => e is T)) return v.cast<T>();
      throw FormatException('قواعد المحتوى: "$k" قائمة غير صالحة');
    }

    final chunks = range('chunksPerUnit');
    final canDos = range('canDosPerStage');
    return ContentRules(
      schemaVersion: i('schemaVersion'),
      chunksPerUnitMin: chunks.min,
      chunksPerUnitMax: chunks.max,
      patternsPerUnit: i('patternsPerUnit'),
      inputTextsPerUnit: i('inputTextsPerUnit'),
      scenariosPerUnit: i('scenariosPerUnit'),
      lessonsPerUnit: i('lessonsPerUnit'),
      lessonMinutes: i('lessonMinutes'),
      chunksPerNoticing: i('chunksPerNoticing'),
      unitsPerStage: i('unitsPerStage'),
      canDosPerStageMin: canDos.min,
      canDosPerStageMax: canDos.max,
      rubricScores: list<int>('rubricScores'),
      stageCodes: list<String>('stageCodes').toSet(),
      cefrLevels: list<String>('cefrLevels').toSet(),
      chunkFunctions: list<String>('chunkFunctions').toSet(),
    );
  }
}
