import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/ui/habits/view_models/habits_view_model.dart';

class HabitFilters extends StatelessWidget {
  const HabitFilters({super.key, required this.vm});

  final HabitsViewModel vm;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          for (final f in HabitFilter.values) ...[
            ChoiceChip(
              avatar: ChipAvatar(f.icon, selected: vm.filter == f),
              label: Text(f.label),
              selected: vm.filter == f,
              onSelected: (_) {
                context.haptic(HapticKind.selection);
                vm.filter = f;
              },
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class HabitsSummary extends StatelessWidget {
  const HabitsSummary({super.key, required this.state, this.onShowPending});

  final HabitsState state;

  /// Tapping the summary narrows the list to what is still left today.
  final VoidCallback? onShowPending;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final done = state.doneToday;
    final ratio = state.ratio;
    final best = state.bestStreak;

    return HeroSurface(
      tone: HeroTone.soft,
      primaryShape: MShape.flower,
      secondaryShape: MShape.cookie6,
      padding: const EdgeInsets.all(20),
      onTap: onShowPending,
      tapHint: 'Mostrar hábitos pendentes',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AnimatedNumber(
                value: done,
                style: text.displayMedium!.emphasized.copyWith(
                  color: cs.onSecondaryContainer,
                  height: 1,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6, left: 4),
                  child: Text(
                    '/ ${state.scheduledToday} hoje',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleLarge!.copyWith(
                      color: cs.onSecondaryContainer,
                    ),
                  ),
                ),
              ),
              if (best > 0)
                Semantics(
                  label: 'Maior sequência ativa: $best dias',
                  excludeSemantics: true,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 6, 14, 6),
                    decoration: BoxDecoration(
                      color: cs.onSecondaryContainer.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppShapes.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 20,
                          color: cs.onSecondaryContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          best == 1 ? '1 dia' : '$best dias',
                          style: text.labelLarge!.copyWith(
                            color: cs.onSecondaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          WavyLinearProgress(
            value: ratio,
            color: cs.onSecondaryContainer,
            trackColor: cs.onSecondaryContainer.withValues(alpha: 0.2),
            semanticsLabel: 'Hábitos concluídos hoje',
          ),
        ],
      ),
    );
  }
}
