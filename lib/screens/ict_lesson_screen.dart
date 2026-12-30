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
      emoji: '🛡️',
      title: 'الاستخدام الأخلاقي والمسؤول لتقنية المعلومات',
      summary:
          'تعلمنا كيفية استخدام وسائل التواصل وبياناتنا وحقوقنا الرقمية بطريقة آمنة ومسؤولة.',
      points: [
        'تتيح وسائل التواصل مشاركة الصور والفيديوهات والآراء، ويجب التحقق قبل نشر أي معلومة أو صورة تخص الغير.',
        'احترم خصوصية الآخرين ولا تنشر اسمهم أو عنوانهم أو صورهم دون إذن.',
        'يجب علينا احترام الملكية الفكرية وعدم نسخ أو إعادة نشر الأعمال المحمية دون إذن صاحبها.',
        'القوانين تحمي بياناتك الشخصية، ولا يجوز جمعها أو بيعها أو استخدامها دون موافقة واضحة.',
        'المواقع المحظورة قد تحتوي معلومات غير موثوقة أو مواد ضارة، لذلك ينبغي تجنبها والإبلاغ عنها.',
        'للتقنية تأثيرات إيجابية وسلبية؛ نستفيد منها للتعلم والتواصل، لكن كثرة الاستخدام قد تسبب الإرهاق وضعف التركيز.',
      ],
    ),
    _IctLesson(
      emoji: '💻',
      title: 'مكونات أنظمة الحاسوب',
      summary:
          'يتكون الحاسوب من أجهزة مادية وبرامج تساعده على إدخال ومعالجة وحفظ وعرض البيانات.',
      points: [
        'أنواع الحاسوب تشمل الكمبيوتر الشخصي، واللابتوب، والتابلت، وشاشة اللمس.',
        'المكونات المادية Hardware: لوحة المفاتيح والفأرة والكاميرا والماسح والميكروفون والطابعة والشاشة.',
        'البرامج Software تشمل أنظمة التشغيل والتطبيقات والألعاب وبرامج الإنتاج.',
        'لوحة المفاتيح والفأرة والكاميرا والماسح والميكروفون أجهزة إدخال، بينما الشاشة والطابعة والسماعات أجهزة إخراج.',
        'جهاز برايل يساعد المكفوفين على القراءة والكتابة، ويتيح Synthesizer للمكفوفين وغير الناطقين تحويل النص إلى كلام.',
      ],
    ),
    _IctLesson(
      emoji: '🛰️',
      title: 'أدوات الاستكشاف العلمي',
      summary:
          'تعتمد العلوم الحديثة على الأقمار الصناعية والطائرات المسيرة والأدوات الأرضية لجمع صور وبيانات دقيقة.',
      points: [
        'الأقمار الصناعية تستخدم لأخذ صور للأرض فوق الغلاف الجوي.',
        'الطائرات المسيرة تستخدم لأخذ صور وفيديوهات للأماكن من الأعلى.',
        'نظام تحديد المواقع GPS يساعدنا على معرفة مواقع الأماكن وعمقها.',
        'الروفر C4 يحركه مشغل ويستخدم للكشف عن المعادن والأشياء المدفونة تحت الأرض.',
        'جهاز المسح الأرضي بالرادار GPR يستخدم الرادار لكشف الأجسام المدفونة.',
        'المغناطيسات تقيس المجال المغناطيسي الأرضي وتساعد في تحديد المعادن المدفونة.',
      ],
    ),
    _IctLesson(
      emoji: '⚙️',
      title: 'أنظمة التشغيل',
      summary:
          'نظام التشغيل يدير مكونات الحاسوب وينظم تشغيل البرامج وينقل البيانات بين المستخدم ووحدة المعالجة.',
      points: [
        'نستخدم الحواسيب للعب والكتابة والتصميم وتصحيح الملاحظات وتصفح الإنترنت.',
        'أنظمة التشغيل الشهيرة: Windows للحواسيب وAndroid للهواتف والأجهزة اللوحية.',
        'وحدة المعالجة المركزية CPU هي المعالج الذي ينفذ التعليمات ويعالج البيانات.',
        'تتكون البيانات وتدفقها من المستخدم إلى نظام التشغيل ثم إلى المعالج ثم إلى الشاشة.',
        'تساعدنا البرامج مثل Word في الكتابة وExcel في الجداول وPowerPoint في العروض التقديمية.',
      ],
    ),
    _IctLesson(
      emoji: '🦽',
      title: 'التكنولوجيا المساعدة',
      summary:
          'التكنولوجيا المساعدة أنواع من الأدوات والبرامج تساعد الأشخاص ذوي الاحتياجات على أداء أنشطتهم اليومية.',
      points: [
        'المساعدات السمعية تساعد ضعاف السمع على سماع الأصوات بوضوح أكبر.',
        'برامج تكبير الشاشة تحول النصوص والصور إلى حجم أكبر لضعاف النظر.',
        'برامج التواصل البديلة تحوّل النص إلى كلام والعكس، كما تساعد بعضها غير الناطقين على التواصل.',
        'الأدوات الرياضية المخصصة تساعد ذوي الإعاقة الحركية على ممارسة الرياضة.',
      ],
    ),
    _IctLesson(
      emoji: '🎬',
      title: 'مشروع عرض المعلومات الرقمي',
      summary:
          'يمكن تنظيم المعلومات في عرض تقديمي رقمي واضح، ثم مناقشتها باستخدام مؤتمرات الفيديو.',
      points: [
        'برنامج PowerPoint يستخدم لإنشاء الشرائح وإضافة النصوص والصور والصوت.',
        'اجعل العرض واضحًا وبسيطًا، واستخدم عنوانًا مناسبًا وألوانًا متناسقة.',
        'مؤتمرات الفيديو تتيح التواصل الفوري والتحدث ومشاركة الشاشات بين عدة أشخاص.',
        'تحتاج مؤتمرات الفيديو غالبًا إلى كاميرا حاسوب أو هاتف واتصال إنترنت جيد.',
      ],
    ),
    _IctLesson(
      emoji: '🔐',
      title: 'الأمان الرقمي وكلمات المرور',
      summary:
          'الحماية الرقمية تبدأ بكلمة مرور قوية وبرامج حماية ومعرفة المخاطر.',
      points: [
        'كلمة المرور القوية: صعبة التخمين، لا تقل عن 8 أحرف، وتتكون من أحرف وأرقام ورموز.',
        'لا تستخدم اسمك أو تاريخ ميلادك أو كلمة واحدة في جميع حساباتك.',
        'مدير كلمات المرور يساعدك على إنشاء كلمات قوية وحفظها في مكان آمن.',
        'برامج مضاد الفيروسات تكتشف الفيروسات وتصلح الملفات المتضررة وتحمي الأجهزة.',
      ],
    ),
    _IctLesson(
      emoji: '🔎',
      title: 'عمليات البحث على الإنترنت',
      summary:
          'البحث الذكي يستخدم كلمات محددة ويستبعد الكلمات غير المطلوبة ويعرض نتائج أوضح.',
      points: [
        'البحث الآمن: استخدم إعدادات الأمان وتجنب الصفحات غير الموثوقة.',
        'البحث الذكي يساعدك على تحديد ما تبحث عنه بدقة.',
        'علامة ناقص (-) تستبعد كلمة من النتائج.',
        'علامة زائد (+) يمكن استخدامها لإضافة كلمة محددة.',
        'علامة اقتباس تستخدم للبحث عن عبارة حرفية كاملة.',
      ],
    ),
    _IctLesson(
      emoji: '📊',
      title: 'جمع البيانات وتحليلها ورسمها',
      summary:
          'تمر البيانات بمرحلة الجمع ثم التحليل ثم العرض البياني لتسهيل فهم النتائج.',
      points: [
        'مصادر جمع البيانات تشمل الأدوات، والسجلات، والاستبيانات، والتجارب، ومركز العلوم.',
        'يجب التأكد أن البيانات صحيحة ودقيقة ومن مصادر موثوقة.',
        'تحليل البيانات يعني مراجعة القيم وتفسير دلالتها.',
        'برنامج Excel يستخدم لتحليل البيانات وإنشاء الجداول والرسوم البيانية.',
      ],
    ),
    _IctLesson(
      emoji: '🚨',
      title: 'الأجهزة المسؤولة عن مشاكل الإنترنت',
      summary:
          'الحلول المختلفة لمشكلات الإنترنت تتطلب معرفة نوع المشكلة والجهاز أو الهيئة المناسبة للتعامل معها.',
      points: [
        'التنمر عبر الإنترنت: لا ترد على المتنمر، واحجب الشخص، واحفظ الأدلة، وأبلغ جهة موثوقة.',
        'أنواع الاحتيال تشمل التصيد، وسرقة الهوية، وانتحال الشخصية.',
        'التصيد يرسل رسائل مزيفة للحصول على البيانات الخاصة.',
        'سرقة الهوية يعني استخدام معلومات شخص في انتحال هويته.',
      ],
    ),
    _IctLesson(
      emoji: '🧰',
      title: 'حل المشكلات التقنية الشائعة',
      summary:
          'قبل طلب المساعدة، يمكن تجربة حلول بسيطة مرتبطة بالتطبيق أو الماوس أو الملف أو الشاشة.',
      points: [
        'إذا تعذر فتح التطبيق: أعد تشغيله ثم أعد تشغيل الحاسوب وحدّث البرنامج.',
        'إذا توقف المؤشر: تأكد من توصيل الفأرة الصحيحة، وأعد تشغيل الحاسوب، أو استبدل الفأرة.',
        'إذا تعذر العثور على ملف: ابحث في التنزيلات أو المستندات أو الصور أو شريط البحث.',
        'إذا تجمدت الشاشة: اضغط Ctrl+Alt+Del ثم أعد تشغيل الحاسوب.',
      ],
    ),
  ];

  static const _englishLessons = <_IctLesson>[
    _IctLesson(
      emoji: '🛡️',
      title: 'Responsible and Ethical Use of ICT',
      summary:
          'ICT tools should be used safely, respectfully, and responsibly when sharing information online.',
      points: [
        'Social media allows people to share messages, photos, and videos, but information must be checked before posting.',
        'Respect the privacy of others and do not publish personal information or pictures without permission.',
        'Copyright and intellectual property laws protect creative work. Do not copy or publish protected work without approval.',
        'Privacy laws prevent personal information from being collected or used without permission.',
        'Blocked websites may contain harmful or unreliable content. Avoid them and report unsafe material.',
        'ICT has positive and negative effects. It supports learning and communication, while excessive use may cause stress or distraction.',
      ],
    ),
    _IctLesson(
      emoji: '💻',
      title: 'Components of Computer Systems',
      summary:
          'A computer contains physical hardware and software that manage input, processing, storage, and output.',
      points: [
        'Common computers include personal computers, laptops, tablets, and touch-screen devices.',
        'Hardware includes the keyboard, mouse, camera, scanner, microphone, printer, monitor, and speakers.',
        'Software includes operating systems, applications, games, and programs.',
        'Input devices send data to the computer, while output devices display or play the result.',
        'Braille devices help blind people read and write. A speech synthesizer converts text into spoken language.',
      ],
    ),
    _IctLesson(
      emoji: '🛰️',
      title: 'Tools of Scientific Exploration',
      summary:
          'Scientific tools collect images and measurements from above the ground and from beneath the surface.',
      points: [
        'Satellites take photographs of Earth from above.',
        'Drones take aerial photographs and videos.',
        'GPS identifies the location of a place and helps with navigation.',
        'A rover can detect metals and objects buried underground.',
        'Ground penetrating radar uses radar to find buried objects.',
        'Magnetometers measure Earth’s magnetic field and help locate metal underground.',
      ],
    ),
    _IctLesson(
      emoji: '⚙️',
      title: 'Operating Systems',
      summary:
          'An operating system controls the hardware and manages applications, files, and communication with the CPU.',
      points: [
        'Computers are used for games, writing reports, browsing the internet, and solving problems.',
        'Windows is used on many computers, while Android is used on smartphones and tablets.',
        'The CPU processes data and sends it to the operating system and output devices.',
        'Word creates documents, Excel creates tables and graphs, and PowerPoint creates presentations.',
      ],
    ),
    _IctLesson(
      emoji: '🦽',
      title: 'Assistive Technology',
      summary:
          'Assistive technology helps people with disabilities complete everyday tasks independently.',
      points: [
        'Hearing aids make sounds clearer for people with hearing difficulties.',
        'Screen magnification software enlarges text and images for visually impaired users.',
        'Text-to-speech and speech-to-text tools help people communicate through text and spoken language.',
        'Sporting tools such as adapted climbing equipment help people with physical disabilities.',
      ],
    ),
    _IctLesson(
      emoji: '🎬',
      title: 'Digital Reports and Video Conferences',
      summary:
          'Information can be presented clearly in a digital report, and teams can discuss it through video conferences.',
      points: [
        'PowerPoint creates slides containing text, images, and audio.',
        'A good poster or presentation has clear text, consistent headings, readable sizes, and useful images.',
        'Video conferences allow real-time communication between people in different places.',
        'A camera and microphone allow participants to share video and audio.',
      ],
    ),
    _IctLesson(
      emoji: '🔐',
      title: 'Digital Security and Passwords',
      summary:
          'Strong passwords, antivirus software, and cautious behavior protect devices and accounts.',
      points: [
        'A strong password is difficult to guess and contains at least eight letters, numbers, and symbols.',
        'Do not use your name, birthday, or the same password for every account.',
        'A password manager creates and stores secure passwords in a protected place.',
        'Antivirus software detects viruses, fixes damaged files, and protects devices.',
      ],
    ),
    _IctLesson(
      emoji: '🔎',
      title: 'Internet Search Processes',
      summary:
          'Effective internet searches use specific words and symbols to include or exclude information.',
      points: [
        'Search safely by using browser safety features and trusted websites.',
        'A minus sign (-) excludes a word from search results.',
        'A plus sign (+) includes a specific word.',
        'Quotation marks search for a complete phrase.',
        'Asterisks, fruits, animals, and pets are examples of terms that can refine searches.',
      ],
    ),
    _IctLesson(
      emoji: '📊',
      title: 'Collecting and Analysing Data',
      summary:
          'Data is collected from reliable sources, analysed to find meaning, and shown in tables or graphs.',
      points: [
        'Sources include tools, printed records, surveys, experiments, and science laboratories.',
        'Check that collected information is accurate and from a trusted source.',
        'Review the data and interpret what the numbers mean.',
        'Excel can analyse data, graph data, and create tables and charts.',
      ],
    ),
    _IctLesson(
      emoji: '🚨',
      title: 'Online Problems and Internet Safety',
      summary:
          'Online bullying and scams require prompt, safe action and help from trusted people or authorities.',
      points: [
        'Do not reply to a bully, block the bully, save evidence, and ask for help.',
        'Phishing sends fake messages to obtain personal or bank information.',
        'Identity theft occurs when someone steals personal information or an online account.',
        'Impersonation occurs when someone pretends to be another person or organization.',
      ],
    ),
    _IctLesson(
      emoji: '🧰',
      title: 'Solving Common Computer Problems',
      summary:
          'Try simple steps for application, mouse, file, screen, and keyboard problems before asking for help.',
      points: [
        'For an application problem: restart the app, restart the PC, or update and reinstall the software.',
        'For a mouse problem: check the cable or port, restart the PC, or replace the mouse.',
        'For a missing file: check Downloads, Documents, Pictures, or the bottom search box.',
        'For a frozen screen: press Ctrl+Alt+Del or restart the computer.',
        'For a keyboard problem: check the cable and port, restart the PC, or try another keyboard.',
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
