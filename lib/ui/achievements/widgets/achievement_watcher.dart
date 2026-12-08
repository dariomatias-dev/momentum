import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/domain/achievements.dart';
import 'package:momentum/ui/achievements/widgets/achievement_widgets.dart';
import 'package:momentum/utils/dates.dart';

/// Watches progress and celebrates newly unlocked achievements with confetti
/// and a toast. Milestones already reached on first run are marked as seen
/// silently, so existing data never triggers a burst of celebrations.
class AchievementWatcher extends StatefulWidget {
  const AchievementWatcher({super.key, required this.child});

  final Widget child;

  @override
  State<AchievementWatcher> createState() => _AchievementWatcherState();
}

class _AchievementWatcherState extends State<AchievementWatcher> {
  Listenable? _sources;
  Timer? _debounce;
  bool _play = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sources = Listenable.merge([context.tasks, context.habits]);
    if (_sources == null) {
      _sources = sources..addListener(_schedule);
      final silent = context.settings.value.seenAchievements.isEmpty;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _check(silent: silent),
      );
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _sources?.removeListener(_schedule);
    super.dispose();
  }

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 900), _check);
  }

  void _check({bool silent = false}) {
    if (!mounted) return;
    final settings = context.settings;
    final all = Achievements.evaluate(
      context.tasks.tasks,
      context.habits.habits,
      Dates.today(),
    );
    final fresh = Achievements.fresh(all, settings.value.seenAchievements);
    if (fresh.isEmpty) return;
    settings.update(
      (s) => s.copyWith(
        seenAchievements: {...s.seenAchievements, ...fresh.map((a) => a.id)},
      ),
    );
    if (silent) return;
    final a = fresh.last;
    setState(() => _play = true);
    context.haptic(HapticKind.heavy);
    AppToast.show(
      context,
      'Conquista: ${a.title}',
      icon: a.icon,
      tone: ToastTone.success,
      duration: const Duration(milliseconds: 3500),
    );
    Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _play = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: ShapeConfetti(
              play: _play,
              count: 48,
              colors: [
                cs.primary,
                cs.tertiary,
                cs.secondary,
                cs.tertiaryContainer,
                cs.primaryContainer,
              ],
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ],
    );
  }
}
