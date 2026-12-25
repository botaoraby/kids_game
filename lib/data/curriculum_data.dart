import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/word_item.dart';

class ExamQuestion {
  final String id;
  final String grade;
  final String term;
  final String examType; // 'monthly' | 'midterm' | 'final' | 'any'
  final String subject; // 'English' | 'Arabic' | 'Math' | 'Science'
  final String difficulty; // 'easy' | 'medium' | 'hard'
  final String
      governorate; // a governorate name, or 'الكل' for every governorate
  final String questionText;
  final List<String> choices;
  final int correctIndex;
  final String explanation;
  final int? clockHour;
  final int? clockMinute;

  const ExamQuestion({
    required this.id,
    required this.grade,
    required this.term,
    required this.examType,
    this.subject = 'English',
    this.difficulty = 'medium',
    required this.governorate,
    required this.questionText,
    required this.choices,
    required this.correctIndex,
    required this.explanation,
    this.clockHour,
    this.clockMinute,
  });

  static const String grade1Name = 'الصف الأول الابتدائي';
  static const String grade4Name = 'الصف الرابع الابتدائي';
  static const String term1Name = 'الترم الأول';
  static const String term2Name = 'الترم الثاني';

  static const List<String> subjects = [
    'Math',
    'English',
    'Arabic',
    'Science',
    'ICT',
  ];
  static const List<String> examTypes = ['monthly', 'midterm', 'final'];
  static const List<String> difficulties = ['easy', 'medium', 'hard'];

  /// Builds a question from one entry of a subject file in
  /// `assets/data/exams/`. Only `question`, `choices`, `grade` and `term`
  /// are required; everything else has a default (see docs/ADDING_QUESTIONS.md).
  ///
  /// Throws a [FormatException] describing the first problem found.
  factory ExamQuestion.fromJson(
    Map<String, dynamic> json, {
    required String subject,
    required String fallbackId,
  }) {
    final question = _text(json['question']);
    if (question.isEmpty) {
      throw const FormatException('"question" is missing');
    }

    final rawChoices = json['choices'];
    if (rawChoices is! List || rawChoices.length < 2) {
      throw const FormatException(
          '"choices" must be a list of at least 2 answers');
    }
    final choices = [for (final c in rawChoices) c.toString().trim()];
    if (choices.any((c) => c.isEmpty)) {
      throw const FormatException('"choices" contains an empty answer');
    }
    if (choices.toSet().length != choices.length) {
      throw const FormatException('"choices" contains the same answer twice');
    }

    final correctIndex = json['correctIndex'] ?? 0;
    if (correctIndex is! int ||
        correctIndex < 0 ||
        correctIndex >= choices.length) {
      throw FormatException(
        '"correctIndex" must be a number from 0 to ${choices.length - 1}',
      );
    }

    final examType = _text(json['examType'], 'any');
    if (examType != 'any' && !examTypes.contains(examType)) {
      throw FormatException(
        '"examType" must be one of ${examTypes.join(', ')} (or left out), got "$examType"',
      );
    }

    final difficulty = _text(json['difficulty'], 'medium');
    if (!difficulties.contains(difficulty)) {
      throw FormatException(
        '"difficulty" must be one of ${difficulties.join(', ')}, got "$difficulty"',
      );
    }

    final rawClockHour = json['clockHour'];
    final rawClockMinute = json['clockMinute'];
    int? clockHour;
    int? clockMinute;
    if (rawClockHour != null || rawClockMinute != null) {
      if (rawClockHour is! int ||
          rawClockHour < 1 ||
          rawClockHour > 12 ||
          rawClockMinute is! int ||
          rawClockMinute < 0 ||
          rawClockMinute > 59) {
        throw const FormatException(
          '"clockHour" must be 1-12 and "clockMinute" must be 0-59',
        );
      }
      clockHour = rawClockHour;
      clockMinute = rawClockMinute;
    }

    return ExamQuestion(
      id: _text(json['id'], fallbackId),
      grade: _parseGrade(json['grade']),
      term: _parseTerm(json['term']),
      examType: examType,
      subject: subject,
      difficulty: difficulty,
      governorate: _text(json['governorate'], 'الكل'),
      questionText: question,
      choices: choices,
      correctIndex: correctIndex,
      explanation: _text(json['explanation']),
      clockHour: clockHour,
      clockMinute: clockMinute,
    );
  }

  static String _text(Object? value, [String fallback = '']) {
    final s = value?.toString().trim() ?? '';
    return s.isEmpty ? fallback : s;
  }

  static String _parseGrade(Object? value) {
    final s = _text(value);
    if (s == '1' || s == grade1Name) return grade1Name;
    if (s == '4' || s == grade4Name) return grade4Name;
    throw FormatException('"grade" must be 1 or 4, got "$s"');
  }

