import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/domain/achievements.dart';

/// Visual identity of each achievement kind.
extension AchievementVisuals on Achievement {
  IconData get icon => switch (kind) {
    AchievementKind.streak => Icons.local_fire_department_rounded,
    AchievementKind.tasks => Icons.task_alt_rounded,
    AchievementKind.perfectDays => Icons.wb_sunny_rounded,
    AchievementKind.habits => Icons.self_improvement_rounded,
  };

  MShape get shape => switch (kind) {
    AchievementKind.streak => MShape.sunny,
    AchievementKind.tasks => MShape.cookie12,
    AchievementKind.perfectDays => MShape.flower,
    AchievementKind.habits => MShape.clover8,
  };
}

/// Grid of milestones: unlocked ones in color, locked ones with progress.
class AchievementGrid extends StatelessWidget {
  const AchievementGrid({super.key, required this.items});

  final List<Achievement> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final columns = c.maxWidth >= 520 ? 4 : 3;
        const gap = 8.0;
        final w = (c.maxWidth - gap * (columns - 1)) / columns;
        final h = 164 + 48 * (MediaQuery.textScalerOf(context).scale(1) - 1);
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final a in items)
              SizedBox(
                width: w,
                height: h,
                child: _AchievementTile(a: a),
              ),
          ],
        );
      },
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.a});

  final Achievement a;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final on = a.unlocked;
    return Semantics(
      label:
          '${a.title}, ${a.description}. '
          '${on ? 'Conquistada' : '${a.value} de ${a.goal}'}',
      excludeSemantics: true,
      child: Tooltip(
        message: a.description,
        child: Card(
          margin: EdgeInsets.zero,
          color: on ? cs.tertiaryContainer : cs.card,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    if (!on)
                      SizedBox.square(
                        dimension: 56,
                        child: CircularProgressIndicator(
                          value: a.ratio,
                          strokeWidth: 3,
                          strokeCap: StrokeCap.round,
                          color: cs.primary,
                          backgroundColor: cs.surfaceContainerHighest,
                        ),
                      ),
                    ShapeIcon(
                      shape: a.shape,
                      color: on ? cs.tertiary : cs.surfaceContainerHighest,
                      icon: on ? a.icon : Icons.lock_rounded,
                      iconColor: on ? cs.onTertiary : cs.onSurfaceVariant,
                      size: on ? 56 : 44,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  a.title,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge!.copyWith(
                    color: on ? cs.onTertiaryContainer : cs.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  on ? 'Conquistada' : '${a.value}/${a.goal}',
                  style: text.labelSmall!.copyWith(
                    color: on
                        ? cs.onTertiaryContainer.withValues(alpha: 0.8)
                        : cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
