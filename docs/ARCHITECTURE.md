# 90Live — البنية التقنية

| الجزء | التقنية | الحالة |
|---|---|---|
| تطبيق الهاتف | Flutter | ✅ جاهز (Android + iPhone من قاعدة كود واحدة، ووضع تلفاز) |
| موقع الويب | Next.js لاحقاً — حالياً Flutter Web على Render | ⏳ |
| لوحة الإدارة | داخل التطبيق حالياً — React/Next.js لاحقاً | ⏳ |
| الخادم | Node.js (Express، قابل للنقل إلى NestJS) | ✅ `server/` |
| قاعدة البيانات | PostgreSQL | ✅ `server/db/schema.sql` |
| التخزين المؤقت | Redis | ✅ كاش المباريات والأخبار |
| الإشعارات | Firebase Cloud Messaging | ⏳ يحتاج مشروع Firebase |
| الصور | Cloudinary أو S3 | ⏳ يحتاج حساب |
| تسجيل الدخول | نظام آمن خاص (JWT + bcrypt) أو Firebase Auth | ✅ JWT جاهز بالخادم |

## تشغيل الخادم محلياً
```bash
cd server
npm install
npm start          # يعمل بذاكرة مؤقتة بدون أي إعداد
```
مع PostgreSQL وRedis:
```bash
docker compose up --build
DATABASE_URL=postgres://ninety:ninety@localhost:5432/ninety_live npm run migrate
```

## نشر مجاني مقترح (بدون دفع)
1. PostgreSQL مجاني: Neon أو Supabase — انسخ `DATABASE_URL`.
2. Redis مجاني: Upstash — انسخ `REDIS_URL`.
3. الخادم: Render Web Service مجاني من مجلد `server/` مع متغيرات البيئة.
4. الصور: حساب Cloudinary مجاني — `CLOUDINARY_URL`.
5. الإشعارات: مشروع Firebase مجاني — `FCM_SERVER_KEY`.

## واجهات الخادم
- `GET /health` حالة الخدمات
- `POST /auth/register` و`POST /auth/login`
- `GET/POST/PUT/DELETE /news` إدارة الأخبار (محرر/مدير)
- `GET/POST /ads` الإعلانات
- `POST /notify` إشعار جماعي FCM
- `POST /images` تسجيل صورة مرفوعة
- `GET /matches/:league` مباريات مع كاش Redis
- `GET /stats` إحصائيات
