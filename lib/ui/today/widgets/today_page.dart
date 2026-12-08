import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/ui/core/view_model.dart';
import 'package:momentum/ui/shell/widgets/page_app_bar.dart';
import 'package:momentum/ui/tasks/widgets/task_tile.dart';
import 'package:momentum/ui/today/view_models/today_view_model.dart';
import 'package:momentum/ui/today/widgets/today_cards.dart';
import 'package:momentum/ui/today/widgets/today_hero.dart';
import 'package:momentum/ui/today/widgets/today_sections.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({super.key});

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  bool _showDone = false;

  Future<void> _reorder(BuildContext context, List<Task> open) async {
    final tasks = context.tasks;
    final ordered = await showReorderSheet<Task>(
      context,
      title: 'Ordem de hoje',
      items: open,
      label: (t) => t.title,
      leading: (t) => TaskGlyph(task: t),
    );
    if (ordered != null) tasks.reorder([for (final t in ordered) t.id]);
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<TodayViewModel>(
      create: (context) => TodayViewModel(
        tasks: context.tasks,
        habits: context.habits,
        settings: context.settings,
      ),
      builder: (context, vm) {
        final s = vm.state;
        final now = DateTime.now();
        final open = s.open, done = s.done, todaysHabits = s.habits;
        final nothingAtAll = s.isEmpty;
        final wide = MediaQuery.sizeOf(context).width >= Breakpoints.twoColumns;
        return CustomScrollView(
          key: const PageStorageKey('today'),
          slivers: [
            SliverSafeArea(
              bottom: false,
              sliver: SliverToBoxAdapter(
                child: Entrance(offset: 12, child: TodayHeader(now: now)),
              ),
            ),
            if (nothingAtAll)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: TodayWelcome(),
              )
            else
              ...() {
                final overviewSlivers = <Widget>[
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverToBoxAdapter(
                      child: Entrance(
                        child: TodayProgressHero(
                          progress: s.progress,
                          momentum: s.momentum.score,
                        ),
                      ),
                    ),
                  ),
                  if (s.planCandidates.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      sliver: SliverToBoxAdapter(
                        child: Entrance(
                          child: PlanTomorrowCard(tasks: s.planCandidates),
                        ),
                      ),
                    ),
                  if (s.summary != null)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      sliver: SliverToBoxAdapter(
                        child: Entrance(
                          child: WeekSummaryCard(
                            summary: s.summary!,
                            weekKey: s.summaryKey,
                          ),
                        ),
                      ),
                    ),
                  if (todaysHabits.isNotEmpty) ...[
                    const SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverToBoxAdapter(
                        child: SectionHeader('Hábitos de hoje'),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: TodayHabitStrip(habits: todaysHabits, wrap: wide),
                    ),
                  ],
                ];
                final taskSlivers = <Widget>[
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList.list(
                      children: [
                        SectionHeader(
                          open.isEmpty
                              ? 'Tarefas'
                              : 'Para hoje · ${open.length}',
                          trailing: open.length > 1
                              ? IconButton(
                                  tooltip: 'Reordenar tarefas',
                                  icon: const Icon(Icons.swap_vert_rounded),
                                  onPressed: () => _reorder(context, open),
                                )
                              : null,
                        ),
                        if (open.isEmpty)
                          AllClearCard(hasDone: done.isNotEmpty)
                        else
                          SegmentedGroup(
                            children: [
                              for (final t in open)
                                TaskTile(key: ValueKey(t.id), task: t),
                            ],
                          ),
                        if (done.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          DoneToggle(
                            count: done.length,
                            expanded: _showDone,
                            onTap: () => setState(() => _showDone = !_showDone),
                          ),
                          DoneTaskList(tasks: done, visible: _showDone),
                        ],
                      ],
                    ),
                  ),
                ];
                if (!wide) return [...overviewSlivers, ...taskSlivers];
                return [
                  SliverCrossAxisGroup(
                    slivers: [
                      SliverCrossAxisExpanded(
                        flex: 5,
                        sliver: SliverMainAxisGroup(slivers: overviewSlivers),
                      ),
                      SliverCrossAxisExpanded(
                        flex: 6,
                        sliver: SliverMainAxisGroup(slivers: taskSlivers),
                      ),
                    ],
                  ),
                ];
              }(),
            const BottomClearance(),
          ],
        );
      },
    );
  }
}
