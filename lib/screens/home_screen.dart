import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/daily_challenge_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../widgets/mascot.dart';
import 'auth_screen.dart';
import 'badges_screen.dart';
import 'connect_plus_grade1_screen.dart';
import 'daily_practice_screen.dart';
import 'exam_screen.dart';
import 'final_revision_screen.dart';
import 'ict_lesson_screen.dart';
import 'level_selection_screen.dart';
import 'progress_report_screen.dart';
import 'settings_screen.dart';
import 'written_exam_screen.dart';

const String kGrade1 = 'الصف الأول الابتدائي';
const String kGrade4 = 'الصف الرابع الابتدائي';

class HomeScreen extends StatefulWidget {
  final String username;

  const HomeScreen({super.key, required this.username});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  int _stars = 0;
  int _streak = 0;
  String _avatar = AuthService.defaultAvatar;
  String _grade = kGrade1;
  bool _dailyDone = false;
  int _mistakeCount = 0;

  @override
  void initState() {
    super.initState();
    ProgressService.setUser(widget.username);
    _refresh();
  }

  Future<void> _refresh() async {
    final stars = await ProgressService.getStars();
    final streak = await ProgressService.getStreak();
    final avatar = await _authService.getAvatar(widget.username);
    final savedGrade =
        await _authService.getSavedGrade(username: widget.username) ?? kGrade1;
    final dailyDone = await DailyChallengeService.isCompletedToday(savedGrade);
    final mistakes =
        await DailyChallengeService.getMistakeWordsForGrade(savedGrade);

    if (!mounted) return;
    setState(() {
      _stars = stars;
      _streak = streak;
      _avatar = avatar;
      _grade = savedGrade;
      _dailyDone = dailyDone;
      _mistakeCount = mistakes.length;
    });
  }

  Future<void> _changeGrade(String newGrade) async {
    await _authService.saveGrade(newGrade, username: widget.username);
    await _refresh();
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    await _refresh();
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
  }

