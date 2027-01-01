# تطبيق جامعة اليرموك — Yarmouk University Native iOS App (SwiftUI, iOS 17+)

تطبيق iOS أصلي متكامل مبني بلغة **SwiftUI** (نظام iOS 17 فأحدث)، مصمم خصيصاً لطلبة **جامعة اليرموك** بهوية بصرية فاخرة باللغة العربية بالكامل (**RTL**)، خط **IBM Plex Sans Arabic** المدمج بالكامل بأوزانه الأربعة، وأرقام متساوية العرض (`tabular-nums`).

---

## خطة التنفيذ على 3 مراحل

### ✅ المرحلة الأولى (مكتملة الآن — جاهزة للمراجعة البصرية)
- هيكلة معمارية احترافية بنمط **MVVM** ومجلدات معيارية نظيفة:
  - `DesignSystem/` (`YUTheme.swift`, `YUStrings.swift`, `YUFormatters.swift`, `YUHaptics.swift`, `Components/`)
  - `Core/Security/` (`KeychainStore.swift`, `SessionManager.swift`)
  - `Core/Networking/` (`UniversityDataService.swift`, `YUNetworkClient.swift`, `HTMLParserStub.swift`, `LiveYUService.swift`, `MockYUService.swift`)
  - `Core/Utilities/` (`BrightnessController.swift`, `DeepLinkHelper.swift`, `SamplePDFGenerator.swift`)
  - `Models/` (`Student.swift`, `Course.swift`, `Transcript.swift`, `Campus.swift`, `AppTab.swift`)
  - `Features/` (`Auth`, `Home`, `Schedule`, `Courses`, `Transcript`, `Services`, `Profile`)
- دمج خط **IBM Plex Sans Arabic** (Regular, Medium, SemiBold, Bold) داخل `Resources/Fonts/` وتسجيله في `Info.plist`.
- تنفيذ جميع الشاشات ببيانات يرموكية واقعية (كلية تكنولوجيا المعلومات وعلوم الحاسوب، مبنى الخوارزمي والمقدسي، مكتبة الحسين بن طلال، مقياس العلامات الرسمي 84%+ للامتياز ولوحة الشرف).
- **شريط تنقل سفلي عائم (Floating Dark Pill Tab Bar)** من 5 تبويبات: `الرئيسية`، `جدولي`، `موادي`، `الخدمات`، `حسابي`.
- **معاينة بصرية تفاعلية** (`Preview/index.html`) لمراجعة الوضعين الفاتح والغامق مباشرة على Windows قبل الربط الفعلي.

### ⏳ المرحلة الثانية (تبدأ بعد اعتمادك للتصميم بنسبة 100%)
- ربط `LiveYUService.swift` و`HTMLParserStub.swift` مع بوابات الجامعة الحقيقية:
  - **SIS**: `https://sis.yu.edu.jo` (استخراج `__VIEWSTATE` / `__EVENTVALIDATION`، حفظ الكوكيز داخل `YUNetworkClient`، وجلب الجدول، الملف الشخصي، الذمة المالية، الامتحانات، والسجل الأكاديمي).
  - **eLearning (Moodle)**: `https://elearning.yu.edu.jo` (طلب رمز `moodle_mobile_app` وجلب الملفات، الإعلانات، والواجبات).
  - استبدال `MockYUService()` بـ `LiveYUService()` في `AppState.swift` بسطر واحد فقط.

### ⏳ المرحلة الثالثة (المراجعة النهائية وبناء الـ `.ipa` لـ Sideloadly)
- مراجعة شاملة لحالات التحميل (`loading`)، الخطأ (`error`)، الفراغ (`empty`)، والوضعين الفاتح والغامق (يمكنك التبديل بينها مباشرة من شاشة `حسابي ← حالات العرض`).
- تصدير ملف **`.ipa`** بنفس الـ Bundle ID الثابت:
  ```
  jo.edu.yu.studentportal
  ```
  مع حفظ الجلسة داخل **iOS Keychain** (`kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`) بحيث يحافظ تحديث التطبيق عبر **Sideloadly** على تسجيل دخولك دون طلب رمز جديد طالما الجلسة غير منتهية.

---

## استبدال شعار الجامعة الرسمي (`yu_official_logo`)
ضع ملف شعار جامعة اليرموك الرسمي بصيغة PNG شفافة مكان:
```
YarmoukApp/Resources/Assets.xcassets/yu_official_logo.imageset/yu_official_logo.png
```
ولن تحتاج لتعديل أي سطر برمجي.

---

## بناء ملف `.ipa` غير الموقّع لـ Sideloadly

> **ملاحظة:** بناء تطبيقات iOS يتطلب Xcode على macOS. تم تجهيز طريقتين فوريتين:

### الطريقة 1: تلقائياً عبر GitHub Actions (بدون جهاز Mac)
ارفع المجلد إلى مستودع GitHub خاص أو عام، وسيعمل ملف `.github/workflows/build-ipa.yml` تلقائياً على خادم `macos-15` لتوليد مشروع Xcode عبر `XcodeGen` ثم بناء ورفع ملف **`YarmoukUniversity-Unsigned.ipa`** جاهز للتحميل والسحب مباشرة إلى **Sideloadly**.

### الطريقة 2: عبر جهاز Mac محلياً
```bash
brew install xcodegen
xcodegen generate
open YarmoukUniversityApp.xcodeproj
```
ثم اختر `Product → Archive` أو أمر البناء غير الموقّع ثم حزّم `Payload/YarmoukApp.app` داخل ملف `.ipa`.

### نصيحة مهمة عند التثبيت عبر Sideloadly
استخدم دائماً **نفس Apple ID** و**نفس الـ Bundle ID (`jo.edu.yu.studentportal`)** في إعدادات Sideloadly Advanced Options حتى تحتفظ سلسة مفاتيح iOS (`Keychain`) بجلسة الطالب عند كل تحديث.
