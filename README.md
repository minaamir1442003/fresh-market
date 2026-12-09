# Super Market Fresh — Flutter (بدون Backend)

تطبيق سوبر ماركت عربي/إنجليزي بتصميم الـ mockups اللي بعتهم، شغال بالكامل على الجهاز (SharedPreferences) عشان تنزل بيه الإعلان.

## تشغيل المشروع

```bash
cd fresh_market
flutter create . --platforms=android,ios      # بيولّد فولدرات android/ios بدون ما يلمس lib/
rm -f test/widget_test.dart                   # الاختبار الافتراضي بيشير على MyApp القديم
flutter pub get
flutter run
```

حط الصور في `assets/images/...` حسب `IMAGES.md` (أسماء الملفات جاهزة).

### إعدادات الـ Android (مرة واحدة)
`android/app/src/main/AndroidManifest.xml` قبل `<application>`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```
`android/app/build.gradle(.kts)` (مطلوب لـ flutter_local_notifications):
```kotlin
compileOptions { isCoreLibraryDesugaringEnabled = true }
dependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") }
```
### iOS
في `ios/Runner/AppDelegate.swift` داخل `didFinishLaunchingWithOptions` أضف:
`UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate`

## الـ Architecture (Clean — مبسطة)
```
lib/
  core/        theme, l10n (ar/en), widgets مشتركة (toast زجاجي، header، buttons), services, router
  features/<feature>/
     domain/        models + abstract repository
     data/          repository impl (SharedPreferences / static data)
     presentation/  controller (ChangeNotifier) + pages
```
الـ UI بيكلم الـ controller، والـ controller بيكلم الـ repository (interface). لما الـ backend يجهز بتبدّل `*_repository_impl.dart` بس.

## اللي اتعمل
- Splash ← Onboarding (3 شاشات) ← Login (موبايل / Google / Apple) ← OTP ← Register ← تحديد الموقع على خريطة
- Home، الأقسام، قسم، بحث (سجل + شائع)، العروض (١+١، باقات، نص السعر + عد تنازلي)
- صفحة المنتج بـ **Hero** + اختيار الوزن + عرض العيلة + تابات + منتجات مشابهة + إضافة لقائمة
- السلة (اسحب للحذف، بدائل، كوبون، فاتورة) ← Checkout (عنوان، فوري/مجدول، دفع، ملاحظات) ← نجاح الطلب
- الطلبات (حالية/سابقة، تقييم، إعادة طلب، إلغاء) + **تتبع مباشر على الخريطة** + تفاصيل الطلب
- المفضلة، قوائم التسوق، الاشتراكات الدورية، العناوين، الدفع (كارت/محفظة)، الكوبونات، الإشعارات
- **صفحات ناقصة من التصميم اتضافت:** تسجيل بيانات المستخدم الجديد، الإشعارات، العناوين، الدفع، الكوبونات، الاشتراكات، المساعدة، عن التطبيق، تعديل الحساب، تفاصيل الطلب
- **Toast زجاجي** من فوق (بدل SnackBar) + **إشعارات نظام حقيقية** (OTP + كل مرحلة في الطلب)
- عربي/إنجليزي بزر تبديل فوري (RTL/LTR + أرقام عربية)، Responsive: موبايل/تابلت/ويب (NavigationRail للشاشات العريضة)

## ملاحظات مهمة للـ demo
- **كود OTP** بيوصل كإشعار حقيقي على الموبايل (لأنه مفيش SMS). في الإنتاج بيتبدّل بـ API.
- **محاكاة الطلب:** الطلب بيمشي لوحده بـ timer (`AppConfig.stageStarts`: ٦٠ ث للوصول، ٢ دقيقة للتسليم) وبيطلع إشعار عند كل مرحلة. عدّل الأرقام من `lib/core/config/app_config.dart`.
- الحساب الجديد بيتزرع فيه طلبين سابقين وقائمتين (`AppConfig.seedDemoData`) عشان الشاشات تبان حية في الفيديو.
- بيانات كل مستخدم منفصلة على الجهاز (`StorageService` بيحط prefix بالـ uid).
- الكروت: بنحفظ آخر ٤ أرقام بس، ومفيش دفع حقيقي (UI فقط).
- الخريطة بتستخدم OpenStreetMap tiles (للإعلان تمام؛ للإنتاج استخدم مزود بـ API key).
- **ماتجربش الكود على Flutter بعد** (مكنتش متاح عندي أشغّل `flutter analyze`). لو ظهر أي خطأ compile ابعتهولي وأصلحه فوراً.
