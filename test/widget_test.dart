import 'package:flutter_test/flutter_test.dart';
import 'package:kids_grade1_flutter_game/data/curriculum_data.dart';
import 'package:kids_grade1_flutter_game/models/word_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await CurriculumData.loadExams();
  });

  group('Grade 1 curriculum data', () {
    const grade = 'الصف الأول الابتدائي';

    test('has Arabic and English words for both terms', () {
      for (final lang in ['ar', 'en']) {
        for (final unit in CurriculumData.getUnitsForLanguage(lang)) {
          final words = CurriculumData.getWordsByUnit(lang, unit, grade: grade);
          expect(words, isNotEmpty, reason: '$lang / $unit has no words');
        }
      }
    });

    test('every word is playable in the missing-letter game', () {
      final all = <WordItem>[
        for (final terms in egyptCurriculum.values)
          for (final subjects in terms.values)
            for (final words in subjects.values) ...words,
      ];
      for (final w in all) {
        expect(w.missingIndex, lessThan(w.plainWord.length), reason: w.id);
        expect(w.options, contains(w.missingLetter), reason: w.id);
        expect(w.options.toSet().length, w.options.length, reason: w.id);
      }
    });

    test('word ids are unique', () {
      final ids = <String>[
        for (final terms in egyptCurriculum.values)
          for (final subjects in terms.values)
            for (final words in subjects.values) ...words.map((w) => w.id),
      ];
      expect(ids.toSet().length, ids.length);
    });

    test('Grade 1 has exam questions for each exam type', () {
      for (final type in ['monthly', 'midterm', 'final']) {
        final questions = CurriculumData.getExams(
          grade: grade,
          term: 'الترم الأول',
          examType: type,
        );
        final questionsT2 = CurriculumData.getExams(
          grade: grade,
          term: 'الترم الثاني',
          examType: type,
        );
        expect(questions.length + questionsT2.length, greaterThan(0), reason: type);
      }
    });
  });
}