  Widget _buildRevisionCard() {
    return Card(
      elevation: 4,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: () => _open(FinalRevisionScreen(initialGrade: _grade)),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFFB14DE6)],
            ),
          ),
          child: const Row(
            children: [
              Text('🏆', style: TextStyle(fontSize: 38)),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المراجعات النهائية',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'تحدّي ممتع لكل المواد والصفوف',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWrittenExamCard() {
    return Card(
      elevation: 4,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () => _open(
          WrittenExamScreen(grade: _grade, term: 'الترم الأول'),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF18A999), Color(0xFF43C6AC)],
            ),
          ),
          child: const Row(
            children: [
              Icon(Icons.edit_note_rounded, color: Colors.white, size: 38),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الامتحانات الكتابية',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'اكتب إجاباتك ووصل الصور',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  String get _mascotMessage {
    if (_streak >= 2) {
      return 'رائع يا ${widget.username}! تتعلم منذ $_streak أيام متتالية 🔥';
    }
    return 'مرحباً يا ${widget.username}! هيا نلعب ونتعلم في $_grade 🚀';
  }

  List<Widget> _buildGradeSubjects() {
    if (_grade == kGrade4) {
      return [
        _buildSubjectCard(
          title: 'اللغة العربية',
          subtitle: 'منهج الصف الرابع الابتدائي\nمفردات وقيم وتعبير',
          flagEmoji: '🇪🇬',
          tag: 'الصف الرابع • عربي',
          primaryColor: AppTheme.playfulCoral,
          gradient: const [Color(0xFFFF7E95), Color(0xFFFF5277)],
          onTap: () => _open(
            LevelSelectionScreen(language: 'ar', grade: _grade),
          ),
        ),
        _buildSubjectCard(
          title: 'English (Connect 4)',
          subtitle: 'Primary 4 Curriculum\nVocabulary, Science & Spelling',
          flagEmoji: '🇬🇧',
          tag: 'Connect 4',
          primaryColor: AppTheme.mintGreen,
          gradient: const [Color(0xFF2EC4B6), Color(0xFF20A396)],
          onTap: () => _open(
            LevelSelectionScreen(language: 'en', grade: _grade),
          ),
        ),
        _buildSubjectCard(
          title: 'Math (Primary 4)',
          subtitle:
              'الرياضيات - الصف الرابع\nالجمع والطرح والضرب والقسمة والكسور',
          flagEmoji: '🧮',
          tag: 'Math • رابعة ابتدائي',
          primaryColor: AppTheme.primaryBlue,
          gradient: const [Color(0xFF4EA8DE), Color(0xFF2563EB)],
          onTap: () => _open(
            LevelSelectionScreen(language: 'math', grade: _grade),
          ),
        ),
        _buildSubjectCard(
          title: 'Science (Primary 4)',
          subtitle: 'العلوم - الصف الرابع\nالتكيف والمواطن والطاقة والحركة',
          flagEmoji: '🔬',
          tag: 'Science • رابعة ابتدائي',
          primaryColor: AppTheme.purpleFun,
          gradient: const [Color(0xFF9B5DE5), Color(0xFF7209B7)],
          onTap: () => _open(
            LevelSelectionScreen(language: 'science', grade: _grade),
          ),
        ),
        _buildSubjectCard(
          title: 'ICT (Primary 4)',
          subtitle:
              'تكنولوجيا المعلومات والاتصالات\nالحاسوب والشبكات والأمان والبرمجة',
          flagEmoji: '💻',
          tag: 'ICT • رابعة ابتدائي',
          primaryColor: AppTheme.primaryBlue,
          gradient: const [Color(0xFF4EA8DE), Color(0xFF2563EB)],
          onTap: () => _open(
            const IctLessonScreen(grade: kGrade4),
          ),
        ),
      ];
    }

    return [
      _buildSubjectCard(
        title: 'لغتي العربية',
        subtitle: 'منهج تواصل - الصف الأول\nكلمات الحروف والمفردات',
        flagEmoji: '🇪🇬',
        tag: 'منهج مصري',
        primaryColor: AppTheme.playfulCoral,
        gradient: const [Color(0xFFFF7E95), Color(0xFFFF5277)],
        onTap: () => _open(
          LevelSelectionScreen(language: 'ar', grade: _grade),
        ),
      ),
      _buildSubjectCard(
        title: 'English (Connect 1)',
        subtitle: 'Primary 1 Curriculum\nVocabulary & Spelling',
        flagEmoji: '🇬🇧',
        tag: 'Connect 1',
        primaryColor: AppTheme.mintGreen,
        gradient: const [Color(0xFF2EC4B6), Color(0xFF20A396)],
        onTap: () => _open(
          LevelSelectionScreen(language: 'en', grade: _grade),
        ),
      ),
      _buildSubjectCard(
        title: 'Connect Plus 1',
        subtitle: 'المراجعة النهائية ونماذج الامتحانات',
        flagEmoji: '📘',
        tag: 'Connect Plus 1 • English',
        primaryColor: AppTheme.primaryBlue,
        gradient: const [Color(0xFF4EA8DE), Color(0xFF2563EB)],
        onTap: () => _open(const ConnectPlusGrade1Screen()),
      ),
      _buildSubjectCard(
        title: 'Math (Primary 1)',
        subtitle: 'الماث - الصف الأول الابتدائي\nالعد والجمع والطرح والأنماط',
        flagEmoji: '➕',
        tag: 'Math • أولى ابتدائي',
        primaryColor: AppTheme.primaryBlue,
        gradient: const [Color(0xFF4EA8DE), Color(0xFF2563EB)],
        onTap: () => _open(
          LevelSelectionScreen(language: 'math', grade: _grade),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF2F6FF), Color(0xFFFFF8E8)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final useDashboard =
                  constraints.maxWidth >= 900 && constraints.maxHeight >= 680;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Padding(
                    padding: EdgeInsets.all(
                      constraints.maxWidth < 400 ? 12 : 18,
                    ),
                    child: useDashboard
                        ? _buildWideDashboard()
                        : _buildCompactDashboard(),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCompactDashboard() {
    final subjects = _buildGradeSubjects();
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildTopBar(),
        const SizedBox(height: 14),
        _buildGradeSelector(),
        const SizedBox(height: 16),
        Mascot(message: _mascotMessage),
        const SizedBox(height: 14),
        _buildDailyChallengeCard(),
        if (_mistakeCount > 0) ...[
          const SizedBox(height: 10),
          _buildMistakePracticeCard(),
        ],
        const SizedBox(height: 20),
        Text(
          'اختر المادة الدراسية ($_grade): 📖',
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 14),
        for (int i = 0; i < subjects.length; i++) ...[
          if (i > 0) const SizedBox(height: 14),
          subjects[i],
        ],
        const SizedBox(height: 22),
        _buildRevisionCard(),
        const SizedBox(height: 12),
        _buildWrittenExamCard(),
        const SizedBox(height: 12),
        _buildQuickActions(),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildWideDashboard() {
    final subjects = _buildGradeSubjects();
    return Column(
      children: [
        _buildTopBar(),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildGradeSelector()),
            const SizedBox(width: 16),
            Expanded(child: Mascot(message: _mascotMessage, size: 54)),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'اختر المادة الدراسية ($_grade): 📖',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: GridView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: subjects.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.3,
                        ),
                        itemBuilder: (_, index) => subjects[index],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 330,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildDailyChallengeCard(),
                      if (_mistakeCount > 0) ...[
                        const SizedBox(height: 10),
                        _buildMistakePracticeCard(),
                      ],
                      const SizedBox(height: 12),
                      _buildRevisionCard(),
                      const SizedBox(height: 10),
                      _buildWrittenExamCard(),
                      const SizedBox(height: 16),
                      _buildQuickActions(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _buildQuickCard(
            emoji: '📝',
            label: 'الاختبارات',
            color: AppTheme.primaryBlue,
            onTap: () => _open(ExamScreen(grade: _grade, term: 'الترم الأول')),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildQuickCard(
            emoji: '🏅',
            label: 'جوائزي',
            color: AppTheme.purpleFun,
            onTap: () => _open(const BadgesScreen()),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildQuickCard(
            emoji: '👨‍👩‍👧',
            label: 'ولي الأمر',
            color: Colors.orange,
            onTap: () => _open(ProgressReportScreen(grade: _grade)),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyChallengeCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ListTile(
        leading: const Text('🎯', style: TextStyle(fontSize: 32)),
        title: Text(
          _dailyDone
              ? 'أنهيت تحدي اليوم بنجاح!'
              : 'تحدي اليوم السريع (5 أسئلة)',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          _dailyDone
              ? 'يمكنك إعادة المحاولة أو العودة غداً لمكافأة يومية جديدة'
              : 'أكمل التحدي في $_grade واحصل على نجوم إضافية',
        ),
        trailing: FilledButton(
          onPressed: () => _open(DailyChallengeScreen(grade: _grade)),
          child: Text(_dailyDone ? 'إعادة' : 'ابدأ'),
        ),
      ),
    );
  }

  Widget _buildMistakePracticeCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ListTile(
        leading: const Text('🛠️', style: TextStyle(fontSize: 30)),
        title: Text(
          'مراجعة الأخطاء ($_mistakeCount)',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle:
            const Text('تدرّب على الكلمات والمفاهيم التي أخطأت فيها سابقاً'),
        trailing: OutlinedButton(
          onPressed: () async {
            final words =
                await DailyChallengeService.getMistakeWordsForGrade(_grade);
            if (!mounted || words.isEmpty) return;
            await _open(MistakePracticeScreen(grade: _grade, words: words));
          },
          child: const Text('مراجعة'),
        ),
      ),
    );
  }

  Widget _buildGradeSelector() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.school_rounded, color: AppTheme.primaryBlue),
            const SizedBox(width: 8),
            const Text(
              'السنة المختارة:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _grade,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(
                      value: kGrade1,
                      child: Text(kGrade1),
                    ),
                    DropdownMenuItem(
                      value: kGrade4,
                      child: Text(kGrade4),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null && val != _grade) {
                      _changeGrade(val);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.brightYellow.withValues(alpha: 0.4),
          ),
          child: Text(_avatar, style: const TextStyle(fontSize: 28)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            widget.username,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryBlue,
            ),
          ),
        ),
        _chip(
          emoji: '🔥',
          value: '$_streak',
          color: Colors.deepOrange.shade100,
          tooltip: 'أيام متتالية',
        ),
        const SizedBox(width: 8),
        _chip(
          emoji: '⭐',
          value: '$_stars',
          color: AppTheme.brightYellow,
          tooltip: 'نجومك',
        ),
        IconButton(
          tooltip: 'الإعدادات',
          icon: const Icon(Icons.settings_rounded),
          onPressed: () => _open(const SettingsScreen()),
        ),
        IconButton(
          tooltip: 'تسجيل الخروج',
          icon: const Icon(Icons.logout),
          onPressed: _logout,
        ),
      ],
    );
  }

  Widget _chip({
    required String emoji,
    required String value,
    required Color color,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickCard({
    required String emoji,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 36)),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectCard({
    required String title,
    required String subtitle,
    required String flagEmoji,
    required String tag,
    required Color primaryColor,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(
              colors: [Colors.white, primaryColor.withValues(alpha: 0.06)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
                color: primaryColor.withValues(alpha: 0.3), width: 2),
          ),
          child: Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: gradient),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(flagEmoji, style: const TextStyle(fontSize: 36)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          fontSize: 12,
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                          height: 1.3),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  color: primaryColor, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}
