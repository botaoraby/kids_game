import 'package:shared_preferences/shared_preferences.dart';
import '../data/curriculum_data.dart';
import '../models/word_item.dart';
import 'progress_service.dart';

class DailyChallengeService {
  static const String _keyPrefix = 'daily_challenge_done_';

  static String _todayKey(String grade) {
    final now = DateTime.now();
    final dayStamp =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return '$_keyPrefix${grade}_$dayStamp';
  }

  static Future<bool> isCompletedToday(String grade) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_todayKey(grade)) ?? false;
  }

  static Future<void> markCompletedToday(String grade) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_todayKey(grade), true);
  }

  static List<ExamQuestion> getDailyQuestions(String grade) {
    final now = DateTime.now();
    final daySeed = now.year * 1000 + now.day;

    final pool = egyptGovernorateExams.where((q) => q.grade == grade).toList();
    if (pool.isEmpty) return const [];

    pool.sort((a, b) => a.id.compareTo(b.id));
    final rotated = <ExamQuestion>[];
    for (int i = 0; i < pool.length; i++) {
      rotated.add(pool[(i + daySeed) % pool.length]);
    }
    return rotated.take(5).toList();
  }

  static Future<List<WordItem>> getMistakeWordsForGrade(String grade) async {
    final allWords = <WordItem>[];
    final subjects = grade.contains('الرابع')
        ? const ['ar', 'en', 'math', 'science']
        : const ['ar', 'en', 'math'];

    for (final code in subjects) {
      for (final term in const ['الترم الأول', 'الترم الثاني']) {
        allWords.addAll(
          CurriculumData.getWordsByUnit(code, term, grade: grade),
        );
      }
    }

    final result = <WordItem>[];
    for (final word in allWords) {
      final mistakes = await ProgressService.mistakeCount(word.id);
      if (mistakes > 0) {
        result.add(word);
      }
    }
    return result;
  }
}