  static String _parseTerm(Object? value) {
    final s = _text(value);
    if (s == '1' || s == term1Name) return term1Name;
    if (s == '2' || s == term2Name) return term2Name;
    throw FormatException('"term" must be 1 or 2, got "$s"');
  }
}

// الهيكل: الصف -> الترم -> المادة -> قائمة الكلمات
final Map<String, Map<String, Map<String, List<WordItem>>>> egyptCurriculum = {
  'الصف الأول الابتدائي': {
    'الترم الأول': {
      'English (Connect 1)': const [
        WordItem(
          id: 'g1_t1_en_1',
          word: 'HELLO',
          plainWord: 'HELLO',
          translation: 'مرحباً',
          hint: 'Greeting when you meet someone',
          emoji: '👋',
          missingIndex: 1,
          options: ['E', 'A', 'I', 'O'],
          category: 'Greetings',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g1_t1_en_2',
          word: 'PENCIL',
          plainWord: 'PENCIL',
          translation: 'قلم رصاص',
          hint: 'Used for writing and drawing',
          emoji: '✏️',
          missingIndex: 2,
          options: ['N', 'M', 'R', 'L'],
          category: 'School Tools',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g1_t1_en_3',
          word: 'APPLE',
          plainWord: 'APPLE',
          translation: 'تفاحة',
          hint: 'Red or green healthy fruit',
          emoji: '🍎',
          missingIndex: 0,
          options: ['A', 'E', 'O', 'U'],
          category: 'Food',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g1_t1_en_4',
          word: 'FATHER',
          plainWord: 'FATHER',
          translation: 'أب',
          hint: 'Male parent in the family',
          emoji: '👨',
          missingIndex: 2,
          options: ['T', 'D', 'R', 'S'],
          category: 'Family',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g1_t1_en_5',
          word: 'BOOK',
          plainWord: 'BOOK',
          translation: 'كتاب',
          hint: 'We read stories in it',
          emoji: '📖',
          missingIndex: 1,
          options: ['O', 'A', 'U', 'E'],
          category: 'School Tools',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g1_t1_en_6',
          word: 'BAG',
          plainWord: 'BAG',
          translation: 'حقيبة',
          hint: 'We carry our books in it',
          emoji: '🎒',
          missingIndex: 1,
          options: ['A', 'E', 'O', 'I'],
          category: 'School Tools',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g1_t1_en_7',
          word: 'DOG',
          plainWord: 'DOG',
          translation: 'كلب',
          hint: 'A friendly pet that says woof',
          emoji: '🐶',
          missingIndex: 1,
          options: ['O', 'A', 'U', 'I'],
          category: 'Animals',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g1_t1_en_8',
          word: 'MOTHER',
          plainWord: 'MOTHER',
          translation: 'أم',
          hint: 'Your mom is your...',
          emoji: '👩',
          missingIndex: 1,
          options: ['O', 'A', 'U', 'E'],
          category: 'Family',
          language: 'en',
          unit: 'Term 1',
        ),
      ],
      'اللغة العربية': const [
        WordItem(
          id: 'g1_t1_ar_1',
          word: 'بَاب',
          plainWord: 'باب',
          translation: 'Door',
          hint: 'نفتحه لندخل الغرفة',
          emoji: '🚪',
          missingIndex: 1,
          options: ['ا', 'و', 'ي', 'ب'],
          category: 'البيت',
          language: 'ar',
          unit: 'الترم الأول',
        ),
        WordItem(
          id: 'g1_t1_ar_2',
          word: 'قَلَم',
          plainWord: 'قلم',
          translation: 'Pen',
          hint: 'نكتب به في الكراس',
          emoji: '🖊️',
          missingIndex: 1,
          options: ['ل', 'م', 'ن', 'ر'],
          category: 'الأدوات',
          language: 'ar',
          unit: 'الترم الأول',
        ),
        WordItem(
          id: 'g1_t1_ar_3',
          word: 'كِتَاب',
          plainWord: 'كتاب',
          translation: 'Book',
          hint: 'نقرأ فيه القصص والدروس',
          emoji: '📖',
          missingIndex: 2,
          options: ['ا', 'و', 'ي', 'ب'],
          category: 'الأدوات',
          language: 'ar',
          unit: 'الترم الأول',
        ),
        WordItem(
          id: 'g1_t1_ar_4',
          word: 'بَيْت',
          plainWord: 'بيت',
          translation: 'House',
          hint: 'نسكن فيه مع أسرتنا',
          emoji: '🏠',
          missingIndex: 1,
          options: ['ي', 'ب', 'ت', 'ن'],
          category: 'البيت',
          language: 'ar',
          unit: 'الترم الأول',
        ),
        WordItem(
          id: 'g1_t1_ar_5',
          word: 'شَمْس',
          plainWord: 'شمس',
          translation: 'Sun',
          hint: 'تضيء السماء في النهار',
          emoji: '☀️',
          missingIndex: 1,
          options: ['م', 'س', 'ن', 'ش'],
          category: 'الطبيعة',
          language: 'ar',
          unit: 'الترم الأول',
        ),
        WordItem(
          id: 'g1_t1_ar_6',
          word: 'قَمَر',
          plainWord: 'قمر',
          translation: 'Moon',
          hint: 'يظهر في السماء ليلاً',
          emoji: '🌙',
          missingIndex: 2,
          options: ['ر', 'ز', 'د', 'ن'],
          category: 'الطبيعة',
          language: 'ar',
          unit: 'الترم الأول',
        ),
        WordItem(
          id: 'g1_t1_ar_7',
          word: 'وَرْدَة',
          plainWord: 'وردة',
          translation: 'Rose',
          hint: 'زهرة جميلة رائحتها طيبة',
          emoji: '🌹',
          missingIndex: 1,
          options: ['ر', 'ز', 'د', 'ن'],
          category: 'الطبيعة',
          language: 'ar',
          unit: 'الترم الأول',
        ),
        WordItem(
          id: 'g1_t1_ar_8',
          word: 'أَرْنَب',
          plainWord: 'أرنب',
          translation: 'Rabbit',
          hint: 'حيوان له أذنان طويلتان',
          emoji: '🐰',
          missingIndex: 2,
          options: ['ن', 'م', 'ب', 'ت'],
          category: 'الحيوانات',
          language: 'ar',
          unit: 'الترم الأول',
        ),
      ],
      'Math (Primary 1)': const [
        WordItem(
          id: 'g1_t1_m_1',
          word: '3+2=5',
          plainWord: '3+2=5',
          translation: 'جمع عددين: 3 + 2 = 5',
          hint: 'Count 3 apples then add 2 more',
          emoji: '➕',
          missingIndex: 4,
          options: ['5', '4', '6', '2'],
          category: 'Addition',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g1_t1_m_2',
          word: '7-3=4',
          plainWord: '7-3=4',
          translation: 'طرح عددين: 7 - 3 = 4',
          hint: 'Start at 7 and jump back 3 steps',
          emoji: '➖',
          missingIndex: 4,
          options: ['4', '5', '3', '10'],
          category: 'Subtraction',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g1_t1_m_3',
          word: '2468',
          plainWord: '2468',
          translation: 'عد بالقفز بمقدار 2: 2, 4, 6, 8',
          hint: 'Skip counting by 2s',
          emoji: '🔢',
          missingIndex: 3,
          options: ['8', '7', '9', '10'],
          category: 'Patterns',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g1_t1_m_4',
          word: '9>6',
          plainWord: '9>6',
          translation: 'مقارنة الأعداد: 9 أكبر من 6',
          hint: 'Which number is bigger?',
          emoji: '⚖️',
          missingIndex: 1,
          options: ['>', '<', '=', '+'],
          category: 'Comparison',
          language: 'en',
          unit: 'Term 1',
        ),
      ],
    },
    'الترم الثاني': {
      'English (Connect 1)': const [
        WordItem(
          id: 'g1_t2_en_1',
          word: 'SISTER',
          plainWord: 'SISTER',
          translation: 'أخت',
          hint: 'Female sibling in the family',
          emoji: '👧',
          missingIndex: 1,
          options: ['I', 'E', 'A', 'O'],
          category: 'Family',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g1_t2_en_2',
          word: 'YELLOW',
          plainWord: 'YELLOW',
          translation: 'أصفر',
          hint: 'Bright color like the sun',
          emoji: '🟡',
          missingIndex: 3,
          options: ['L', 'R', 'N', 'T'],
          category: 'Colors',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g1_t2_en_3',
          word: 'WATER',
          plainWord: 'WATER',
          translation: 'ماء',
          hint: 'We drink it every day',
          emoji: '💧',
          missingIndex: 1,
          options: ['A', 'E', 'O', 'I'],
          category: 'Nature',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g1_t2_en_4',
          word: 'RABBIT',
          plainWord: 'RABBIT',
          translation: 'أرنب',
          hint: 'Fast animal with long ears',
          emoji: '🐇',
          missingIndex: 2,
          options: ['B', 'P', 'D', 'T'],
          category: 'Animals',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g1_t2_en_5',
          word: 'BLUE',
          plainWord: 'BLUE',
          translation: 'أزرق',
          hint: 'The color of the sky',
          emoji: '🔵',
          missingIndex: 2,
          options: ['U', 'O', 'A', 'I'],
          category: 'Colors',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g1_t2_en_6',
          word: 'GREEN',
          plainWord: 'GREEN',
          translation: 'أخضر',
          hint: 'The color of grass',
          emoji: '🟢',
          missingIndex: 1,
          options: ['R', 'L', 'N', 'T'],
          category: 'Colors',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g1_t2_en_7',
          word: 'FISH',
          plainWord: 'FISH',
          translation: 'سمكة',
          hint: 'It swims in the water',
          emoji: '🐟',
          missingIndex: 1,
          options: ['I', 'E', 'A', 'O'],
          category: 'Animals',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g1_t2_en_8',
          word: 'BIRD',
          plainWord: 'BIRD',
          translation: 'طائر',
          hint: 'It has wings and can fly',
          emoji: '🐦',
          missingIndex: 2,
          options: ['R', 'L', 'N', 'D'],
          category: 'Animals',
          language: 'en',
          unit: 'Term 2',
        ),
      ],
      'اللغة العربية': const [
        WordItem(
          id: 'g1_t2_ar_1',
          word: 'جَمَل',
          plainWord: 'جمل',
          translation: 'Camel',
          hint: 'يعيش في الصحراء',
          emoji: '🐪',
          missingIndex: 2,
          options: ['ل', 'م', 'ن', 'ر'],
          category: 'الحيوانات',
          language: 'ar',
          unit: 'الترم الثاني',
        ),
        WordItem(
          id: 'g1_t2_ar_2',
          word: 'سَمَكَة',
          plainWord: 'سمكة',
          translation: 'Fish',
          hint: 'تعيش في الماء',
          emoji: '🐟',
          missingIndex: 2,
          options: ['ك', 'ق', 'ل', 'م'],
          category: 'الحيوانات',
          language: 'ar',
          unit: 'الترم الثاني',
        ),
        WordItem(
          id: 'g1_t2_ar_3',
          word: 'تُفَّاحَة',
          plainWord: 'تفاحة',
          translation: 'Apple',
          hint: 'فاكهة حمراء لذيذة',
          emoji: '🍎',
          missingIndex: 2,
          options: ['ا', 'و', 'ي', 'ه'],
          category: 'الطعام',
          language: 'ar',
          unit: 'الترم الثاني',
        ),
        WordItem(
          id: 'g1_t2_ar_4',
          word: 'مَاء',
          plainWord: 'ماء',
          translation: 'Water',
          hint: 'نشربه كل يوم',
          emoji: '💧',
          missingIndex: 1,
          options: ['ا', 'و', 'ي', 'ه'],
          category: 'الطبيعة',
          language: 'ar',
          unit: 'الترم الثاني',
        ),
        WordItem(
          id: 'g1_t2_ar_5',
          word: 'نَجْمَة',
          plainWord: 'نجمة',
          translation: 'Star',
          hint: 'تلمع في السماء ليلاً',
          emoji: '⭐',
          missingIndex: 2,
          options: ['م', 'ن', 'ب', 'ت'],
          category: 'الطبيعة',
          language: 'ar',
          unit: 'الترم الثاني',
        ),
        WordItem(
          id: 'g1_t2_ar_6',
          word: 'كُرَة',
          plainWord: 'كرة',
          translation: 'Ball',
          hint: 'نلعب بها مع أصدقائنا',
          emoji: '⚽',
          missingIndex: 1,
          options: ['ر', 'ز', 'د', 'ن'],
          category: 'الألعاب',
          language: 'ar',
          unit: 'الترم الثاني',
        ),
        WordItem(
          id: 'g1_t2_ar_7',
          word: 'حَقِيبَة',
          plainWord: 'حقيبة',
          translation: 'Bag',
          hint: 'نضع فيها كتبنا',
          emoji: '🎒',
          missingIndex: 2,
          options: ['ي', 'ا', 'و', 'ب'],
          category: 'المدرسة',
          language: 'ar',
          unit: 'الترم الثاني',
        ),
        WordItem(
          id: 'g1_t2_ar_8',
          word: 'فَرَاشَة',
          plainWord: 'فراشة',
          translation: 'Butterfly',
          hint: 'حشرة جميلة لها أجنحة ملونة',
          emoji: '🦋',
          missingIndex: 2,
          options: ['ا', 'و', 'ي', 'ه'],
          category: 'الحيوانات',
          language: 'ar',
          unit: 'الترم الثاني',
        ),
      ],
      'Math (Primary 1)': const [
        WordItem(
          id: 'g1_t2_m_1',
          word: '8+6=14',
          plainWord: '8+6=14',
          translation: 'جمع حتى 20: 8 + 6 = 14',
          hint: 'Make 10 first: 8 + 2 + 4 = 14',
          emoji: '🧠',
          missingIndex: 5,
          options: ['4', '2', '5', '3'],
          category: 'Addition to 20',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g1_t2_m_2',
          word: '15-7=8',
          plainWord: '15-7=8',
          translation: 'طرح ضمن 20: 15 - 7 = 8',
          hint: '8 + 7 = 15',
          emoji: '➖',
          missingIndex: 5,
          options: ['8', '7', '9', '6'],
          category: 'Subtraction to 20',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g1_t2_m_3',
          word: '10203040',
          plainWord: '10203040',
          translation: 'العد بالعشرات: 10, 20, 30, 40',
          hint: 'Count by tens',
          emoji: '🔟',
          missingIndex: 6,
          options: ['4', '3', '5', '6'],
          category: 'Tens',
          language: 'en',
          unit: 'Term 2',
        ),
      ],
    },
  },
  'الصف الرابع الابتدائي': {
    'الترم الأول': {
      'اللغة العربية': const [
        WordItem(
          id: 'g4_t1_ar_1',
          word: 'نِيل',
          plainWord: 'نيل',
          translation: 'Nile River',
          hint: 'نهر عظيم يجري في مصر',
          emoji: '🌊',
          missingIndex: 1,
          options: ['ي', 'ا', 'و', 'ب'],
          category: 'الوطن',
          language: 'ar',
          unit: 'الترم الأول',
        ),
        WordItem(
          id: 'g4_t1_ar_2',
          word: 'مِصْر',
          plainWord: 'مصر',
          translation: 'Egypt',
          hint: 'وطننا الحبيب في شمال شرق أفريقيا',
          emoji: '🇪🇬',
          missingIndex: 1,
          options: ['ص', 'س', 'ض', 'ط'],
          category: 'الوطن',
          language: 'ar',
          unit: 'الترم الأول',
        ),
        WordItem(
          id: 'g4_t1_ar_3',
          word: 'تَعَاوُن',
          plainWord: 'تعاون',
          translation: 'Cooperation',
          hint: 'عمل الناس معاً لتحقيق هدف مشترك',
          emoji: '🤝',
          missingIndex: 2,
          options: ['ا', 'و', 'ي', 'ه'],
          category: 'القيم',
          language: 'ar',
          unit: 'الترم الأول',
        ),
        WordItem(
          id: 'g4_t1_ar_4',
          word: 'مَوْهِبَة',
          plainWord: 'موهبة',
          translation: 'Talent',
          hint: 'قدرة مميزة يتميز بها الإنسان',
          emoji: '🎨',
          missingIndex: 2,
          options: ['و', 'ا', 'ي', 'ه'],
          category: 'القدرات',
          language: 'ar',
          unit: 'الترم الأول',
        ),
      ],
      'English (Connect 4)': const [
        WordItem(
          id: 'g4_t1_en_1',
          word: 'DIGESTIVE',
          plainWord: 'DIGESTIVE',
          translation: 'الجهاز الهضمي',
          hint: 'System that digests food in the body',
          emoji: '🥗',
          missingIndex: 3,
          options: ['E', 'A', 'I', 'O'],
          category: 'Science',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g4_t1_en_2',
          word: 'RESPIRATORY',
          plainWord: 'RESPIRATORY',
          translation: 'الجهاز التنفسي',
          hint: 'System that helps us breathe air',
          emoji: '🫁',
          missingIndex: 4,
          options: ['I', 'E', 'A', 'U'],
          category: 'Science',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g4_t1_en_3',
          word: 'WATERMELON',
          plainWord: 'WATERMELON',
          translation: 'بطيخ',
          hint: 'Big green fruit with sweet red inside',
          emoji: '🍉',
          missingIndex: 5,
          options: ['M', 'N', 'W', 'L'],
          category: 'Food',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g4_t1_en_4',
          word: 'ECOSYSTEM',
          plainWord: 'ECOSYSTEM',
          translation: 'نظام بيئي',
          hint: 'Living things and environment together',
          emoji: '🌿',
          missingIndex: 3,
          options: ['S', 'C', 'Z', 'T'],
          category: 'Nature',
          language: 'en',
          unit: 'Term 1',
        ),
      ],
      'Math (Primary 4)': const [
        WordItem(
          id: 'g4_t1_m_1',
          word: '45+37=82',
          plainWord: '45+37=82',
          translation: 'جمع عددين: 45 + 37 = 82',
          hint: 'Add ones: 5 + 7 = 12, then tens: 40 + 30 + 12 = 82',
          emoji: '🧮',
          missingIndex: 6,
          options: ['8', '7', '9', '6'],
          category: 'Addition',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g4_t1_m_2',
          word: '6x7=42',
          plainWord: '6x7=42',
          translation: 'جدول الضرب: 6 × 7 = 42',
          hint: 'Six groups of seven',
          emoji: '✖️',
          missingIndex: 4,
          options: ['4', '3', '5', '6'],
          category: 'Multiplication',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g4_t1_m_3',
          word: '90-46=44',
          plainWord: '90-46=44',
          translation: 'الطرح بإعادة التسمية: 90 - 46 = 44',
          hint: '90 - 40 = 50, then 50 - 6 = 44',
          emoji: '➖',
          missingIndex: 6,
          options: ['4', '5', '3', '6'],
          category: 'Subtraction',
          language: 'en',
          unit: 'Term 1',
        ),
      ],
      'Science (Primary 4)': const [
        WordItem(
          id: 'g4_t1_s_1',
          word: 'ADAPTATION',
          plainWord: 'ADAPTATION',
          translation: 'التكيف',
          hint: 'Characteristic that helps living things survive',
          emoji: '🦎',
          missingIndex: 2,
          options: ['A', 'E', 'O', 'I'],
          category: 'Adaptation',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g4_t1_s_2',
          word: 'HABITAT',
          plainWord: 'HABITAT',
          translation: 'الموطن الطبيعي',
          hint: 'Environment where an organism lives',
          emoji: '🏜️',
          missingIndex: 2,
          options: ['B', 'P', 'D', 'T'],
          category: 'Habitats',
          language: 'en',
          unit: 'Term 1',
        ),
        WordItem(
          id: 'g4_t1_s_3',
          word: 'CAMOUFLAGE',
          plainWord: 'CAMOUFLAGE',
          translation: 'التخفي',
          hint: 'Blending with surroundings to hide',
          emoji: '🦉',
          missingIndex: 2,
          options: ['M', 'N', 'L', 'R'],
          category: 'Survival',
          language: 'en',
          unit: 'Term 1',
        ),
      ],
    },
    'الترم الثاني': {
      'اللغة العربية': const [
        WordItem(
          id: 'g4_t2_ar_1',
          word: 'طَاقَة',
          plainWord: 'طاقة',
          translation: 'Energy',
          hint: 'القدرة على بذل شغل مثل الطاقة الشمسية',
          emoji: '☀️',
          missingIndex: 1,
          options: ['ا', 'و', 'ي', 'ه'],
          category: 'البيئة والطاقة',
          language: 'ar',
          unit: 'الترم الثاني',
        ),
        WordItem(
          id: 'g4_t2_ar_2',
          word: 'تُرَاث',
          plainWord: 'تراث',
          translation: 'Heritage',
          hint: 'ما تركه الأجداد من آثار وعادات',
          emoji: '🏺',
          missingIndex: 2,
          options: ['ا', 'و', 'ي', 'ه'],
          category: 'التراث',
          language: 'ar',
          unit: 'الترم الثاني',
        ),
        WordItem(
          id: 'g4_t2_ar_3',
          word: 'اِبْتِكَار',
          plainWord: 'ابتكار',
          translation: 'Innovation',
          hint: 'إيجاد فكرة أو وسيلة جديدة مفيدة',
          emoji: '💡',
          missingIndex: 4,
          options: ['ا', 'و', 'ي', 'ه'],
          category: 'العلوم والابتكار',
          language: 'ar',
          unit: 'الترم الثاني',
        ),
      ],
      'English (Connect 4)': const [
        WordItem(
          id: 'g4_t2_en_1',
          word: 'ELECTRICITY',
          plainWord: 'ELECTRICITY',
          translation: 'كهرباء',
          hint: 'Energy that lights lamps and runs devices',
          emoji: '⚡',
          missingIndex: 6,
          options: ['I', 'E', 'A', 'O'],
          category: 'Energy',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g4_t2_en_2',
          word: 'AGRICULTURE',
          plainWord: 'AGRICULTURE',
          translation: 'زراعة',
          hint: 'Farming and growing crops on land',
          emoji: '🌾',
          missingIndex: 4,
          options: ['C', 'K', 'S', 'G'],
          category: 'Farming',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g4_t2_en_3',
          word: 'TOURISM',
          plainWord: 'TOURISM',
          translation: 'سياحة',
          hint: 'Traveling to visit interesting places',
          emoji: '🧳',
          missingIndex: 3,
          options: ['R', 'N', 'M', 'L'],
          category: 'Travel',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g4_t2_en_4',
          word: 'ENVIRONMENT',
          plainWord: 'ENVIRONMENT',
          translation: 'البيئة',
          hint: 'Everything around us in nature',
          emoji: '🌍',
          missingIndex: 5,
          options: ['O', 'A', 'U', 'E'],
          category: 'Nature',
          language: 'en',
          unit: 'Term 2',
        ),
      ],
      'Math (Primary 4)': const [
        WordItem(
          id: 'g4_t2_m_1',
          word: '24/4=6',
          plainWord: '24/4=6',
          translation: 'القسمة: 24 ÷ 4 = 6',
          hint: '24 divided into 4 equal groups',
          emoji: '➗',
          missingIndex: 5,
          options: ['6', '8', '4', '5'],
          category: 'Division',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g4_t2_m_2',
          word: '8x9=72',
          plainWord: '8x9=72',
          translation: 'جدول الضرب: 8 × 9 = 72',
          hint: 'Eight nines make 72',
          emoji: '✖️',
          missingIndex: 4,
          options: ['7', '6', '8', '9'],
          category: 'Multiplication',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g4_t2_m_3',
          word: '1/2+1/2=1',
          plainWord: '1/2+1/2=1',
          translation: 'الكسور: نصف + نصف = 1 صحيح',
          hint: 'Two halves make one whole',
          emoji: '🥧',
          missingIndex: 8,
          options: ['1', '2', '1/4', '3/2'],
          category: 'Fractions',
          language: 'en',
          unit: 'Term 2',
        ),
      ],
      'Science (Primary 4)': const [
        WordItem(
          id: 'g4_t2_s_1',
          word: 'SOLAR',
          plainWord: 'SOLAR',
          translation: 'شمسي',
          hint: 'Energy coming from the sun',
          emoji: '☀️',
          missingIndex: 2,
          options: ['L', 'R', 'N', 'T'],
          category: 'Energy',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g4_t2_s_2',
          word: 'GRAVITY',
          plainWord: 'GRAVITY',
          translation: 'الجاذبية',
          hint: 'Force that pulls objects toward Earth',
          emoji: '🍎',
          missingIndex: 2,
          options: ['A', 'E', 'O', 'I'],
          category: 'Forces',
          language: 'en',
          unit: 'Term 2',
        ),
        WordItem(
          id: 'g4_t2_s_3',
          word: 'FRICTION',
          plainWord: 'FRICTION',
          translation: 'الاحتكاك',
          hint: 'Force that slows moving objects down',
          emoji: '🛑',
          missingIndex: 2,
          options: ['I', 'E', 'A', 'U'],
          category: 'Motion',
          language: 'en',
          unit: 'Term 2',
        ),
      ],
    },
  },
};

