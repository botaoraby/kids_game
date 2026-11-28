import 'package:flutter/material.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';

class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('جوائزي 🏅')),
      body: SafeArea(
        child: FutureBuilder<Set<String>>(
          future: ProgressService.earnedBadgeIds(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final earned = snapshot.data!;
            final badges = ProgressService.allBadges;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'حصلت على ${earned.length} من ${badges.length} جوائز',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 1.05,
                      children: [
                        for (final b in badges)
                          _BadgeCard(badge: b, earned: earned.contains(b.id)),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  final GameBadge badge;
  final bool earned;

  const _BadgeCard({required this.badge, required this.earned});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: earned ? Colors.white : Colors.grey.shade100,
      elevation: earned ? 6 : 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Opacity(
              opacity: earned ? 1 : 0.25,
              child: Text(
                earned ? badge.emoji : '🔒',
                style: const TextStyle(fontSize: 46),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              badge.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: earned ? AppTheme.textDark : Colors.grey,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              badge.description,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
