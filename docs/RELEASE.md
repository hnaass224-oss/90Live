# نشر 90Live وتحديثاته (المرحلة 6)

## ما هو جاهز
- أيقونة تطبيق (تاج + 90 LIVE) لأندرويد والويب، تُولّد بـ tool/generate_icons.py
- نسخة ويب قابلة للتثبيت (PWA) منشورة على Render وتتحدث تلقائياً مع كل دفع GitHub
- GitHub Actions (.github/workflows/build.yml) يبني APK أندرويد + ويب عند كل دفع،
  والـ APK متاح كـ Artifact باسم 90Live-apk
- نصوص متاجر عربية/إنجليزية في docs/STORE_LISTING.md وسياسة خصوصية docs/PRIVACY.md

## خطوات النشر على المتاجر (تحتاج حسابات صاحب المشروع)
1. Google Play: حساب مطور (25$ مرة واحدة) ثم رفع AAB موقّع بمفتاح نشر خاص.
2. App Store: حساب Apple Developer (99$/سنة) وبناء iOS على macOS/Xcode.
3. Firebase: مشروع Firebase للمزامنة السحابية وإشعارات الدفع FCM.

## التحديثات
كل دفع على main ينشر الويب تلقائياً على Render ويبني APK جديداً في Actions.