/// All exam questions. Filled by [CurriculumData.loadExams] from the JSON files
/// in `assets/data/exams/` (one file per subject) when the app starts.
List<ExamQuestion> egyptGovernorateExams = [];

class CurriculumData {
  static List<String> get grades => egyptCurriculum.keys.toList();

  static List<String> get terms => const ['الترم الأول', 'الترم الثاني'];

  static List<String> get governorates => const [
        'الكل',
        'القاهرة',
        'الجيزة',
        'الإسكندرية',
        'الدقهلية',
      ];

  /// Folder that holds one JSON file of questions per subject.
  static const String examsAssetDir = 'assets/data/exams/';

  /// Problems found while loading the question files (empty when all is well).
  static final List<String> examLoadErrors = [];

  /// Loads every `*.json` file in [examsAssetDir] into [egyptGovernorateExams].
  /// A bad question is skipped and reported in [examLoadErrors]; the rest still load.
  static Future<void> loadExams({AssetBundle? bundle}) async {
    final assets = bundle ?? rootBundle;
    examLoadErrors.clear();
    final loaded = <ExamQuestion>[];
    final seenIds = <String>{};

    try {
      final manifest = await AssetManifest.loadFromAssetBundle(assets);
      final files = manifest
          .listAssets()
          .where((p) => p.startsWith(examsAssetDir) && p.endsWith('.json'))
          .toList()
        ..sort();
      for (final path in files) {
        final fileName = path.substring(examsAssetDir.length);
        final raw = await assets.loadString(path);
        final questions =
            parseExamFile(raw, fileName: fileName, errors: examLoadErrors);
        for (final q in questions) {
          if (seenIds.add(q.id)) {
            loaded.add(q);
          } else {
            examLoadErrors.add('$fileName: duplicate id "${q.id}" (skipped)');
          }
        }
      }
    } catch (e) {
      examLoadErrors.add('could not read the exam files: $e');
    }

    for (final problem in examLoadErrors) {
      debugPrint('Exam data: $problem');
    }
    egyptGovernorateExams = loaded;
  }

