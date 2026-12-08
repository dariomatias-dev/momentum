import 'package:app_ui/app_ui.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/domain/models/recurrence.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/ui/core/presentation/model_visuals.dart';
import 'package:momentum/ui/core/widgets/notification_prompt.dart';
import 'package:momentum/ui/tasks/widgets/task_editor_fields.dart';
import 'package:momentum/utils/dates.dart';
import 'package:momentum/utils/ids.dart';

Future<void> showTaskEditor(BuildContext context, {Task? task}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => TaskEditor(task: task),
  );
}

enum _DuePreset { today, tomorrow, nextWeek, none, custom }

class TaskEditor extends StatefulWidget {
  const TaskEditor({super.key, this.task});

  final Task? task;

  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  late final _title = TextEditingController(text: widget.task?.title ?? '');
  late final _notes = TextEditingController(text: widget.task?.notes ?? '');
  late Priority _priority = widget.task?.priority ?? Priority.medium;
  late TaskCategory _category = widget.task?.category ?? TaskCategory.personal;
  late DateTime? _due = widget.task == null ? Dates.today() : widget.task!.due;
  late int? _time = widget.task?.time;
  late Recurrence? _recurrence = widget.task?.recurrence;
  late bool _remind = widget.task?.remind ?? false;
  late List<Subtask> _subtasks = widget.task?.subtasks ?? const [];

  bool get _editing => widget.task != null;

