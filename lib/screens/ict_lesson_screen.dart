import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class IctLessonScreen extends StatefulWidget {
  final String grade;

  const IctLessonScreen({
    super.key,
    required this.grade,
  });

  @override
  State<IctLessonScreen> createState() => _IctLessonScreenState();
}

class _IctLessonScreenState extends State<IctLessonScreen> {
  bool _isArabic = true;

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

  static const _englishLessons = <_IctLesson>[
    _IctLesson(
      emoji: '💻',
      title: 'Computer',
      summary:
          'A computer is an electronic device that receives data, processes it, and gives useful results.',
      points: [
        'Hardware is the physical parts, such as the screen, keyboard, and mouse.',
        'Software includes operating systems, apps, and games.',
        'The power button is used to turn the computer on or off.',
      ],
    ),
    _IctLesson(
      emoji: '⌨️',
      title: 'Input and Output Devices',
      summary:
          'Input devices send information to a computer. Output devices show the result.',
      points: [
        'Input devices: keyboard, mouse, scanner, microphone, and camera.',
        'Output devices: screen, printer, and speakers.',
        'Storage devices, memory, and hard disks store data and files.',
      ],
    ),
    _IctLesson(
      emoji: '🌐',
      title: 'Internet and Networks',
      summary: 'A network connects devices so that they can share information.',
      points: [
        'Wi-Fi connects devices to a network without wires.',
        'A browser opens websites and displays information.',
        'A search engine helps us find specific pages and information.',
      ],
    ),
    _IctLesson(
      emoji: '🔎',
      title: 'Safe Searching',
      summary:
          'Good searching uses specific keywords and protects privacy and safety.',
      points: [
        'Use specific keywords that match the topic.',
        'Use trusted sources and never share your name, address, or phone number.',
        'Sponsored ads are not always reliable sources.',
      ],
    ),
    _IctLesson(
      emoji: '📧',
      title: 'Email',
      summary: 'Email is used to send messages and files over the internet.',
      points: [
        'To: the address of the person who will receive the message.',
        'Subject: a short title that shows the topic of the email.',
        'Attachment: a file or image sent with the message.',
      ],
    ),
    _IctLesson(
      emoji: '🧩',
      title: 'Programming and Algorithms',
      summary:
          'An algorithm is ordered steps used to solve a problem or finish a task.',
      points: [
        'Break a big problem into small steps.',
        'Test the steps and fix the errors.',
        'A bug is an error in a program. Debugging means finding and fixing it.',
      ],
    ),
    _IctLesson(
      emoji: '🤖',
      title: 'Artificial Intelligence and Robots',
      summary:
          'Artificial intelligence helps computers learn from data and make smart decisions.',
      points: [
        'A robot is a machine that can be programmed to do tasks.',
        'Use artificial intelligence responsibly and safely.',
        'Always check information produced by artificial intelligence.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final lessons = _isArabic ? _lessons : _englishLessons;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isArabic ? 'شرح مادة ICT 💻' : 'ICT Lessons 💻'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.menu_book_rounded), text: 'صفحات الشرح'),
              Tab(icon: Icon(Icons.subject_rounded), text: 'شرح مبسط'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _IctOriginalPages(
              isArabic: _isArabic,
              onLanguageChanged: (value) {
                setState(() => _isArabic = value);
              },
            ),
            Container(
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
                          child: Row(
                            children: [
                              const Text('💡', style: TextStyle(fontSize: 38)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _isArabic
                                      ? 'تعلم الحاسوب والإنترنت والبرمجة بأمثلة بسيطة'
                                      : 'Learn computers, internet, and programming with simple examples',
                                  style: const TextStyle(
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
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(
                              value: true,
                              label: Text('العربية'),
                              icon: Icon(Icons.translate_rounded),
                            ),
                            ButtonSegment(
                              value: false,
                              label: Text('English'),
                              icon: Icon(Icons.language_rounded),
                            ),
                          ],
                          selected: {_isArabic},
                          onSelectionChanged: (value) {
                            setState(() => _isArabic = value.first);
                          },
                        ),
                        const SizedBox(height: 14),
                        for (final lesson in lessons)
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
          ],
        ),
      ),
    );
  }
}

class _IctOriginalPages extends StatefulWidget {
  final bool isArabic;
  final ValueChanged<bool> onLanguageChanged;

  const _IctOriginalPages({
    required this.isArabic,
    required this.onLanguageChanged,
  });

  @override
  State<_IctOriginalPages> createState() => _IctOriginalPagesState();
}

class _IctOriginalPagesState extends State<_IctOriginalPages> {
  static const int _pageCount = 12;
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showZoomedPage() {
    final asset =
        'assets/images/ict_lessons/page_${(_currentPage + 1).toString().padLeft(2, '0')}.jpg';
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: Text(
                '${widget.isArabic ? 'صفحة' : 'Page'} ${_currentPage + 1}'),
            leading: IconButton(
              tooltip: widget.isArabic ? 'إغلاق' : 'Close',
              onPressed: () => Navigator.pop(dialogContext),
              icon: const Icon(Icons.close),
            ),
          ),
          body: InteractiveViewer(
            minScale: 1,
            maxScale: 5,
            child: Center(
              child: Image.asset(asset, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: widget.isArabic ? 'الصفحة السابقة' : 'Previous page',
                onPressed: _currentPage == 0
                    ? null
                    : () => _pageController.previousPage(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOut,
                        ),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              Text(
                '${_currentPage + 1} / $_pageCount',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              IconButton(
                tooltip: widget.isArabic ? 'تكبير الصفحة' : 'Zoom page',
                onPressed: _showZoomedPage,
                icon: const Icon(Icons.zoom_in_rounded),
              ),
              IconButton(
                tooltip: widget.isArabic ? 'الصفحة التالية' : 'Next page',
                onPressed: _currentPage == _pageCount - 1
                    ? null
                    : () => _pageController.nextPage(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOut,
                        ),
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _pageCount,
            onPageChanged: (page) => setState(() => _currentPage = page),
            itemBuilder: (context, index) {
              final asset =
                  'assets/images/ict_lessons/page_${(index + 1).toString().padLeft(2, '0')}.jpg';
              return Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                child: Image.asset(
                  asset,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                ),
              );
            },
          ),
        ),
      ],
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
