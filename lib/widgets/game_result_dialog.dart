import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/lang.dart';

/// End-of-game summary shared by every game. It also records the result
/// (for the parent report) and announces newly earned badges.
class GameResultDialog {
  GameResultDialog._();

  /// Returns true when the child chose to play again.
  static Future<bool> show(
    BuildContext context, {
    required String language,
    required int correct,
    required int total,
    required int starsEarned,
  }) async {
    await ProgressService.recordGameResult(
      perfect: total > 0 && correct >= total,
    );
    final newBadges = await ProgressService.claimNewBadges();
    if (!context.mounted) return false;

    final ratio = total == 0 ? 0.0 : correct / total;
    final emoji = ratio >= 0.8 ? '🏆' : (ratio >= 0.5 ? '🎉' : '💪');

    final replay = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Directionality(
        textDirection: dirFor(language),
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 64))
                    .animate()
                    .scale(duration: 500.ms, curve: Curves.easeOutBack),
                const SizedBox(height: 8),
                Text(
                  tr(language, ar: 'أحسنت يا بطل!', en: 'Well done, champion!'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  tr(language,
                      ar: 'إجاباتك الصحيحة: $correct من $total',
                      en: 'Correct answers: $correct of $total'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 6),
                Text(
                  '⭐ +$starsEarned',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                if (newBadges.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    tr(language, ar: 'جوائز جديدة!', en: 'New badges!'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.purpleFun,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final b in newBadges)
                    Text(
                      '${b.emoji} ${b.title}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                ],
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsOverflowAlignment: OverflowBarAlignment.center,
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.mintGreen),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(tr(language, ar: 'العب مرة أخرى 🔁', en: 'Play again 🔁')),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                tr(language, ar: 'رجوع', en: 'Back'),
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
    return replay ?? false;
  }
}