  final _titleFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.task == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) focusAfterEntrance(context, _titleFocus);
      });
    }
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleFocus.dispose();
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  _DuePreset get _preset {
    if (_due == null) return _DuePreset.none;
    final today = Dates.today();
    if (Dates.sameDay(_due!, today)) return _DuePreset.today;
    if (Dates.sameDay(_due!, Dates.addDays(today, 1))) {
      return _DuePreset.tomorrow;
    }
    if (Dates.sameDay(_due!, Dates.addDays(today, 7))) {
      return _DuePreset.nextWeek;
    }
    return _DuePreset.custom;
  }

  Future<void> _pickDate() async {
    final today = Dates.today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _due ?? today,
      firstDate: Dates.addDays(today, -365),
      lastDate: Dates.addDays(today, 365 * 3),
    );
    if (picked != null) _setDue(Dates.dayOf(picked));
  }

  void _setDue(DateTime? due) => setState(() {
    _due = due;
    if (due == null) {
      _time = null;
      _recurrence = null;
      _remind = false;
    }
  });

  Future<void> _pickTime() async {
    final m = await pickMinutes(context, _time);
    if (m != null) setState(() => _time = m);
  }

  Future<void> _pickRecurrence() async {
    final result = await showRecurrencePicker(
      context,
      current: _recurrence,
      anchor: _due ?? Dates.today(),
    );
    if (result == null) return;
    setState(() {
      _recurrence = result.$1;
      if (_recurrence != null) _due ??= Dates.today();
    });
  }

  Future<void> _toggleRemind(bool on) async {
    if (on && !await ensureNotifications(context)) return;
    if (mounted) setState(() => _remind = on);
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final tasks = context.tasks;
    if (_editing) {
      tasks.update(
        widget.task!.copyWith(
          title: title,
          notes: _notes.text.trim(),
          priority: _priority,
          category: _category,
          due: () => _due,
          time: () => _time,
          recurrence: () => _recurrence,
          subtasks: _subtasks,
          remind: _remind,
        ),
      );
    } else {
      tasks.add(
        Task(
          id: newId('t'),
          title: title,
          notes: _notes.text.trim(),
          priority: _priority,
          category: _category,
          due: _due,
          time: _time,
          recurrence: _recurrence,
          subtasks: _subtasks,
          remind: _remind,
          createdAt: DateTime.now(),
        ),
      );
    }
    context.haptic(HapticKind.medium);
    final when = _due == null
        ? ''
        : ' para ${Dates.relative(_due!).toLowerCase()}';
    AppToast.show(
      context,
      _editing ? 'Alterações salvas' : 'Tarefa adicionada$when',
      icon: _editing ? Icons.check_rounded : Icons.add_task_rounded,
      tone: ToastTone.success,
    );
    _saved = true;
    Navigator.pop(context);
  }

  void _delete() {
    context.haptic(HapticKind.heavy);
    final undo = context.tasks.remove(widget.task!.id);
    AppToast.undoable(context, '“${widget.task!.title}” excluída', undo);
    _saved = true;
    Navigator.pop(context);
  }

  bool _saved = false;

  bool get _dirty {
    final t = widget.task;
    if (t == null) {
      return _title.text.trim().isNotEmpty ||
          _notes.text.trim().isNotEmpty ||
          _subtasks.isNotEmpty;
    }
    return _title.text.trim() != t.title ||
        _notes.text.trim() != t.notes ||
        _priority != t.priority ||
        _category != t.category ||
        _due != t.due ||
        _time != t.time ||
        _recurrence != t.recurrence ||
        _remind != t.remind ||
        !listEquals(
          [for (final x in _subtasks) (x.title, x.done)],
          [for (final x in t.subtasks) (x.title, x.done)],
        );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final canSave = _title.text.trim().isNotEmpty;

    return PopScope(
      canPop: _saved || !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await confirmDiscard(context)) {
          _saved = true;
          navigator.pop();
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(24, 0, 24, sheetBottomGap(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _editing ? 'Editar tarefa' : 'Nova tarefa',
                style: text.labelLarge!.copyWith(color: cs.primary),
              ),
              TextField(
                onTapOutside: dismissKeyboard,
                controller: _title,
                focusNode: _titleFocus,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
                style: text.headlineSmall,
                decoration: const InputDecoration(
                  hintText: 'O que precisa ser feito?',
                  filled: false,
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
              TextField(
                onTapOutside: dismissKeyboard,
                controller: _notes,
                maxLines: 3,
                minLines: 1,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Notas (opcional)',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SectionHeader(
                'Checklist',
                padding: EdgeInsets.fromLTRB(4, 24, 4, 4),
              ),
              ChecklistEditor(
                items: _subtasks,
                onChanged: (v) => setState(() => _subtasks = v),
              ),
              const SectionHeader.compact('Prioridade'),
              ConnectedButtonGroup<Priority>(
                selected: _priority,
                onChanged: (p) => setState(() => _priority = p),
                items: [
                  for (final p in Priority.values)
                    ButtonGroupItem(
                      value: p,
                      label: p.label,
                      icon: _PriorityGlyph(priority: p),
                    ),
                ],
              ),
              const SectionHeader.compact('Quando'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _DueChip(
                    label: 'Hoje',
                    icon: Icons.today_rounded,
                    selected: _preset == _DuePreset.today,
                    onSelected: () => _setDue(Dates.today()),
                  ),
                  _DueChip(
                    label: 'Amanhã',
                    icon: Icons.wb_twilight_rounded,
                    selected: _preset == _DuePreset.tomorrow,
                    onSelected: () => _setDue(Dates.addDays(Dates.today(), 1)),
                  ),
                  _DueChip(
                    label: 'Em 1 semana',
                    icon: Icons.date_range_rounded,
                    selected: _preset == _DuePreset.nextWeek,
                    onSelected: () => _setDue(Dates.addDays(Dates.today(), 7)),
                  ),
                  _DueChip(
                    label: 'Sem data',
                    icon: Icons.all_inclusive_rounded,
                    selected: _preset == _DuePreset.none,
                    onSelected: () => _setDue(null),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SegmentedGroup(
                color: Theme.of(context).colorScheme.recessed,
                children: [
                  PickerTile(
                    icon: Icons.event_rounded,
                    title: 'Data',
                    value: _due == null ? 'Sem data' : _dueLabel(_due!),
                    isSet: _due != null,
                    onTap: _pickDate,
                  ),
                  PickerTile(
                    icon: Icons.schedule_rounded,
                    title: 'Horário',
                    subtitle: _due == null ? 'Defina uma data antes' : null,
                    value: _time == null ? 'Dia todo' : Dates.clock(_time!),
                    isSet: _time != null,
                    onTap: _due == null ? null : _pickTime,
                    onClear: () => setState(() => _time = null),
                    clearTooltip: 'Remover horário',
                  ),
                  PickerTile(
                    icon: Icons.repeat_rounded,
                    title: 'Repetir',
                    value: _recurrence?.label ?? 'Não repete',
                    isSet: _recurrence != null,
                    onTap: _pickRecurrence,
                    onClear: () => setState(() => _recurrence = null),
                    clearTooltip: 'Não repetir',
                  ),
                  SwitchTile(
                    icon: Icons.notifications_rounded,
                    title: 'Lembrete',
                    subtitle: _due == null
                        ? 'Defina uma data antes'
                        : _time == null
                        ? 'Às 09:00 do dia'
                        : 'Às ${Dates.clock(_time!)}',
                    value: _remind,
                    onChanged: _due == null ? null : _toggleRemind,
                  ),
                ],
              ),
              const SectionHeader.compact('Categoria'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in TaskCategory.values)
                    ChoiceChip(
                      avatar: ChipAvatar(c.icon, selected: _category == c),
                      label: Text(c.label),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              EditorActions(
                primaryLabel: _editing ? 'Salvar' : 'Adicionar',
                primaryIcon: _editing ? Icons.check_rounded : Icons.add_rounded,
                onPrimary: canSave ? _save : null,
                onDelete: _editing ? _delete : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "Hoje", "Amanhã" or "qui, 10 de dez".
  String _dueLabel(DateTime d) => switch (_preset) {
    _DuePreset.today || _DuePreset.tomorrow => Dates.relative(d),
    _ => DateFormat("EEE, d 'de' MMM", Dates.locale).format(d),
  };
}

class _PriorityGlyph extends StatelessWidget {
  const _PriorityGlyph({required this.priority});

  final Priority priority;

  @override
  Widget build(BuildContext context) {
    return ShapeBlob(
      shape: priority.shape,
      color: IconTheme.of(context).color!,
      size: 14,
    );
  }
}

/// Quick due-date preset in the "Quando" row.
class _DueChip extends StatelessWidget {
  const _DueChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    avatar: ChipAvatar(icon, selected: selected),
    label: Text(label),
    selected: selected,
    onSelected: (_) => onSelected(),
  );
}
