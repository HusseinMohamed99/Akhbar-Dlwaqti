# أخبار دلوقتي (Dlwaqti News)

تطبيق إخباري عربي (RTL) يبدأ بأخبار **مصر أولاً**، مع تغطية شاملة لأخبار **العالم العربي** و**العالم** (بالإنجليزية)، مصمّم بهوية **«دلوقتي»** (ألوان دافئة مع الأخضر الزمردي `#0B6B4F` والعنبر `#F2A93B` وخط Cairo).

> **ملاحظة:** التطبيق غير منشور حالياً على **Google Play** أو **App Store**، ولا توجد تقييمات أو أرقام تحميلات منشورة بعد.

---

## المميزات الفعلية

- **ثلاثة أقسام إخبارية متكاملة:**
  - **مصر (الافتراضي):** أخبار مباشرة من خلاصات رسمية (المصري اليوم واليوم السابع) مع تصنيفات محلية (الكل، رياضة، صحة).
  - **العالم العربي:** مصادر عربية مختارة واستعلامات عربية مخصصة.
  - **العالم:** تغطية إنجليزية عبر مصادر مثل `BBC News` و`Associated Press` والبحث العالمي.
- **واجهة «دلوقتي»:** شريط عاجل، بطاقة أهم خبر، شريط «الأبرز الآن» الأفقي، قائمة «أحدث الأخبار»، ودعم كامل للوضع الفاتح والوضع الداكن.
- **قراءة المقال داخل التطبيق:** كشف تلقائي لاتجاه النص (عربي RTL أو إنجليزي LTR)، وقت القراءة التقديري، صندوق «الخلاصة في سطرين»، فتح المقال الأصلي في المتصفح (`url_launcher`)، ومشاركة الخبر (`share_plus`).
- **بحث فوري وحفظ محلي:** بحث مع تأخير ذكي (debounce)، تبديل بين «العربية» و«كل اللغات»، حفظ آخر 5 عمليات بحث والمقالات المحفوظة محلياً عبر `SharedPreferences`.
- **إشعارات محلية حقيقية:** جرس إشعارات بعدّاد غير مقروء فعلي، شاشة تنبيهات وإعدادات (عاجل/رياضة/صحة)، وتنبيه عند ظهور عنوان جديد فعلاً أثناء فتح التطبيق أو التحديث — من غير تكرار، ومن غير إشعارات سيرفر في الخلفية (لا يوجد باك إند).
- **تحميل Shimmer مطابق للتصميم:** هياكل تحميل (skeletons) على شكل كل شاشة: الرئيسية، البحث، المحفوظات، وتفاصيل المقال، مع صور مخزنة مؤقتاً وبديل أنيق عند فشل الصورة.
- **قراءة أريح:** سجل «قرأتها قبل كده» قابل للمسح، حجم خط قابل للتعديل داخل المقال، وشريط تقدم القراءة.
- **يعمل أوفلاين بصدق:** آخر عناوين لكل قسم محفوظة على الجهاز وتظهر عند انقطاع الاتصال مع شريط «آخر تحديث».
- **اهتماماتي وإعدادات:** فيد شخصي للمواضيع المتابَعة، شاشة إعدادات كاملة بمظهر حسب الجهاز، إحصائيات قراءة، ساعات هدوء للإشعارات، وتصدير المحفوظات.
- **بحث ومحفوظات أذكى:** ترتيب نتائج البحث (الأحدث/الأقرب)، وبحث وفرز داخل المقالات المحفوظة، وسحب للتحديث في كل الأقسام.
- **شاشة ترحيب وبوابات التشغيل:** تدفق ترحيب من 3 صفحات عند أول استخدام، وبوابات بدء التشغيل عبر **Firebase Remote Config** (`maintenance_mode` و`min_supported_version`) مع شاشات صيانة وتحديث إجباري، بالإضافة إلى تتبّع اختياري للأخطاء عبر **Sentry**.

## إيه الجديد في 2.5.10

- **سياسة خصوصية بهوية التطبيق:** صفحة خصوصية جديدة بالعربي والإنجليزي على https://husseinmohamed99.github.io/privacy/akhbar-dlwaqti/ مربوطة من شاشة «مصادرنا» ومن صفحة التطبيق.

## إيه الجديد في 2.5.9

- **تحديث أدوات البناء:** Gradle 9.1.0 وAndroid Gradle Plugin 9.0.1 وKotlin 2.3.20، فاختفت تحذيرات الإصدارات عند التشغيل.
- **إصلاح تنبيهات الإعدادات:** إزالة تحذير ListTile في شاشة الإشعارات من غير تغيير الشكل.

## إيه الجديد في 2.5.8

