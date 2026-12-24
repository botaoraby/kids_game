import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_grade1_flutter_game/data/curriculum_data.dart';
import 'package:kids_grade1_flutter_game/screens/home_screen.dart';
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
}
