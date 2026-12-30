import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class IctLessonScreen extends StatelessWidget {
  final String grade;

  const IctLessonScreen({
    super.key,
    required this.grade,
  });

  static const _lessons = <_IctLesson>[
    _IctLesson(
      emoji: '💻',
      title: 'الحاسوب',
      summary:
          'الحاسوب جهاز إلكتروني يستقبل البيانات ويعالجها ويخرج نتائج مفيدة.',
      points: [
        'الأجهزة المادية تسمى Hardware مثل الشاشة ولوحة المفاتيح والفأرة.',
        'البرامج تسمى Software مثل نظام التشغيل والتطبيقات والألعاب.',
        'المفتاح الرئيسي للتشغيل يسمى زر الطاقة.',
      ],
    ),
    _IctLesson(
      emoji: '⌨️',
      title: 'أجهزة الإدخال والإخراج',
      summary:
          'نرسل المعلومات للحاسوب بأجهزة الإدخال ونستقبل النتيجة بأجهزة الإخراج.',
      points: [
        'الإدخال: لوحة المفاتيح والفأرة والماسح الضوئي والميكروفون والكاميرا.',
        'الإخراج: الشاشة والطابعة والسماعات.',
        'القرص الصلب والذاكرة يخزنان البيانات والملفات.',
      ],
    ),
    _IctLesson(
      emoji: '🌐',
      title: 'الإنترنت والشبكات',
      summary: 'الشبكة تربط أجهزة كثيرة لتبادل المعلومات والخدمات.',
      points: [
        'Wi-Fi يربط الأجهزة لاسلكيًا بالشبكة.',
        'المتصفح يفتح صفحات الإنترنت ويعرض المعلومات.',
        'محرك البحث يساعدنا في إيجاد صفحات ومعلومات محددة.',
      ],
    ),
    _IctLesson(
      emoji: '🔎',
      title: 'البحث الآمن',
      summary: 'البحث الجيد يبدأ بكلمات محددة ويحترم الخصوصية والأمان.',
      points: [
        'استخدم كلمات مفتاحية محددة ومناسبة للموضوع.',
        'اختر مصادر موثوقة ولا تنشر اسمك وعنوانك ورقم هاتفك.',
        'الإعلانات والتابعون للرعاة لا يعنيون دائمًا أنها مصادر موثوقة.',
      ],
    ),
    _IctLesson(
      emoji: '📧',
      title: 'البريد الإلكتروني',
      summary: 'البريد الإلكتروني طريقة لإرسال الرسائل والملفات عبر الإنترنت.',
      points: [
        'إلى: عنوان الشخص الذي نرسل إليه.',
        'الموضوع: موضوع الرسالة في كلمات قليلة.',
        'المرفق: ملف أو صورة نرسلها مع الرسالة.',
      ],
    ),
    _IctLesson(
      emoji: '🧩',
      title: 'البرمجة والخوارزميات',
      summary: 'الخوارزمية خطوات مرتبة لحل مشكلة أو تنفيذ مهمة.',
      points: [
        'نقسم المشكلة الكبيرة إلى خطوات صغيرة.',
        'نفحص الخطوات ونختبر النتيجة ونصحح الأخطاء.',
        'الخطأ في البرنامج يسمى Bug، وتصحيحه يسمى Debugging.',
      ],
    ),
    _IctLesson(
      emoji: '🤖',
      title: 'الذكاء الاصطناعي والروبوتات',
      summary:
          'الذكاء الاصطناعي يجعل الحاسوب يتعلم من البيانات ويتخذ مساعدات ذكية.',
      points: [
        'الروبوت آلة يمكن برمجتها لأداء مهام.',
        'يجب علينا استخدام الذكاء الاصطناعي بطريقة مسؤولة وآمنة.',
        'المعلومة من الذكاء الاصطناعي تحتاج للتحقق دائمًا.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('شرح مادة ICT 💻'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF2F6FF), Color(0xFFEFF8FF)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4EA8DE), Color(0xFF2563EB)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Row(
                      children: [
                        Text('💡', style: TextStyle(fontSize: 38)),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'تعلم الحاسوب والإنترنت والبرمجة بأمثلة بسيطة',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final lesson in _lessons)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _LessonCard(lesson: lesson),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IctLesson {
  final String emoji;
  final String title;
  final String summary;
  final List<String> points;

  const _IctLesson({
    required this.emoji,
    required this.title,
    required this.summary,
    required this.points,
  });
}

class _LessonCard extends StatelessWidget {
  final _IctLesson lesson;

  const _LessonCard({required this.lesson});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: ExpansionTile(
        maintainState: true,
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.12),
          child: Text(lesson.emoji, style: const TextStyle(fontSize: 24)),
        ),
        title: Text(
          lesson.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: AppTheme.textDark,
          ),
        ),
        subtitle: Text(
          lesson.summary,
          style: TextStyle(color: Colors.grey.shade700),
        ),
        children: [
          const Divider(),
          for (final point in lesson.points)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(fontSize: 18)),
                  Expanded(
                    child: Text(
                      point,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