  /// Parses the text of one subject file. Invalid entries are skipped and
  /// described in [errors].
  static List<ExamQuestion> parseExamFile(
    String raw, {
    required String fileName,
    List<String>? errors,
  }) {
    final out = <ExamQuestion>[];

    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException catch (e) {
      errors?.add('$fileName: not valid JSON (${e.message})');
      return out;
    }
    if (decoded is! Map<String, dynamic>) {
      errors
          ?.add('$fileName: must be an object with "subject" and "questions"');
      return out;
    }

    final subject = decoded['subject'];
    if (subject is! String || !ExamQuestion.subjects.contains(subject)) {
      errors?.add(
        '$fileName: "subject" must be one of ${ExamQuestion.subjects.join(', ')}',
      );
      return out;
    }
    final items = decoded['questions'];
    if (items is! List) {
      errors?.add('$fileName: "questions" must be a list');
      return out;
    }

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      try {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('each question must be an object');
        }
        out.add(ExamQuestion.fromJson(
          item,
          subject: subject,
          fallbackId: '${subject.toLowerCase()}_${i + 1}',
        ));
      } on FormatException catch (e) {
        errors?.add('$fileName question #${i + 1}: ${e.message}');
      }
    }
    return out;
  }

  static List<String> subjectsFor({
    required String grade,
    required String term,
  }) {
    return egyptCurriculum[grade]?[term]?.keys.toList() ?? const [];
  }

  static List<WordItem> wordsFor({
    required String grade,
    required String term,
    required String subject,
  }) {
    return egyptCurriculum[grade]?[term]?[subject] ?? const [];
  }

  static List<ExamQuestion> getExams({
    required String grade,
    required String term,
    required String examType, // 'monthly' | 'midterm' | 'final'
    String governorate = 'الكل',
    String subject = 'all', // 'all' | 'Math' | 'English' | 'Arabic' | 'Science'
    String difficulty = 'all', // 'all' | 'easy' | 'medium' | 'hard'
  }) {
    final matches = egyptGovernorateExams.where((q) {
      final matchesGrade = q.grade == grade;
      final matchesTerm = q.term == term;
      final matchesType = q.examType == 'any' || q.examType == examType;
      final matchesGov = governorate == 'الكل' ||
          q.governorate == 'الكل' ||
          q.governorate == governorate;
      final matchesSubject = subject == 'all' || q.subject == subject;
      final matchesDiff = difficulty == 'all' || q.difficulty == difficulty;
      return matchesGrade &&
          matchesTerm &&
          matchesType &&
          matchesGov &&
          matchesSubject &&
          matchesDiff;
    }).toList();
    if (subject != 'Arabic') return matches;

    final unique = <ExamQuestion>[];
    final seenTexts = <String>{};
    for (final question in matches) {
      final normalized = _normalizeQuestionText(question.questionText);
      if (normalized.isEmpty || seenTexts.add(normalized)) {
        unique.add(question);
      }
    }
    return unique;
  }

  static String _normalizeQuestionText(String text) {
    final withoutDiacritics = text.replaceAll(RegExp(r'[ًٌٍَُِّْـ]'), '');
    return withoutDiacritics
        .replaceAll(RegExp(r'[؟?!.،,؛;:]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static List<WordItem> get arabicGrade1 => wordsFor(
        grade: 'الصف الأول الابتدائي',
        term: 'الترم الأول',
        subject: 'اللغة العربية',
      );

  static List<WordItem> get englishGrade1 => wordsFor(
        grade: 'الصف الأول الابتدائي',
        term: 'الترم الأول',
        subject: 'English (Connect 1)',
      );

  static List<WordItem> get mathGrade1 => wordsFor(
        grade: 'الصف الأول الابتدائي',
        term: 'الترم الأول',
        subject: 'Math (Primary 1)',
      );

  static List<String> getUnitsForLanguage(String lang) {
    return lang == 'ar'
        ? ['الترم الأول', 'الترم الثاني']
        : ['Term 1', 'Term 2'];
  }

  static List<WordItem> getWordsByUnit(
    String language,
    String unit, {
    String grade = 'الصف الأول الابتدائي',
  }) {
    final normalizedLang = language.toLowerCase();
    final isScience = normalizedLang.contains('science');
    final isMath = !isScience && normalizedLang.contains('math');
    final isEnglish = !isScience && !isMath && normalizedLang.startsWith('en');
    final normalizedTerm = (unit == 'الترم الثاني' || unit == 'Term 2')
        ? 'الترم الثاني'
        : 'الترم الأول';

    final availableSubjects = subjectsFor(grade: grade, term: normalizedTerm);
    final subject = isScience
        ? availableSubjects.firstWhere(
            (s) => s.toLowerCase().contains('science'),
            orElse: () => 'Science (Primary 4)',
          )
        : isMath
            ? availableSubjects.firstWhere(
                (s) => s.toLowerCase().contains('math'),
                orElse: () => grade == 'الصف الرابع الابتدائي'
                    ? 'Math (Primary 4)'
                    : 'Math (Primary 1)',
              )
            : isEnglish
                ? availableSubjects.firstWhere(
                    (s) => s.toLowerCase().contains('english'),
                    orElse: () => grade == 'الصف الرابع الابتدائي'
                        ? 'English (Connect 4)'
                        : 'English (Connect 1)',
                  )
                : availableSubjects.firstWhere(
                    (s) =>
                        !s.toLowerCase().contains('english') &&
                        !s.toLowerCase().contains('math') &&
                        !s.toLowerCase().contains('science'),
                    orElse: () => 'اللغة العربية',
                  );

    return wordsFor(
      grade: grade,
      term: normalizedTerm,
      subject: subject,
    );
  }
}
