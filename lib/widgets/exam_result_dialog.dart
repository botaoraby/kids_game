import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../services/progress_service.dart';
import '../theme/app_theme.dart';

enum ExamResultAction { back, replay, reviewMistakes }

class ExamResultDialog {
  ExamResultDialog._();

  static Future<ExamResultAction> show(
    BuildContext context, {
    required int correct,
    required int total,
    required int starsEarned,
    required int elapsedSeconds,
    required int mistakeCount,
    required bool isMistakeReview,
  }) async {
    await ProgressService.recordGameResult(
      perfect: total > 0 && correct == total,
    );
    final newBadges = await ProgressService.claimNewBadges();
    if (!context.mounted) return ExamResultAction.back;

    final ratio = total == 0 ? 0.0 : correct / total;
    final trophy = ratio >= 0.8 ? '🏆' : (ratio >= 0.5 ? '🎉' : '💪');
    final minutes = elapsedSeconds ~/ 60;
    final seconds = elapsedSeconds % 60;

    return await showDialog<ExamResultAction>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(trophy, style: const TextStyle(fontSize: 64))
                        .animate()
                        .scale(
                          duration: 500.ms,
                          curve: Curves.easeOutBack,
                        ),
                    const SizedBox(height: 8),
                    const Text(
                      'أحسنت يا بطل!',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _ResultStat(
                            icon: '✅',
                            label: 'إجابات صحيحة',
                            value: '$correct / $total',
                            color: AppTheme.mintGreen,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ResultStat(
                            icon: '⭐',
                            label: 'نجومك',
                            value: '+$starsEarned',
                            color: AppTheme.brightYellow,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _ResultStat(
                      icon: '⏱️',
                      label: 'الوقت',
                      value:
                          '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                      color: AppTheme.primaryBlue,
                    ),
                    if (mistakeCount > 0) ...[
                      const SizedBox(height: 10),
                      Text(
                        isMistakeReview
                            ? 'لسه محتاجين نراجع $mistakeCount سؤال 💪'
                            : 'تقدر تراجع $mistakeCount سؤال غلطت فيهم',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                    if (newBadges.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const Text(
                        'جوائز جديدة! 🎖️',
                        style: TextStyle(
                          color: AppTheme.purpleFun,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      for (final badge in newBadges)
                        Text('${badge.emoji} ${badge.title}'),
                    ],
                  ],
                ),
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                if (!isMistakeReview && mistakeCount > 0)
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(dialogContext)
                        .pop(ExamResultAction.reviewMistakes),
                    icon: const Icon(Icons.replay_rounded),
                    label: Text('راجع الأخطاء فقط ($mistakeCount)'),
                  ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.mintGreen,
                  ),
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(ExamResultAction.replay),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('جولة جديدة'),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(ExamResultAction.back),
                  child: const Text('رجوع'),
                ),
              ],
            ),
          ),
        ) ??
        ExamResultAction.back;
  }
}

class _ResultStat extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color color;

  const _ResultStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12)),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
