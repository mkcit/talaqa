# طلاقة — كورس المحادثة الإنجليزية من A1 إلى B2

تطبيق Flutter واحد لكل الأنظمة من الكود نفسه. هذه نسخة **المرحلة 0: الأساس**.

| النظام | الحالة | أين يُبنى |
| --- | --- | --- |
| ويندوز | جاهز | على حاسوبك |
| أندرويد | جاهز | على حاسوبك |
| المتصفح، ومنه الآيفون | جاهز ومنشور | على حاسوبك، أو أي جهاز |
| iOS أصلي | الكود جاهز | يحتاج جهاز ماك (قيد من آبل) |
| ماك ولينكس | الكود جاهز | على ماك أو لينكس |

## المتطلبات على حاسوبك

| الأداة | لماذا | ملاحظة |
| --- | --- | --- |
| Flutter 3.50 أو أحدث | المشروع يستخدم Dart 3.14 وحزمة `material_ui` | إن كانت نسختك أقدم: `flutter upgrade` |
| متصفح Chrome أو Edge | تشغيل نسخة الويب محلياً: `flutter run -d chrome` | موجود غالباً |
| Android Studio مع Android SDK | بناء ملف APK للهاتف | يكفي SDK وأدواته |
| Visual Studio 2022 أو أحدث مع "Desktop development with C++" | بناء تطبيق ويندوز | ليس VS Code |
| Inno Setup 6 (اختياري) | صنع ملف تثبيت لويندوز | مجاني من jrsoftware.org |

تحقق بـ `flutter doctor`: يجب أن يظهر ✓ أمام Android toolchain و Visual Studio.

## التحقق من المرحلة 0 بأمر واحد

من مجلد المشروع في PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File tool\verify.ps1
```

يشغّل: اختبارات محرك القياس مع نسبة التغطية (يفشل تحت 90%)، واختبارات المحتوى، وتحليل الكود، واختبارات الواجهة. ولتشغيل الاختبار على الجهاز الحقيقي أيضاً:

```powershell
powershell -ExecutionPolicy Bypass -File tool\verify.ps1 -Device windows
```

## التشغيل

```powershell
flutter run -d windows          # على الحاسوب
flutter devices                 # لمعرفة معرّف الهاتف الموصول بـ USB
flutter run -d <معرّف الهاتف>   # على الهاتف
```

داخل التطبيق: **المزيد ← فحص النظام**. يجب أن تكون الأقسام الخمسة "سليم"، وأن يطابق محرك القياس أرقام المثال المحسوب (2.77، 2.75، 2.67، 2.73، 2.81، 2.66، 2.67).

## البناء والتثبيت

**الهاتف:**

```powershell
flutter build apk --release
```

الملف: `build\app\outputs\flutter-apk\app-release.apk`. انقله إلى الهاتف وثبّته (اسمح بالتثبيت من مصادر غير معروفة).

**المتصفح والآيفون:**

```powershell
powershell -ExecutionPolicy Bypass -File tool\build_web.ps1
```

الناتج في `build\web`. ارفعه إلى أي استضافة ملفات ثابتة (مثل GitHub Pages)، وافتحه على الآيفون من Safari، ثم «مشاركة ← إضافة إلى الشاشة الرئيسية» ليظهر كتطبيق.

**iOS أصلي (لاحقاً):** على جهاز ماك فيه Xcode: `flutter build ios --release`. آبل لا تسمح ببنائه على ويندوز.

**الحاسوب:**

```powershell
flutter build windows --release
iscc installer\windows\talaqa.iss
```

الملف: `build\installer\talaqa-setup-0.1.0.exe`. يثبّت دون صلاحيات المدير، وبياناتك في مجلد منفصل فلا يمسّها التحديث.

## هيكل المشروع

```
talaqa/
├─ assets/
│  ├─ config/assessment.config.json   كل العتبات والأوزان والمعاملات
│  ├─ config/content.rules.json       قواعد بنية المحتوى (25–35 عبارة لكل وحدة…)
│  ├─ content/a2_1/                   ملف المرحلة + الوحدة 1 (التعارف)
│  └─ fonts/                          خط IBM Plex Sans Arabic مضمّن (رخصة OFL)
├─ packages/
│  ├─ assessment_engine/              محرك القياس: دوال نقية + اختبارات (تغطية 100%)
│  └─ curriculum/                     نماذج المحتوى ومدقّقه + اختبارات (تغطية 100%)
├─ lib/
│  ├─ core/db/                        قاعدة SQLite (drift) وسجل الأحداث
│  ├─ core/platform/                  ما يختلف بين أندرويد وويندوز
│  ├─ core/ui/                        النصوص العربية والسمة والنص الإنجليزي المعزول
│  ├─ core/providers.dart             تحميل الإعدادات والمحتوى والقاعدة
│  └─ features/                       الشاشات: shell، home، more، system_check
├─ test/                              اختبارات الواجهة والقاعدة والمحتوى
├─ integration_test/                  اختبار على الجهاز الحقيقي
├─ web/                               صفحة الويب + sqlite3.wasm و drift_worker.js لقاعدة المتصفح
├─ android/ ios/ windows/ macos/ linux/  ملفات كل نظام
├─ installer/windows/talaqa.iss       مثبّت ويندوز
├─ tool/verify.ps1                    التحقق الكامل بأمر واحد
└─ tool/build_web.ps1                 بناء نسخة الويب
```

## عند تعديل جداول القاعدة

ملف `lib/core/db/database.g.dart` مولَّد. بعد أي تعديل في `database.dart`:

```powershell
dart run build_runner build --delete-conflicting-outputs
```

القرارات والأسئلة المفتوحة في [DECISIONS.md](DECISIONS.md).