- **صور الأخبار:** استخراج الصورة من كل مواضعها في الخلاصات (enclosure وmedia:content وmedia:thumbnail وitunes:image وصور داخل نص الخبر) مع تفضيل أكبر نسخة، وتكبير صور سكاي نيوز عربية وبي بي سي عربي المصغرة، وترقية روابط http إلى https. المصادر اللي خلاصتها من غير صور أصلًا (المصري اليوم والجزيرة نت) بتظهر بالبديل البصري بهوية دلوقتي.
- **تشغيل محلي كامل:** إعداد تشغيل جاهز في `.vscode/launch.json` بيقرأ المفتاح من ملف محلي غير ملتزم به (شوف «التشغيل على جهازك» تحت)، فكل الأقسام ومنها العالم تشتغل عند الضغط على Run.

## التشغيل على جهازك (Run locally)

قسم العالم وبعض التصنيفات بيحتاجوا مفتاح NewsAPI. مرة واحدة بس:

1. انسخ `.env.local.example.json` إلى `.env.local.json`.
2. حط مفتاحك مكان `PUT_YOUR_KEY_HERE`.
3. اضغط Run — إعداد `.vscode/launch.json` بيمرر `--dart-define-from-file=.env.local.json` تلقائيًا.

الملف `.env.local.json` موجود في `.gitignore` ومش بيتلتزم بيه أبدًا؛ المفتاح يفضل على جهازك بس.
أو من الطرفية: `flutter run --dart-define-from-file=.env.local.json`

One-time setup: copy `.env.local.example.json` to `.env.local.json`, paste your NewsAPI key, then Run — the key stays on your machine and is never committed.

## إيه الجديد في 2.5.7

- **إصلاح:** قسم الرياضة بقى ليه مصدر تاني مستقل (رياضة سكاي نيوز عربية) جنب اليوم السابع، وجلب الخلاصات بيحاول 3 مرات، والأخبار الأقدم من أسبوع ما بقتش تظهر في الصحة والرياضة طول ما فيه أي خبر حديث.

## إيه الجديد في 2.5.6

- **إصلاح:** قسم الرياضة بقى بيبدأ بأحدث أخبار «أخبار الرياضة» من اليوم السابع مرتبة من الأحدث، والأخبار الأقدم من أسبوع (ومنها «مباشر» قديمة) ما بقتش تظهر طول ما فيه أخبار حديثة كفاية، وخبر تنقيب الذهب ما بقاش يدخل الرياضة لمجرد كلمة «الأهلي» في عنوانه. كمان جلب الخلاصات بقى بيتحمل بطء المصدر وبيعيد المحاولة مرة.

## إيه الجديد في 2.5.5

- **إصلاح:** قسم الصحة ما بقاش فاضي — بقى بييجي مباشرة من قسم «صحة وطب» في اليوم السابع (أخبار صحية جديدة كل يوم)، ونفس الشيء لقسم الرياضة من «أخبار الرياضة»، مع بقاء منع أخبار الحرائق والحوادث والجرائم من القسمين.

## إيه الجديد في 2.5.4

- **إصلاح:** أخبار الحرائق والكوارث والتحقيقات ما بقتش تدخل قسم الصحة لمجرد ذكر مصابين أو مستشفى؛ قسم الصحة للأخبار الصحية فعلًا.

## إيه الجديد في 2.5.3

- **إصلاح:** كارت الدهب في الشريط الحي بقى بيبين مصدره (Naharda) زي الطقس والدولار والمباريات، مع ملحوظة «محسوب عالميًا، من غير مصنعية» ووقت التحديث.

## إيه الجديد في 2.5.2

- **إصلاح:** الشريط الحي بيبين وقت تحديثه دايمًا — البيانات الجديدة «اتحدث الآن» والمحفوظة «آخر تحديث».
- **إصلاح:** قسم الصحة ما بقاش يدخله أخبار شرطة وحوادث لمجرد ذكر مستشفى؛ فلترة صلة بالعنوان والوصف، ونفس الحماية لقسم الرياضة.
- **تحسين:** تباين أيقونات الأقسام غير المختارة في الوضع الفاتح بقى أوضح.

## إيه الجديد في 2.5.1

- **إصلاح:** الشريط الحي (طقس القاهرة والدولار والدهب عيار 21 والمباريات) بقى ظاهر فعلًا في الشاشة الرئيسية — كان بيتحمّل ومش بيترسم.
- **إصلاح:** اسم التطبيق على شاشة الموبايل بقى «أخبار دلوقتي» بدل الاسم القديم.
- **أيقونات بهوية دلوقتي:** شارات متدرجة من الأخضر المزرق للكهرماني بنقطة «عاجل» في التنقل والشريط الحي والإعدادات، وختم تأكيد مرسوم خصيصًا لشارة «أكدته مصادر».

## إيه الجديد في 2.5.0

