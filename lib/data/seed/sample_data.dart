import 'dart:math' as math;

import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/domain/models/recurrence.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/utils/dates.dart';

/// Deterministic demo content so the stats screens have something to show.
abstract final class SampleData {
  static int _seq = 0;
  static String _id(String p) =>
      '$p-${DateTime.now().microsecondsSinceEpoch}-${_seq++}';

  static List<Habit> habits(DateTime now) {
    final day0 = Dates.today(now);
    final rnd = math.Random(7);
    Habit make(
      String name,
      String icon,
      double hue,
      String shape,
      Set<int> days,
      double adherence, {
      int target = 1,
      String unit = '',
      int today = 0,
      int? reminder,
    }) {
      final created = Dates.addDays(day0, -75);
      final done = <String>{};
      for (var i = 1; i <= 75; i++) {
        final d = Dates.addDays(day0, -i);
        // Recent weeks are a little stronger: momentum!
        final boost = i < 14 ? 0.1 : 0.0;
        if (days.contains(d.weekday) && rnd.nextDouble() < adherence + boost) {
          done.add(Dates.key(d));
        }
      }
      return Habit(
        id: _id('h'),
        name: name,
        iconKey: icon,
        hue: hue,
        shapeKey: shape,
        weekdays: days,
        completions: done,
        target: target,
        unit: unit,
        progress: today > 0 ? {Dates.key(day0): today} : const {},
        reminder: reminder,
        createdAt: created,
      );
    }

    const every = {1, 2, 3, 4, 5, 6, 7};
    return [
      make(
        'Beber água',
        'water',
        215,
        'cookie9',
        every,
        0.82,
        target: 8,
        unit: 'copos',
        today: 5,
      ),
      make('Ler 20 páginas', 'book', 32, 'clover4', every, 0.7),
      make('Meditar', 'meditate', 285, 'flower', every, 0.6, reminder: 7 * 60),
      make('Treinar', 'fitness', 150, 'sunny', {1, 3, 5}, 0.75),
      make('Sem celular após 22h', 'phone_off', 330, 'gem', {
        1,
        2,
        3,
        4,
        5,
      }, 0.55),
    ];
  }

  static List<Task> tasks(DateTime now) {
    final today = Dates.today(now);
    final rnd = math.Random(11);
    final tasks = <Task>[];

    Task t(
      String title,
      Priority p,
      TaskCategory c, {
      int? dueIn,
      String notes = '',
      int? doneAgo,
      int? time,
      Recurrence? repeat,
      List<String> checklist = const [],
      int checked = 0,
    }) {
      final created = Dates.addDays(today, -(doneAgo ?? 0) - 3);
      return Task(
        id: _id('t'),
        title: title,
        notes: notes,
        priority: p,
        category: c,
        due: dueIn == null ? null : Dates.addDays(today, dueIn),
        time: time,
        recurrence: repeat,
        subtasks: [
          for (var i = 0; i < checklist.length; i++)
            Subtask(id: _id('s'), title: checklist[i], done: i < checked),
        ],
        createdAt: created,
        completedAt: doneAgo == null
            ? null
            : Dates.addDays(today, -doneAgo).add(
                Duration(hours: 9 + rnd.nextInt(10), minutes: rnd.nextInt(60)),
              ),
      );
    }

    tasks.addAll([
      t(
        'Fazer compras do mês',
        Priority.urgent,
        TaskCategory.errands,
        dueIn: 0,
        time: 14 * 60,
        notes: 'Conferir as promoções do encarte antes de sair.',
        checklist: const ['Arroz e feijão', 'Frutas', 'Produtos de limpeza'],
        checked: 1,
      ),
      t('Agendar dentista', Priority.high, TaskCategory.health, dueIn: -1),
      t(
        'Buscar remédio na farmácia',
        Priority.low,
        TaskCategory.errands,
        dueIn: 0,
      ),
      t(
        'Estudar para a prova de inglês',
        Priority.medium,
        TaskCategory.study,
        dueIn: 0,
      ),
      t(
        'Planejar a semana',
        Priority.high,
        TaskCategory.personal,
        dueIn: 1,
        repeat: Recurrence.weekly({Dates.addDays(today, 1).weekday}),
      ),
      t(
        'Trocar filtro do ar',
        Priority.low,
        TaskCategory.home,
        dueIn: 3,
        repeat: Recurrence.monthly(Dates.addDays(today, 3).day),
      ),
      t('Renovar a CNH', Priority.high, TaskCategory.personal, dueIn: 5),
      t('Organizar fotos da viagem', Priority.low, TaskCategory.personal),
      t(
        'Matricular no curso de culinária',
        Priority.medium,
        TaskCategory.study,
      ),
      t(
        'Entregar a escala do mês',
        Priority.medium,
        TaskCategory.work,
        dueIn: 0,
        doneAgo: 0,
      ),
    ]);

    // History for the statistics screens.
    const titles = [
      ('Fechar o caixa', TaskCategory.work),
      ('Lavar roupa', TaskCategory.home),
      ('Correr 5 km', TaskCategory.health),
      ('Lição de inglês', TaskCategory.study),
      ('Pagar contas', TaskCategory.errands),
      ('Ligar para a família', TaskCategory.personal),
      ('Reunião com a equipe', TaskCategory.work),
      ('Regar as plantas', TaskCategory.home),
    ];
    for (var day = 1; day <= 60; day++) {
      final count = rnd.nextInt(day < 10 ? 5 : 4);
      for (var k = 0; k < count; k++) {
        final pick = titles[rnd.nextInt(titles.length)];
        tasks.add(
          t(
            pick.$1,
            Priority.values[rnd.nextInt(4)],
            pick.$2,
            dueIn: -day,
            doneAgo: day,
          ),
        );
      }
    }
    return tasks;
  }
}
