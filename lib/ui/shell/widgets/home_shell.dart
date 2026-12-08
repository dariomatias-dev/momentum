import 'package:app_ui/app_ui.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:material_ui/material_ui.dart';
import 'package:momentum/ui/habits/widgets/habit_editor.dart';
import 'package:momentum/ui/habits/widgets/habits_page.dart';
import 'package:momentum/ui/shell/widgets/app_navigation_bar.dart';
import 'package:momentum/ui/shell/widgets/sheet_warm_up.dart';
import 'package:momentum/ui/stats/widgets/stats_page.dart';
import 'package:momentum/ui/tasks/widgets/task_editor.dart';
import 'package:momentum/ui/tasks/widgets/tasks_page.dart';
import 'package:momentum/ui/today/widgets/today_page.dart';

const _destinations = [
  NavDestination('Hoje', Icons.wb_sunny_outlined, Icons.wb_sunny_rounded),
  NavDestination(
    'Tarefas',
    Icons.check_circle_outline_rounded,
    Icons.check_circle_rounded,
  ),
  NavDestination('Hábitos', Icons.spa_outlined, Icons.spa_rounded),
  NavDestination(
    'Estatísticas',
    Icons.insights_outlined,
    Icons.insights_rounded,
  ),
];

/// Adaptive shell: swipeable pages with a bottom bar on compact windows and
/// a navigation rail on medium and wider.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  bool _fabShown = true;
  final _pages = PageController();
  final _position = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _pages.addListener(_syncPosition);
  }

  @override
  void dispose() {
    _pages.dispose();
    _position.dispose();
    super.dispose();
  }

  void _syncPosition() {
    if (_pages.hasClients && _pages.position.hasContentDimensions) {
      _position.value = _pages.page ?? _index.toDouble();
    }
  }

  void _onPageChanged(int i) {
    if (i == _index) return;
    context.haptic(HapticKind.selection);
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _index = i;
      _fabShown = true;
    });
  }

  void _select(int i) {
    if (i == _index) return;
    if (Motion.reduced(context) || (i - _index).abs() > 1) {
      _pages.jumpToPage(i);
    } else {
      _pages.animateToPage(
        i,
        duration: Durations.medium4,
        curve: Easing.emphasizedDecelerate,
      );
    }
  }

  /// Hides the FAB while scrolling down and brings it back when scrolling up
  /// or on reaching the end of the list.
  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    var show = _fabShown;
    if (n is UserScrollNotification) {
      show = switch (n.direction) {
        ScrollDirection.reverse => false,
        ScrollDirection.forward => true,
        ScrollDirection.idle => _fabShown,
      };
    }
    if (n.metrics.extentAfter < 8) show = true;
    if (show != _fabShown) setState(() => _fabShown = show);
    return false;
  }

  /// Pages with their widest comfortable layout: single-column lists stay at
  /// reading width, pages with a two-column layout may grow further.
  static const _children = [
    (TodayPage(), Breakpoints.page),
    (TasksPage(), Breakpoints.readable),
    (HabitsPage(), Breakpoints.page),
    (StatsPage(), Breakpoints.page),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = !context.windowClass.isCompact;

    final body = NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: PageView(
        controller: _pages,
        onPageChanged: _onPageChanged,
        children: [
          for (final (page, maxWidth) in _children)
            PageKeepAlive(
              child: ReadableWidth(maxWidth: maxWidth, child: page),
            ),
        ],
      ),
    );

    final scaffold = Scaffold(
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  groupAlignment: -0.6,
                  scrollable: MediaQuery.sizeOf(context).height < 560,
                  leading: const SafeArea(
                    bottom: false,
                    child: _RailCreateButton(),
                  ),
                  destinations: [
                    for (final d in _destinations)
                      NavigationRailDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.selectedIcon),
                        label: Text(d.label),
                      ),
                  ],
                ),
                Expanded(child: body),
              ],
            )
          : body,
      bottomNavigationBar: wide
          ? null
          : AppNavigationBar(
              destinations: _destinations,
              position: _position,
              selectedIndex: _index,
              onSelected: _select,
            ),
    );

    final navHeight = wide ? 0.0 : AppNavigationBar.extent(context);

    return Stack(
      children: [
        const SheetWarmUp(),
        scaffold,
        if (!wide)
          ValueListenableBuilder<bool>(
            valueListenable: AppToast.visible,
            builder: (context, toast, _) => FabMenu(
              visible: _index != 3 && _fabShown,
              margin: EdgeInsets.only(
                right: 16,
                bottom: navHeight + 16 + (toast ? 64 : 0),
              ),
              items: [
                FabMenuItem(
                  icon: Icons.self_improvement_rounded,
                  label: 'Novo hábito',
                  onPressed: () => showHabitEditor(context),
                ),
                FabMenuItem(
                  icon: Icons.add_task_rounded,
                  label: 'Nova tarefa',
                  onPressed: () => showTaskEditor(context),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Rail "create" button that opens a menu for a new task or habit.
class _RailCreateButton extends StatelessWidget {
  const _RailCreateButton();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final item = MenuItemButton.styleFrom(
      foregroundColor: cs.onPrimaryContainer,
      iconColor: cs.onPrimaryContainer,
      textStyle: Theme.of(context).textTheme.titleSmall,
      minimumSize: const Size(200, 56),
      padding: const EdgeInsets.symmetric(horizontal: 20),
    );
    return MenuAnchor(
      alignmentOffset: const Offset(8, 0),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(cs.primaryContainer),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppShapes.large)),
          ),
        ),
      ),
      menuChildren: [
        MenuItemButton(
          style: item,
          leadingIcon: const Icon(Icons.add_task_rounded),
          onPressed: () => showTaskEditor(context),
          child: const Text('Nova tarefa'),
        ),
        MenuItemButton(
          style: item,
          leadingIcon: const Icon(Icons.self_improvement_rounded),
          onPressed: () => showHabitEditor(context),
          child: const Text('Novo hábito'),
        ),
      ],
      builder: (context, menu, _) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        child: FloatingActionButton(
          heroTag: null,
          tooltip: 'Criar',
          elevation: 0,
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          child: const Icon(Icons.add_rounded),
        ),
      ),
    );
  }
}
