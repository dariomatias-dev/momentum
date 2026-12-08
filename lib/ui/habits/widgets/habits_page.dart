import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/ui/core/view_model.dart';
import 'package:momentum/ui/habits/view_models/habits_view_model.dart';
import 'package:momentum/ui/habits/widgets/habit_card.dart';
import 'package:momentum/ui/habits/widgets/habit_editor.dart';
import 'package:momentum/ui/habits/widgets/habit_widgets.dart';
import 'package:momentum/ui/habits/widgets/habits_summary.dart';
import 'package:momentum/ui/shell/widgets/page_app_bar.dart';

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<HabitsViewModel>(
      create: (context) => HabitsViewModel(context.habits),
      builder: (context, vm) {
        final state = vm.state;
        final habits = state.habits;
        return CustomScrollView(
          key: const PageStorageKey('habits'),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            const ExpressiveSliverAppBar(title: 'Hábitos'),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.self_improvement_rounded,
                  title: 'Pequenos passos, todo dia',
                  message:
                      'Hábitos constroem momentum. Comece com algo simples.',
                  shape: MShape.clover8,
                  action: FilledButton.icon(
                    clipBehavior: Clip.antiAlias,
                    onPressed: () => showHabitEditor(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Criar hábito'),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: HabitsSummary(
                    state: state,
                    onShowPending: state.ratio >= 1
                        ? null
                        : () => vm.filter = vm.filter == HabitFilter.pending
                              ? HabitFilter.all
                              : HabitFilter.pending,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: SearchBar(
                    hintText: 'Buscar hábitos',
                    leading: const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(Icons.search_rounded),
                    ),
                    onChanged: (v) => vm.query = v,
                    onTapOutside: dismissKeyboard,
                  ),
                ),
              ),
              SliverToBoxAdapter(child: HabitFilters(vm: vm)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(
                    vm.isNarrowed
                        ? 'Resultados · ${state.visible.length}'
                        : 'Seus hábitos',
                    padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                    trailing: !vm.isNarrowed && habits.length > 1
                        ? IconButton(
                            tooltip: 'Reordenar hábitos',
                            icon: const Icon(Icons.swap_vert_rounded),
                            onPressed: () => _reorder(context, habits),
                          )
                        : null,
                  ),
                ),
              ),
              if (state.visible.isEmpty)
                const SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Nenhum hábito aqui',
                    message: 'Tente outra busca ou outro filtro.',
                    shape: MShape.pentagon,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverLayoutBuilder(
                    builder: (context, c) {
                      Widget card(int i) {
                        final h = state.visible[i];
                        return Entrance(
                          index: i,
                          child: HabitCard(
                            key: ValueKey(h.id),
                            habit: h,
                            streak: state.streaks[h.id] ?? 0,
                          ),
                        );
                      }

                      final columns = (c.crossAxisExtent / 400).floor().clamp(
                        1,
                        3,
                      );
                      if (columns == 1) {
                        return SliverList.separated(
                          itemCount: state.visible.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, i) => card(i),
                        );
                      }
                      final n = state.visible.length;
                      return SliverCrossAxisGroup(
                        slivers: [
                          for (var col = 0; col < columns; col++)
                            SliverCrossAxisExpanded(
                              flex: 1,
                              sliver: SliverPadding(
                                padding: EdgeInsets.only(
                                  left: col == 0 ? 0 : 6,
                                  right: col == columns - 1 ? 0 : 6,
                                ),
                                sliver: SliverList.list(
                                  children: [
                                    for (var i = col; i < n; i += columns)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        child: card(i),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
            ],
            const BottomClearance(),
          ],
        );
      },
    );
  }
}

Future<void> _reorder(BuildContext context, List<Habit> habits) async {
  final repo = context.habits;
  final ordered = await showReorderSheet<Habit>(
    context,
    title: 'Ordem dos hábitos',
    items: habits,
    label: (h) => h.name,
    leading: (h) => HabitAvatar(habit: h, done: false, size: 32),
  );
  if (ordered != null) repo.reorder([for (final h in ordered) h.id]);
}
