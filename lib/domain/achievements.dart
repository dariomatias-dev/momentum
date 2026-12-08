import 'package:momentum/domain/insights.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/domain/models/task.dart';

enum AchievementKind { streak, tasks, perfectDays, habits }

/// A milestone with its current progress.
class Achievement {
  const Achievement({
    required this.id,
    required this.kind,
    required this.title,
    required this.description,
    required this.goal,
    required this.value,
  });

  final String id;
  final AchievementKind kind;
  final String title;
  final String description;
  final int goal;
  final int value;

  bool get unlocked => value >= goal;
  double get ratio => (value / goal).clamp(0, 1);
}

abstract final class Achievements {
  static List<Achievement> evaluate(
    List<Task> tasks,
    List<Habit> habits,
    DateTime today,
  ) {
    final streak = habits.fold(0, (best, h) {
      final s = Insights.bestStreak(h, today);
      return s > best ? s : best;
    });
    final done = Insights.tasksCompleted(tasks);
    final perfect = Insights.perfectDays(habits, today);

    Achievement a(
      String id,
      AchievementKind kind,
      String title,
      String description,
      int goal,
      int value,
    ) => Achievement(
      id: id,
      kind: kind,
      title: title,
      description: description,
      goal: goal,
      value: value,
    );

    return [
      a(
        'habits3',
        AchievementKind.habits,
        'Rotina montada',
        'Crie 3 hábitos',
        3,
        habits.length,
      ),
      a(
        'tasks10',
        AchievementKind.tasks,
        'Primeiros passos',
        'Conclua 10 tarefas',
        10,
        done,
      ),
      a(
        'streak7',
        AchievementKind.streak,
        'Semana firme',
        'Sequência de 7 dias em um hábito',
        7,
        streak,
      ),
      a(
        'perfect1',
        AchievementKind.perfectDays,
        'Dia perfeito',
        'Cumpra todos os hábitos de um dia',
        1,
        perfect,
      ),
      a(
        'tasks100',
        AchievementKind.tasks,
        'Centena',
        'Conclua 100 tarefas',
        100,
        done,
      ),
      a(
        'streak30',
        AchievementKind.streak,
        'Um mês de constância',
        'Sequência de 30 dias em um hábito',
        30,
        streak,
      ),
      a(
        'perfect7',
        AchievementKind.perfectDays,
        'Sete dias perfeitos',
        'Acumule 7 dias perfeitos',
        7,
        perfect,
      ),
      a(
        'streak100',
        AchievementKind.streak,
        'Cem dias',
        'Sequência de 100 dias em um hábito',
        100,
        streak,
      ),
      a(
        'tasks500',
        AchievementKind.tasks,
        'Imparável',
        'Conclua 500 tarefas',
        500,
        done,
      ),
    ];
  }

  /// Unlocked achievements that are not in [seen].
  static List<Achievement> fresh(List<Achievement> all, Set<String> seen) => [
    for (final a in all)
      if (a.unlocked && !seen.contains(a.id)) a,
  ];
}
