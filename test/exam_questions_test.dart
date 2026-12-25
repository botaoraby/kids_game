import 'package:flutter_test/flutter_test.dart';
import 'package:kids_grade1_flutter_game/data/curriculum_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('question files in assets/data/exams', () {
    setUpAll(() async {
      await CurriculumData.loadExams();
    });

    test('load without any problem', () {
      expect(CurriculumData.examLoadErrors, isEmpty);
      expect(egyptGovernorateExams, isNotEmpty);
    });

    test('every subject has questions', () {
      for (final subject in ExamQuestion.subjects) {
        expect(
          egyptGovernorateExams.where((q) => q.subject == subject),
          isNotEmpty,
          reason: subject,
        );
      }
    });

    test('every supported subject has picture-matching vocabulary', () {
      for (final grade in [ExamQuestion.grade1Name, ExamQuestion.grade4Name]) {
        for (final term in [ExamQuestion.term1Name, ExamQuestion.term2Name]) {
          final subjects = grade == ExamQuestion.grade4Name
              ? const ['Arabic', 'English', 'Math', 'Science']
              : const ['Arabic', 'English', 'Math'];
          for (final subject in subjects) {
            expect(
              CurriculumData.getWordsByUnit(subject, term, grade: grade),
              isNotEmpty,
              reason: '$grade / $term / $subject',
            );
          }
        }
      }
    });

    test('final revision has 50 questions per term for supported subjects', () {
      for (final grade in [ExamQuestion.grade1Name, ExamQuestion.grade4Name]) {
        for (final term in [ExamQuestion.term1Name, ExamQuestion.term2Name]) {
          for (final subject in const ['Arabic', 'Math']) {
            expect(
              CurriculumData.getExams(
                grade: grade,
                term: term,
                examType: 'final',
                subject: subject,
              ),
              hasLength(greaterThanOrEqualTo(50)),
              reason: '$grade / $term / $subject',
            );
          }
        }
      }

      for (final term in [ExamQuestion.term1Name, ExamQuestion.term2Name]) {
        expect(
          CurriculumData.getExams(
            grade: ExamQuestion.grade4Name,
            term: term,
            examType: 'final',
            subject: 'Science',
          ),
          hasLength(greaterThanOrEqualTo(50)),
          reason: '${ExamQuestion.grade4Name} / $term / Science',
        );
      }

      expect(
        CurriculumData.getExams(
          grade: ExamQuestion.grade4Name,
          term: ExamQuestion.term1Name,
          examType: 'final',
          subject: 'ICT',
        ),
        hasLength(50),
      );
    });

    test('ids are unique', () {
      final ids = egyptGovernorateExams.map((q) => q.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('grade 1 Arabic final questions have no repeated text', () {
      final questions = CurriculumData.getExams(
        grade: ExamQuestion.grade1Name,
        term: ExamQuestion.term1Name,
        examType: 'final',
        subject: 'Arabic',
      );
      final normalized = questions
          .map((q) => q.questionText
              .replaceAll(RegExp(r'[ًٌٍَُِّْـ]'), '')
              .replaceAll(RegExp(r'[؟?!.،,؛;:]+'), ' ')
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim())
          .toList();
      expect(normalized.toSet().length, normalized.length);
    });

    test('every question has a valid correct answer and distinct choices', () {
      for (final q in egyptGovernorateExams) {
        expect(q.correctIndex, inInclusiveRange(0, q.choices.length - 1),
            reason: q.id);
        expect(q.choices.toSet().length, q.choices.length, reason: q.id);
      }
    });

    test(
        'math finals include pictured clock questions for every grade and term',
        () {
      for (final grade in [ExamQuestion.grade1Name, ExamQuestion.grade4Name]) {
        for (final term in [ExamQuestion.term1Name, ExamQuestion.term2Name]) {
          final clocks = CurriculumData.getExams(
            grade: grade,
            term: term,
            examType: 'final',
            subject: 'Math',
          ).where((question) => question.clockHour != null);
          expect(clocks, hasLength(4), reason: '$grade / $term');
          for (final question in clocks) {
            expect(question.clockMinute, inInclusiveRange(0, 59),
                reason: question.id);
            expect(
              question.choices[question.correctIndex],
              '${question.clockHour}:${question.clockMinute!.toString().padLeft(2, '0')}',
              reason: question.id,
            );
          }
        }
      }
    });
  });

  group('parseExamFile', () {
    List<ExamQuestion> parse(String raw, List<String> errors) =>
        CurriculumData.parseExamFile(raw,
            fileName: 'test.json', errors: errors);

    test('fills in defaults and accepts 1/2 for grade and term', () {
      final errors = <String>[];
      final qs = parse(
        '{"subject":"Math","questions":'
        '[{"grade":4,"term":2,"question":"2 + 2?","choices":["4","5"]}]}',
        errors,
      );
      expect(errors, isEmpty);
      expect(qs, hasLength(1));
      final q = qs.single;
      expect(q.subject, 'Math');
      expect(q.grade, ExamQuestion.grade4Name);
      expect(q.term, ExamQuestion.term2Name);
      expect(q.examType, 'any');
      expect(q.difficulty, 'medium');
      expect(q.governorate, 'الكل');
      expect(q.correctIndex, 0);
      expect(q.id, 'math_1');
      expect(q.clockHour, isNull);
    });

    test('parses valid clock artwork and rejects incomplete clock data', () {
      final errors = <String>[];
      final valid = parse(
        '{"subject":"Math","questions":'
        '[{"grade":1,"term":1,"question":"What time?","choices":["3:00","4:00"],'
        '"clockHour":3,"clockMinute":0}]}',
        errors,
      );
      expect(errors, isEmpty);
      expect(valid.single.clockHour, 3);
      expect(valid.single.clockMinute, 0);

      final invalid = parse(
        '{"subject":"Math","questions":'
        '[{"grade":1,"term":1,"question":"What time?","choices":["3:00","4:00"],'
        '"clockHour":3}]}',
        errors,
      );
      expect(invalid, isEmpty);
      expect(errors, hasLength(1));
      expect(errors.single, contains('clockHour'));
    });

    test('skips bad questions, reports them, and keeps the good ones', () {
      final errors = <String>[];
      final qs = parse(
        '{"subject":"Arabic","questions":['
        '{"grade":1,"term":1,"question":"ok","choices":["a","b"]},'
        '{"grade":1,"term":1,"question":"no choices"},'
        '{"grade":3,"term":1,"question":"bad grade","choices":["a","b"]},'
        '{"grade":1,"term":1,"question":"bad answer","choices":["a","b"],"correctIndex":5},'
        '{"grade":1,"term":1,"question":"same twice","choices":["a","a"]}'
        ']}',
        errors,
      );
      expect(qs, hasLength(1));
      expect(errors, hasLength(4));
      expect(errors.first, contains('#2'));
    });

    test('rejects an unknown subject and invalid JSON', () {
      final errors = <String>[];
      expect(parse('{"subject":"Art","questions":[]}', errors), isEmpty);
      expect(parse('not json', errors), isEmpty);
      expect(errors, hasLength(2));
    });
  });

  group('getExams matching', () {
    late List<ExamQuestion> original;

    setUp(() {
      original = egyptGovernorateExams;
    });

    tearDown(() {
      egyptGovernorateExams = original;
    });

    test('a question without examType or governorate shows up everywhere', () {
      egyptGovernorateExams = CurriculumData.parseExamFile(
        '{"subject":"Math","questions":'
        '[{"grade":1,"term":1,"question":"1 + 1?","choices":["2","3"]}]}',
        fileName: 'test.json',
      );

      for (final type in ExamQuestion.examTypes) {
        for (final gov in CurriculumData.governorates) {
          final found = CurriculumData.getExams(
            grade: ExamQuestion.grade1Name,
            term: ExamQuestion.term1Name,
            examType: type,
            governorate: gov,
            subject: 'Math',
          );
          expect(found, hasLength(1), reason: '$type / $gov');
        }
      }

      final otherSubject = CurriculumData.getExams(
        grade: ExamQuestion.grade1Name,
        term: ExamQuestion.term1Name,
        examType: 'monthly',
        subject: 'Arabic',
      );
      expect(otherSubject, isEmpty);
    });
  });
}
