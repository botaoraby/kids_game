# دليل تشغيل ورفع لعبة "أذكياء المنهج المصري" على Google Play كـ Private 🚀

تم بناء هذا المشروع بالكامل باستخدام **Flutter** لدعم أطفال **الصف الأول الابتدائي** للمنهج المصري (اللغة العربية واللغة الإنجليزية).

---

## 📂 1. محتويات المشروع وهيكله

```
kids_grade1_flutter_game/
├── lib/
│   ├── data/
│   │   └── curriculum_data.dart     # قاعدة بيانات كلمات المنهج المصري (عربي وإنجليزي)
│   ├── models/
│   │   └── word_item.dart           # نموذج الكلمة والخيارات والحرف الناقص والنطق
│   ├── screens/
│   │   ├── home_screen.dart         # الشاشة الرئيسية (اختيار عربي / إنجليزي ورصيد النجوم)
│   │   ├── level_selection_screen.dart # اختيار أنماط اللعب والوحدات
│   │   ├── game_missing_letters.dart # لعبة "أكمل الحرف الناقص"
│   │   ├── game_flashcards.dart     # لعبة "بطاقات الحفظ التفاعلية والنطق"
│   │   └── game_spelling_bee.dart   # لعبة "التسميع وترتيب الحروف"
│   ├── services/
│   │   ├── tts_service.dart         # النطق الصوتي التفاعلي
│   │   └── progress_service.dart    # حفظ النجوم والتقدم بدون إنترنت
│   ├── theme/
│   │   └── app_theme.dart           # ألوان وواجهات مبهجة للأطفال
│   └── main.dart                    # نقطة الانطلاق وإعدادات اللغة العربية
├── android/                         # ملفات نظام الأندرويد وإعدادات النشر
└── pubspec.yaml                     # حزم فلاتر المعتمدة
```

---

## 💻 2. طريقة تشغيل المشروع وتجربته محلياً

1. تأكد من تثبيت **Flutter SDK** و **Android Studio** على جهازك.
2. افتح سطر الأوامر (Terminal / PowerShell) داخل مجلد المشروع:
   ```bash
   cd kids_grade1_flutter_game
   ```
3. قم بتحميل الحزم:
   ```bash
   flutter pub get
   ```
4. قم بتوصيل هاتفك الأندرويد عبر كابل USB (مع تفعيل خيار `USB Debugging`) أو شغّل محاكي الأندرويد:
   ```bash
   flutter run
   ```

---

## 🔒 3. خطوات الرفع على Google Play كـ تطبيق خاص (Private / Internal)

متجر Google Play يوفر خاصية **Internal Testing** و **Closed Testing** لرفع التطبيق كـ **خاص (Private)** بدون ظهوره للعامة:

### الخطوة أ: إنشاء مفتاح التوقيع (Keystore)
في سطر الأوامر، اكتب الأمر التالي لإنشاء مفتاح مشفر لتطبيقك:
```bash
keytool -genkey -v -keystore my-upload-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias my-key-alias
```

### الخطوة ب: بناء حزمة الأندرويد (AAB)
```bash
flutter build appbundle --release
```
الملف الناتج ستجده في المسار:
`build/app/outputs/bundle/release/app-release.aab`

### الخطوة ج: إعداد المسار الخاص في Google Play Console
1. سجل الدخول إلى [Google Play Console](https://play.google.com/console).
2. اضغط على **Create App** وأدخل:
   * **App name:** أذكياء المنهج المصري
   * **Default language:** العربية (ar)
   * **App or Game:** Game
   * **Free or Paid:** Free
3. من القائمة الجانبية، اذهب إلى قسم **Testing**:
   * اختر **Internal testing** (اختبار داخلي) أو **Closed testing** (مسار مغلق).
4. اضغط على **Create new release** وقم برفع ملف `app-release.aab`.
5. في قسم **Testers (المختبرين)**:
   * أنشئ قائمة بريد إلكتروني (Email List) وأضف إيميلات الأشخاص المسموح لهم بتحميل اللعبة فقط (مثلاً إيميلك أو إيميلات أولياء الأمور).
   * اضغط **Save** وانسخ رابط الدعوة الخاص (**Join on Android**).
6. **النتيجة:** فقط الأشخاص المسجلين في القائمة هم من يستطيعون فتح الرابط وتحميل اللعبة من المتجر، ولن تظهر اللعبة في نتائج البحث العامة على المتجر أبداً!