- **مصادر مباشرة رسمية:** أخبار مصر من خلاصات المصري اليوم واليوم السابع، والوطن العربي من سكاي نيوز عربية والجزيرة نت وبي بي سي عربي — مباشرة من المصدر.
- **طبقة ثقة:** كل خبر بيبان مصدره ونوعه ووقته، و«أكدته N مصادر» أو «مصدر واحد — لسه مش مؤكد»، وشريط «عاجل» للأخبار المؤكدة بس.
- **اتأكد بنفسك 🔎:** الصق أي خبر شفته على السوشيال ميديا وهنشوف مصادرنا نشرته ولا لا، بصراحة كاملة.
- **مصادرنا وسياسة خصوصية** منشورة: مين بنقرأ منه وإزاي بنحسب التأكيد وحدوده.
- **شريط حي:** طقس القاهرة وسعر الدولار والدهب عيار 21 (محسوب عالميًا من غير مصنعية) بمصدر كل رقم ووقت تحديثه.
- **قراءة كاملة جوه التطبيق** لما المصدر ينشر النص كاملًا، وإلا ملخص + رابط الأصل.
- **مباريات:** المباراة الجاية وآخر نتيجة للأهلي والزمالك والمنتخب (بحدود المصدر المجاني).
- **تخصيص أعمق:** كتم مصدر أو كلمة، وترتيب الأقسام على مزاجك.
- **صباحك في دقيقة ☀️:** أهم 5 أخبار مؤكدة من امبارح بالليل، شاشة وإشعار صباحي واحد.
- **بحث في الأرشيف** اللي اتحمّل على جهازك، بحدوده مكتوبة بصراحة.

## إيه الجديد في 2.3.0

- **اهتماماتي ⭐:** تابع مواضيع جاهزة (الأهلي، الزمالك، الدهب، الطقس…) أو كلماتك الخاصة، وآخر أخبارها تتجمع في فيد شخصي واحد.
- **شاشة إعدادات كاملة:** مظهر حسب الجهاز/فاتح/غامق، حجم خط المقال، إدارة بياناتك على الجهاز، مشاركة التطبيق، وقسم «عن» بصدق كامل.
- **فيد أذكى:** «حمّل أخبار أقدم» في مصر والعالم العربي، وإزالة العناوين المكررة من المصادر.
- **المقال أكمل:** «اقرأ كمان» بمقالات ذات صلة من الأخبار المحملة فعلاً، نسخ رابط المقال، ونص قابل للتحديد.
- **إحصائيات قراءتك:** قريت كام النهاردة وإجمالي وأيام ورا بعض — أرقام حقيقية من سجلك المحلي.
- **ساعات هدوء للإشعارات** (11 بالليل – 7 الصبح) و**تصدير المحفوظات** كنسخة احتياطية.

## إيه الجديد في 2.2.0

- إصلاح جرس الإشعارات: كان زر تحديث متنكراً، وبقى إشعارات حقيقية بصندوق وارد وإعدادات وعدّاد غير مقروء.
- Shimmer مطابق لتصميم كل شاشة بدل مؤشرات تحميل عامة.
- سجل قراءة، حجم خط للمقال، شريط تقدم قراءة.
- كاش أوفلاين لآخر العناوين مع وقت آخر تحديث.
- ترتيب بحث (الأحدث/الأقرب) وبحث وفرز في المحفوظات.

## لقطات الشاشة

| الرئيسية (فاتح) | الرئيسية (داكن) | العالم العربي | العالم |
| :---: | :---: | :---: | :---: |
| ![الرئيسية فاتح](docs/screenshots/01-home-light.png) | ![الرئيسية داكن](docs/screenshots/02-home-dark.png) | ![العالم العربي](docs/screenshots/03-arab-world.png) | ![العالم](docs/screenshots/04-world.png) |

| تفاصيل المقال | البحث | المحفوظات | الترحيب |
| :---: | :---: | :---: | :---: |
| ![تفاصيل المقال](docs/screenshots/05-article-arabic.png) | ![البحث](docs/screenshots/06-search.png) | ![المحفوظات](docs/screenshots/07-saved.png) | ![الترحيب](docs/screenshots/08-onboarding.png) |

## التقنيات المستخدمة

- **الإطار واللغة:** Flutter `3.47.7` / Dart `3.13.5`
- **إدارة الحالة:** `flutter_bloc` & `bloc`
- **الشبكة والتخزين:** `dio`، `shared_preferences`، `cached_network_image`
- **الواجهة والمشاركة:** `flutter_screenutil`، `shimmer`، `carousel_slider`، `url_launcher`، `share_plus`، `flutter_local_notifications`، وخط `Cairo` المضمّن
- **السحابة والمراقبة:** `firebase_core`، `firebase_remote_config`، `sentry_flutter`
- **الأتمتة والنشر:** Fastlane (`android/fastlane/Fastfile`، `ios/fastlane/Fastfile`) وGitHub Actions CI

