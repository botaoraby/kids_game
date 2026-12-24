import 'package:flutter_test/flutter_test.dart';
import 'package:kids_grade1_flutter_game/services/progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ProgressService.setUser('child-a');
  });

  group('ProgressService exam sessions', () {
    test('saves, loads, and clears a session', () async {
      await ProgressService.saveExamSession('session-1', '{"index":2}');

      expect(
        await ProgressService.loadExamSession('session-1'),
        '{"index":2}',
      );

      await ProgressService.clearExamSession('session-1');
      expect(await ProgressService.loadExamSession('session-1'), isNull);
    });

    test('keeps exam sessions separate per user', () async {
      await ProgressService.saveExamSession('session-1', 'child-a-session');
      ProgressService.setUser('child-b');

      expect(await ProgressService.loadExamSession('session-1'), isNull);

      await ProgressService.saveExamSession('session-1', 'child-b-session');
      ProgressService.setUser('child-a');
      expect(
        await ProgressService.loadExamSession('session-1'),
        'child-a-session',
      );
    });
  });
}
