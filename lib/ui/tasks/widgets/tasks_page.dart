import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/ui/core/presentation/model_visuals.dart';
import 'package:momentum/ui/core/view_model.dart';
import 'package:momentum/ui/shell/widgets/page_app_bar.dart';
import 'package:momentum/ui/tasks/view_models/tasks_view_model.dart';
import 'package:momentum/ui/tasks/widgets/task_editor.dart';
import 'package:momentum/ui/tasks/widgets/task_tile.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ViewModelBuilder<TasksViewModel>(
      create: (context) => TasksViewModel(context.tasks),
      builder: (context, vm) {
        final groups = vm.state.groups;
        return CustomScrollView(
          key: const PageStorageKey('tasks'),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            const ExpressiveSliverAppBar(title: 'Tarefas'),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: SearchBar(
                  hintText: 'Buscar tarefas',
                  leading: const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(Icons.search_rounded),
                  ),
                  onChanged: (v) => vm.query = v,
                  onTapOutside: dismissKeyboard,
                ),
              ),
            ),
            SliverToBoxAdapter(child: _TaskFilters(vm: vm)),
            if (groups.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _TasksEmpty(vm: vm),
              )
            else
              for (final (gi, (title, tasks)) in groups.indexed)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(
                    child: Entrance(
                      key: ValueKey('${vm.filter.name}-$title'),
                      index: gi,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SectionHeader(
                            title,
                            color: title == 'Atrasadas' ? cs.error : null,
                            trailing: StatusPill(
                              size: PillSize.small,
                              foreground: Theme.of(context)
                                  .colorScheme
                                  .onSecondaryContainer,
                              background: Theme.of(context)
                                  .colorScheme
                                  .secondaryContainer,
                              child: RollingText('${tasks.length}'),
                            ),
                          ),
                          SegmentedGroup(
                            children: [
                              for (final t in tasks)
                                TaskTile(
                                  key: ValueKey(t.id),
                                  task: t,
                                  showDue: title != 'Hoje',
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            const BottomClearance(),
          ],
        );
      },
    );
  }
}

/// Status filters, a divider, then category filters, in one scrolling row.
class _TaskFilters extends StatelessWidget {
  const _TaskFilters({required this.vm});

  final TasksViewModel vm;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          for (final f in TaskFilter.values) ...[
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
          const SizedBox(height: 24, child: VerticalDivider()),
          const SizedBox(width: 8),
          for (final c in TaskCategory.values) ...[
            FilterChip(
              avatar: ChipAvatar(c.icon, selected: vm.category == c),
              label: Text(c.label),
              selected: vm.category == c,
              onSelected: (on) => vm.category = on ? c : null,
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

/// Empty state that tells a narrowed search apart from an empty list.
class _TasksEmpty extends StatelessWidget {
  const _TasksEmpty({required this.vm});

  final TasksViewModel vm;

  @override
  Widget build(BuildContext context) {
    if (vm.isNarrowed) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: 'Nada encontrado',
        message: 'Tente outra busca ou remova os filtros.',
        shape: MShape.pentagon,
      );
    }
    return switch (vm.filter) {
      TaskFilter.done => const EmptyState(
        icon: Icons.emoji_events_rounded,
        title: 'Nenhuma conquista ainda',
        message: 'Tarefas concluídas aparecem aqui, agrupadas por dia.',
        shape: MShape.sunny,
      ),
      _ => EmptyState(
        icon: Icons.spa_rounded,
        title: 'Tudo em dia',
        message: 'Sem tarefas por aqui. Que tal planejar o próximo passo?',
        shape: MShape.flower,
        action: FilledButton.tonalIcon(
          clipBehavior: Clip.antiAlias,
          onPressed: () => showTaskEditor(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Nova tarefa'),
        ),
      ),
    };
  }
}