## طريقة التشغيل محلياً

يتطلب التطبيق مفتاح NewsAPI يمرّر عبر `--dart-define` عند التشغيل أو البناء (لا يتم تضمين أي مفاتيح داخل الشيفرة المصدرية):

```bash
flutter pub get
flutter run --dart-define=NEWS_API_KEY=YOUR_NEWS_API_KEY
```

### ملاحظات Firebase وSentry

- **Firebase Remote Config:** يتحقق التطبيق عند الإقلاع من `maintenance_mode` (الافتراضي `false`) و`min_supported_version` (الافتراضي `2.0.0`). إذا تعذر الوصول إلى Firebase أو فشلت التهيئة، يكمل التطبيق العمل بالإعدادات الافتراضية دون تعليق.
- **Sentry:** يُفعَّل تتبّع الأخطاء **فقط** عند تمرير `--dart-define=SENTRY_DSN=...` بقيمة غير فارغة، ويكون معطّلاً تماماً عندما تكون القيمة فارغة:

```bash
flutter run \
  --dart-define=NEWS_API_KEY=YOUR_NEWS_API_KEY \
  --dart-define=SENTRY_DSN=YOUR_SENTRY_DSN \
  --dart-define=APP_ENV=development
```

---

# Dlwaqti News (أخبار دلوقتي)

An Arabic-first (RTL) Flutter news reader designed for an Egyptian audience — surfacing **Egypt** by default, alongside **Arab World** and **World** (English) sections in the **Dlwaqti** design identity (`#0B6B4F` teal, `#F2A93B` amber, bundled **Cairo** typography).

> **Distribution status:** This app is **not currently published on Google Play or the Apple App Store**. No public download counts or store ratings exist yet.

## Implemented Features

- **Three Discovery Sections:**
  - **Egypt (default):** Arabic keyword-powered NewsAPI feed with Egyptian topic filters (Sports, Business, Science, Technology, Health, Entertainment).
  - **Arab World:** Arabic NewsAPI sources and regional queries.
  - **World:** English headlines via `BBC News`, `Associated Press`, and global search.
- **Dlwaqti UI & Theming:** Breaking ticker (`عاجل`), Hero card, Top Now horizontal rail, latest news list, and Light/Dark modes.
- **In-App Article Reader:** Automatic per-article direction detection (Arabic RTL vs English LTR), estimated reading time, two-line summary highlight, external full-article launch (`url_launcher`), and native sharing (`share_plus`).
- **Search & Local Bookmarks:** Debounced search with Arabic/All-languages toggle, last 5 recent queries, and offline bookmark persistence via `SharedPreferences`.
- **Onboarding & Startup Gates:** 3-page Arabic onboarding (`onboarding_done`), startup **Firebase Remote Config** checks (`maintenance_mode` and `min_supported_version`) with retry/re-check screens, and optional **Sentry** error reporting.

## Tech Stack

- **Framework:** Flutter `3.47.7` / Dart `3.13.5`
- **State Management:** `flutter_bloc` / `bloc`
- **Networking & Persistence:** `dio`, `shared_preferences`, `cached_network_image`
- **UI & Utilities:** `flutter_screenutil`, `shimmer`, `carousel_slider`, `url_launcher`, `share_plus`, bundled Cairo font
- **Config & Monitoring:** `firebase_core`, `firebase_remote_config`, `sentry_flutter`
- **CI/CD:** GitHub Actions (`.github/workflows/ci.yml`), Fastlane lanes for Android and iOS

## Running Locally

Pass your own NewsAPI key via `--dart-define`:

```bash
flutter pub get
flutter run --dart-define=NEWS_API_KEY=YOUR_NEWS_API_KEY
```

### Firebase & Sentry Notes

- **Firebase Remote Config:** Evaluates `maintenance_mode` (default `false`) and `min_supported_version` (default `2.0.0`) before mounting the home screen, falling back safely to defaults if Firebase is unavailable.
- **Sentry:** Initialized **only** when `--dart-define=SENTRY_DSN` is non-empty (`--dart-define=APP_ENV` defaults to `development`). When `SENTRY_DSN` is empty, Sentry stays completely disabled:

```bash
flutter run \
  --dart-define=NEWS_API_KEY=YOUR_NEWS_API_KEY \
  --dart-define=SENTRY_DSN=YOUR_SENTRY_DSN \
  --dart-define=APP_ENV=development
```

## Issues & Support

Report bugs or feedback via [GitHub Issues](https://github.com/HusseinMohamed99/Akhbar-Dlwaqti/issues).
