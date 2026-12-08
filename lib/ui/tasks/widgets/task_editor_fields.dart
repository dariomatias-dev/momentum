import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/domain/models/recurrence.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/utils/dates.dart';
import 'package:momentum/utils/ids.dart';

/// Bottom sheet to choose how a task repeats. Resolves to `(recurrence,)`,
/// or null when dismissed.
Future<(Recurrence?,)?> showRecurrencePicker(
  BuildContext context, {
  required Recurrence? current,
  required DateTime anchor,
}) => showModalBottomSheet<(Recurrence?,)>(
  context: context,
  useSafeArea: true,
  builder: (_) => _RecurrenceSheet(current: current, anchor: anchor),
);

class _RecurrenceSheet extends StatefulWidget {
  const _RecurrenceSheet({required this.current, required this.anchor});

  final Recurrence? current;
  final DateTime anchor;

  @override
  State<_RecurrenceSheet> createState() => _RecurrenceSheetState();
}

class _RecurrenceSheetState extends State<_RecurrenceSheet> {
  late RecurrenceKind? _kind = widget.current?.kind;
  late Set<int> _weekdays = widget.current?.kind == RecurrenceKind.weekly
      ? {...widget.current!.weekdays}
      : {widget.anchor.weekday};

  Recurrence? get _value => switch (_kind) {
    null => null,
    RecurrenceKind.daily => const Recurrence.daily(),
    RecurrenceKind.weekly => Recurrence.weekly(_weekdays),
    RecurrenceKind.monthly => Recurrence.monthly(widget.anchor.day),
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    _RecurrenceOption option(
      RecurrenceKind? kind,
      String label,
      IconData icon,
    ) => _RecurrenceOption(
      label: label,
      icon: icon,
      selected: _kind == kind,
      onTap: () => setState(() => _kind = kind),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(8, 0, 8, sheetBottomGap(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text('Repetir', style: text.titleLarge),
          ),
          option(null, 'Não repete', Icons.block_rounded),
          option(RecurrenceKind.daily, 'Todo dia', Icons.today_rounded),
          option(RecurrenceKind.weekly, 'Toda semana', Icons.view_week_rounded),
          if (_kind == RecurrenceKind.weekly)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: WeekdayPicker(
                selected: _weekdays,
                onChanged: (d) => setState(() => _weekdays = d),
              ),
            ),
          option(
            RecurrenceKind.monthly,
            'Todo mês, no dia ${widget.anchor.day}',
            Icons.calendar_month_rounded,
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FilledButton(
              clipBehavior: Clip.antiAlias,
              onPressed: _kind == RecurrenceKind.weekly && _weekdays.isEmpty
                  ? null
                  : () => Navigator.pop(context, (_value,)),
              child: const Text('Aplicar'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Seven round toggles, Monday first.
class WeekdayPicker extends StatelessWidget {
  const WeekdayPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var d = 1; d <= 7; d++)
          Semantics(
            button: true,
            selected: selected.contains(d),
            label: Dates.weekdayLong(d),
            child: InkResponse(
              onTap: () {
                final next = {...selected};
                if (!next.remove(d)) next.add(d);
                onChanged(next);
              },
              radius: 24,
              child: AnimatedContainer(
                duration: Durations.short3,
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected.contains(d) ? cs.primary : cs.recessed,
                ),
                child: Text(
                  Dates.weekdayLetter(d),
                  style: text.labelLarge!.copyWith(
                    color: selected.contains(d)
                        ? cs.onPrimary
                        : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Editable checklist: toggle, rename inline, remove, and add new items.
class ChecklistEditor extends StatefulWidget {
  const ChecklistEditor({
    super.key,
    required this.items,
    required this.onChanged,
  });

  final List<Subtask> items;
  final ValueChanged<List<Subtask>> onChanged;

  @override
  State<ChecklistEditor> createState() => _ChecklistEditorState();
}

class _ChecklistEditorState extends State<ChecklistEditor> {
  final _input = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add() {
    final title = _input.text.trim();
    if (title.isEmpty) return;
    widget.onChanged([...widget.items, Subtask(id: newId('s'), title: title)]);
    _input.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final s in widget.items)
          Row(
            key: ValueKey(s.id),
            children: [
              Checkbox(
                value: s.done,
                onChanged: (v) => widget.onChanged([
                  for (final x in widget.items)
                    x.id == s.id ? x.copyWith(done: v ?? false) : x,
                ]),
              ),
              Expanded(
                child: Text(
                  s.title,
                  style: text.bodyLarge!.copyWith(
                    decoration: s.done ? TextDecoration.lineThrough : null,
                    color: s.done ? cs.onSurfaceVariant : null,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Remover item',
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () => widget.onChanged([
                  for (final x in widget.items)
                    if (x.id != s.id) x,
                ]),
              ),
            ],
          ),
        TextField(
          controller: _input,
          focusNode: _focus,
          onTapOutside: dismissKeyboard,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _add(),
          decoration: InputDecoration(
            hintText: 'Adicionar item',
            prefixIcon: const Icon(Icons.add_rounded),
            suffixIcon: ListenableBuilder(
              listenable: _input,
              builder: (context, _) => _input.text.trim().isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      tooltip: 'Adicionar',
                      icon: const Icon(Icons.keyboard_return_rounded),
                      onPressed: _add,
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One row of the repeat sheet, checked when selected.
class _RecurrenceOption extends StatelessWidget {
  const _RecurrenceOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: selected ? cs.primary : null),
      title: Text(label),
      trailing: selected ? Icon(Icons.check_rounded, color: cs.primary) : null,
      selected: selected,
      onTap: onTap,
    );
  }
}
