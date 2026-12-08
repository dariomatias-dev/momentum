import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/ui/achievements/widgets/achievement_widgets.dart';
import 'package:momentum/ui/core/presentation/model_visuals.dart';
import 'package:momentum/ui/core/view_model.dart';
import 'package:momentum/ui/habits/widgets/habit_widgets.dart';
import 'package:momentum/ui/shell/widgets/page_app_bar.dart';
import 'package:momentum/ui/stats/view_models/stats_view_model.dart';
import 'package:momentum/ui/stats/widgets/stats_sections.dart';
import 'package:momentum/utils/dates.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<StatsViewModel>(
      create: (context) =>
          StatsViewModel(tasks: context.tasks, habits: context.habits),
      builder: (context, vm) {
        final s = vm.state;
        final today = s.today;
        final week = s.week;

        final wide = MediaQuery.sizeOf(context).width >= Breakpoints.twoColumns;
        var i = 0;
        Widget entry(Widget w) => Entrance(index: i++, child: w);

        return CustomScrollView(
          key: const PageStorageKey('stats'),
          slivers: [
            const ExpressiveSliverAppBar(title: 'Estatísticas'),
            ...() {
              final primary = <Widget>[
                entry(MomentumHero(score: s.score)),
                const SizedBox(height: 12),
                entry(
                  Row(
                    children: [
                      Expanded(
                        child: StatKpi(
                          value: s.weekTotal,
                          label: 'tarefas em\n7 dias',
                          icon: Icons.task_alt_rounded,
                          shape: MShape.cookie6,
                          tone: StatTone.tertiary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatKpi(
                          value: s.bestStreak,
                          label: 'maior sequência\nativa',
                          icon: Icons.local_fire_department_rounded,
                          shape: MShape.burst,
                          tone: StatTone.secondary,
                          onTap: s.streakHabit == null
                              ? null
                              : () => openHabit(context, s.streakHabit!),
                        ),
                      ),
                    ],
                  ),
                ),
                const SectionHeader('Esta semana'),
                entry(WeekChartCard(week: week, today: today)),
                if (!s.weekSummary.isEmpty)
                  entry(
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
                      child: Column(
                        children: [
                          if (s.weekSummary.bestDay != null)
                            IconLabel(
                              icon: Icons.emoji_events_rounded,
                              text:
                                  'Melhor dia: '
                                  '${Dates.weekdayLong(s.weekSummary.bestDay!.weekday)}',
                            ),
                          if (s.weekSummary.strongestHabit != null) ...[
                            const SizedBox(height: 8),
                            IconLabel(
                              icon: Icons.local_fire_department_rounded,
                              text:
                                  'Hábito mais forte: '
                                  '${s.weekSummary.strongestHabit!.name} · '
                                  '${(s.weekSummary.strongestRate * 100).round()}%',
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                const SectionHeader(
                  'Atividade (${StatsViewModel.heatmapWeeks} semanas)',
                ),
                entry(
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CalendarHeatmap(
                            end: today,
                            weeks: StatsViewModel.heatmapWeeks,
                            cellGap: 3,
                            showLegend: true,
                            intensity: s.intensity,
                          ),
                          if (s.bestWeekday != null) ...[
                            const SizedBox(height: 16),
                            IconLabel(
                              icon: Icons.insights_rounded,
                              text:
                                  'Seu dia mais produtivo costuma ser '
                                  '${Dates.weekdayLong(s.bestWeekday!)}.',
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ];
              final secondary = <Widget>[
                SectionHeader(
                  'Conquistas · '
                  '${s.achievements.where((a) => a.unlocked).length}'
                  '/${s.achievements.length}',
                ),
                entry(AchievementGrid(items: s.achievements)),
                const SectionHeader('Categorias · 30 dias'),
                entry(
                  CategoryBreakdown(categories: s.categories, total: s.done30),
                ),
                if (s.habitRates.isNotEmpty) ...[
                  const SectionHeader('Consistência dos hábitos · 30 dias'),
                  entry(
                    SegmentedGroup(
                      children: [
                        for (final (h, rate) in s.habitRates)
                          HabitRateRow(
                            name: h.name,
                            icon: h.icon,
                            shape: h.shape,
                            rate: rate,
                            scheme: h.schemeOf(context),
                            onTap: () => openHabit(context, h),
                          ),
                      ],
                    ),
                  ),
                ],
              ];
              if (!wide) {
                return [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList.list(
                      children: [...primary, ...secondary],
                    ),
                  ),
                ];
              }
              return [
                SliverCrossAxisGroup(
                  slivers: [
                    SliverCrossAxisExpanded(
                      flex: 1,
                      sliver: SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
                        sliver: SliverList.list(children: primary),
                      ),
                    ),
                    SliverCrossAxisExpanded(
                      flex: 1,
                      sliver: SliverPadding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
                        sliver: SliverList.list(
                          children: [const SizedBox(height: 4), ...secondary],
                        ),
                      ),
                    ),
                  ],
                ),
              ];
            }(),
            const BottomClearance(fab: false),
          ],
        );
      },
    );
  }
}
