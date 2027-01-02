import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_grade1_flutter_game/data/curriculum_data.dart';
import 'package:kids_grade1_flutter_game/screens/home_screen.dart';
import 'package:kids_grade1_flutter_game/screens/connect_plus_grade1_screen.dart';
import 'package:kids_grade1_flutter_game/screens/ict_lesson_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await CurriculumData.loadExams();
  });

  testWidgets('home dashboard adapts to phone, landscape, and tablet',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'user_grade_test-child': kGrade4,
    });
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final size in const [
      Size(390, 844),
      Size(844, 390),
      Size(1280, 800),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        const MaterialApp(home: HomeScreen(username: 'test-child')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull, reason: 'Viewport $size');
    }
  });

  testWidgets('grade one home opens Connect Plus revision and exam PDFs',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'user_grade_test-child': kGrade1,
    });
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      const MaterialApp(home: HomeScreen(username: 'test-child')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.text('Connect Plus 1'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Connect Plus 1'));
    await tester.pumpAndSettle();

    expect(find.byType(ConnectPlusGrade1Screen), findsOneWidget);
    expect(find.text('نماذج الامتحانات'), findsOneWidget);
    expect(find.text('المذكرة المصورة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home page opens the written exam directly', (tester) async {
    SharedPreferences.setMockInitialValues({
      'user_grade_test-child': kGrade1,
    });
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      const MaterialApp(home: HomeScreen(username: 'test-child')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.text('الامتحانات الكتابية'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('الامتحانات الكتابية'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('امتحان اللغة العربية'), findsOneWidget);
    expect(find.byKey(const ValueKey('written-exam-term')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('grade four home opens the ICT explanation', (tester) async {
    SharedPreferences.setMockInitialValues({
      'user_grade_test-child': kGrade4,
    });
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      const MaterialApp(home: HomeScreen(username: 'test-child')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.text('ICT (Primary 4)'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('ICT (Primary 4)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(IctLessonScreen), findsOneWidget);
    expect(find.text('شرح مادة ICT 💻'), findsOneWidget);
    expect(find.text('الاستخدام الأخلاقي والمسؤول لتقنية المعلومات'),
        findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('ICT Lessons 💻'), findsOneWidget);
    expect(find.text('Responsible and Ethical Use of ICT'), findsOneWidget);
  });
}
