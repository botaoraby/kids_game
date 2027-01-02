import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_grade1_flutter_game/data/curriculum_data.dart';
import 'package:kids_grade1_flutter_game/screens/final_revision_screen.dart';
import 'package:kids_grade1_flutter_game/screens/exam_screen.dart';
import 'package:kids_grade1_flutter_game/screens/science_booklet_exam_screen.dart';
import 'package:kids_grade1_flutter_game/screens/written_exam_screen.dart';
import 'package:kids_grade1_flutter_game/screens/connect_plus_revision_screen.dart';
import 'package:kids_grade1_flutter_game/screens/connect_plus_grade1_screen.dart';
import 'package:kids_grade1_flutter_game/screens/ict_lesson_screen.dart';
import 'package:kids_grade1_flutter_game/widgets/illustrated_picture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await CurriculumData.loadExams();
  });

  testWidgets('fills phone, landscape, and tablet layouts without overflow',
      (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final size in const [
      Size(390, 844),
      Size(360, 640),
      Size(844, 390),
      Size(1280, 800),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        const MaterialApp(
          home: FinalRevisionScreen(
            initialGrade: ExamQuestion.grade4Name,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: 'Viewport $size');
    }
  });

  testWidgets('Science final revision opens the original booklet and key',
      (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      const MaterialApp(
        home: FinalRevisionScreen(
          initialGrade: ExamQuestion.grade4Name,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('امتحان الملزمة • 37 صفحة'), findsOneWidget);
    await tester.tap(find.text('العلوم'));
    await tester.pumpAndSettle();

    expect(find.byType(ScienceBookletExamScreen), findsOneWidget);
    expect(find.text('1 / 25'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('science-booklet-page-01')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('science-booklet-next-page')),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 / 25'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('science-booklet-page-02')),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('تكبير الصفحة'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('science-booklet-zoom-2')),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('إغلاق'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('نموذج الإجابة'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 12'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('science-booklet-page-26')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Connect Plus English final revision opens the PDF',
      (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      const MaterialApp(
        home: FinalRevisionScreen(
          initialGrade: ExamQuestion.grade4Name,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Connect Plus G4 • 31 صفحة'),
      findsOneWidget,
    );
    expect(find.text('اللغة الإنجليزية'), findsOneWidget);
    await tester.tap(find.text('Connect Plus'));
    await tester.pumpAndSettle();

    expect(find.byType(ConnectPlusRevisionScreen), findsOneWidget);
    expect(
      find.text('Connect Plus 4 • Final Revision'),
      findsOneWidget,
    );
    expect(find.text('الأسئلة والتصحيح'), findsOneWidget);
    expect(find.text('السؤال 1 من 40'), findsOneWidget);
    await tester.tap(find.text(
      'A competition for athletes with disabilities',
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('إجابة صحيحة'), findsOneWidget);
    expect(find.text('السؤال التالي'), findsOneWidget);
  });

  testWidgets('grade one final revisions include Connect Plus exam models',
      (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      const MaterialApp(
        home: FinalRevisionScreen(
          initialGrade: ExamQuestion.grade1Name,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('نماذج الترم الأول • 3 امتحانات'), findsOneWidget);
    await tester.tap(find.text('Connect Plus'));
    await tester.pumpAndSettle();

    expect(find.byType(ConnectPlusGrade1Screen), findsOneWidget);
    expect(find.text('نماذج الامتحانات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Connect Plus revision is available in both grade four terms',
      (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      const MaterialApp(
        home: FinalRevisionScreen(
          initialGrade: ExamQuestion.grade4Name,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Connect Plus G4 • 31 صفحة'), findsOneWidget);
    expect(find.text('اللغة الإنجليزية'), findsOneWidget);
  });

  testWidgets('ICT final revision keeps exam and separate explanation',
      (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      const MaterialApp(
        home: FinalRevisionScreen(
          initialGrade: ExamQuestion.grade4Name,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('شرح ICT'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('شرح ICT'));
    await tester.pumpAndSettle();

    expect(find.byType(IctLessonScreen), findsOneWidget);
    expect(find.text('الاستخدام الأخلاقي والمسؤول لتقنية المعلومات'),
        findsOneWidget);
  });

  testWidgets('ICT final revision still opens ICT questions', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      const MaterialApp(
        home: FinalRevisionScreen(
          initialGrade: ExamQuestion.grade4Name,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('ICT'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('ICT'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ExamScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('written exam supports grade four subjects and picture matching',
      (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      const MaterialApp(
        home: WrittenExamScreen(
          grade: ExamQuestion.grade4Name,
          term: ExamQuestion.term1Name,
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> scrollToBottom() async {
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
    }

    expect(find.text('امتحان اللغة العربية'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('السؤال التالي: صِل كل كلمة بالصورة المناسبة'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('السؤال التالي: صِل كل كلمة بالصورة المناسبة'),
        findsOneWidget);

    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    const subjectPicker = ValueKey('written-exam-subject');
    expect(find.byKey(subjectPicker), findsOneWidget);
    await tester.tap(find.byKey(subjectPicker));
    await tester.pumpAndSettle();
    expect(find.text('الرياضيات'), findsOneWidget);
    expect(find.text('اللغة الإنجليزية'), findsOneWidget);
    expect(find.text('العلوم'), findsOneWidget);
    expect(find.text('ICT'), findsOneWidget);

    await tester.tap(find.text('العلوم'));
    await tester.pumpAndSettle();
    expect(find.text('امتحان العلوم'), findsOneWidget);
    await scrollToBottom();
    expect(find.text('صورة 1'), findsOneWidget);
    final scienceWord = CurriculumData.getWordsByUnit(
      'Science',
      ExamQuestion.term1Name,
      grade: ExamQuestion.grade4Name,
    ).first.plainWord;
    await tester.tap(find.text(scienceWord));
    await tester.tap(find.text('صورة 1'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(subjectPicker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الرياضيات'));
    await tester.pumpAndSettle();
    await scrollToBottom();
    expect(find.text('صِل الوقت بالساعة المناسبة 🕒'), findsOneWidget);
    expect(find.byType(IllustratedClockFace), findsWidgets);
    expect(tester.takeException(), isNull);

    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(subjectPicker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ICT'));
    await tester.pumpAndSettle();
    expect(find.text('امتحان ICT'), findsOneWidget);
    expect(find.text('لا توجد أسئلة متاحة لهذه المادة حاليًا.'), findsNothing);
  });
}
