import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../widgets/mascot.dart';
import 'auth_screen.dart';
import 'badges_screen.dart';
import 'exam_screen.dart';
import 'level_selection_screen.dart';
import 'progress_report_screen.dart';

const String kGrade1 = 'الصف الأول الابتدائي';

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

  @override
  void initState() {
    super.initState();
    // Progress is stored per child, so select the user before loading it.
    ProgressService.setUser(widget.username);
    _refresh();
  }

  Future<void> _refresh() async {
    final stars = await ProgressService.getStars();
    final streak = await ProgressService.getStreak();
    final avatar = await _authService.getAvatar(widget.username);
    if (!mounted) return;
    setState(() {
      _stars = stars;
      _streak = streak;
      _avatar = avatar;
    });
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    _refresh();
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
  }

  String get _mascotMessage {
    if (_streak >= 2) {
      return 'رائع يا ${widget.username}! تتعلم منذ $_streak أيام متتالية 🔥';
    }
    return 'مرحباً يا ${widget.username}! هيا نلعب ونتعلم كلمات جديدة 🚀';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
              children: [
                _buildTopBar(),
                const SizedBox(height: 18),
                Mascot(message: _mascotMessage),
                const SizedBox(height: 22),
                const Text(
                  'اختر المادة الدراسية: 📖',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 14),
                _buildSubjectCard(
                  title: 'لغتي العربية',
                  subtitle: 'منهج تواصل - الصف الأول\nكلمات الحروف والمفردات',
                  flagEmoji: '🇪🇬',
                  tag: 'منهج مصري',
                  primaryColor: AppTheme.playfulCoral,
                  gradient: const [Color(0xFFFF7E95), Color(0xFFFF5277)],
                  onTap: () => _open(
                    const LevelSelectionScreen(language: 'ar', grade: kGrade1),
                  ),
                ),
                const SizedBox(height: 16),
                _buildSubjectCard(
                  title: 'English (Connect 1)',
                  subtitle: 'Primary 1 Curriculum\nVocabulary & Spelling',
                  flagEmoji: '🇬🇧',
                  tag: 'Connect 1',
                  primaryColor: AppTheme.mintGreen,
                  gradient: const [Color(0xFF2EC4B6), Color(0xFF20A396)],
                  onTap: () => _open(
                    const LevelSelectionScreen(language: 'en', grade: kGrade1),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickCard(
                        emoji: '📝',
                        label: 'الاختبارات',
                        color: AppTheme.primaryBlue,
                        onTap: () => _open(
                          const ExamScreen(grade: kGrade1, term: 'الترم الأول'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickCard(
                        emoji: '🏅',
                        label: 'جوائزي',
                        color: AppTheme.purpleFun,
                        onTap: () => _open(const BadgesScreen()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickCard(
                        emoji: '👨‍👩‍👧',
                        label: 'ولي الأمر',
                        color: Colors.orange,
                        onTap: () => _open(const ProgressReportScreen()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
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
            border: Border.all(color: primaryColor.withValues(alpha: 0.3), width: 2),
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
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.3),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: primaryColor, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}
