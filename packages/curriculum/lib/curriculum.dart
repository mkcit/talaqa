/// محتوى المنهج: القواعد، والمدقّق، والنماذج المكتوبة بأنواع صارمة.
///
/// المحتوى يُفحص أولاً بـ [validateUnit] و[validateStage]، ثم يُحوَّل إلى
/// نماذج بـ [Unit.fromJson] و[Stage.fromJson]. النماذج تفترض أن الفحص نجح.
library;

export 'src/models.dart';
export 'src/rules.dart';
export 'src/step_type.dart';
export 'src/text_match.dart';
export 'src/validator.dart';
