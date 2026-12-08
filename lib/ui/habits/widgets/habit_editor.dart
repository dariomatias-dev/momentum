import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/ui/core/presentation/model_visuals.dart';
import 'package:momentum/ui/core/presentation/theme_visuals.dart';
import 'package:momentum/ui/core/widgets/notification_prompt.dart';
import 'package:momentum/utils/dates.dart';
import 'package:momentum/utils/ids.dart';

Future<void> showHabitEditor(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => HabitEditor(habit: habit),
  );
}

class HabitEditor extends StatefulWidget {
  const HabitEditor({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditor> createState() => _HabitEditorState();
}

class _HabitEditorState extends State<HabitEditor> {
  late final _name = TextEditingController(text: widget.habit?.name ?? '');
  late String _icon = widget.habit?.iconKey ?? 'water';
  late double _hue = widget.habit?.hue ?? HabitColors.hues[6];
  late MShape _shape = widget.habit?.shape ?? MShape.cookie9;
  late Set<int> _days = {...?widget.habit?.weekdays};
  late int _target = widget.habit?.target ?? 1;
  late final _unit = TextEditingController(text: widget.habit?.unit ?? '');
  late int? _reminder = widget.habit?.reminder;

  bool get _editing => widget.habit != null;

  final _titleFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.habit == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) focusAfterEntrance(context, _titleFocus);
      });
    }
    if (_days.isEmpty) _days = {1, 2, 3, 4, 5, 6, 7};
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleFocus.dispose();
    _name.dispose();
    _unit.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty || _days.isEmpty) return;
    final habits = context.habits;
    if (_editing) {
      habits.update(
        widget.habit!.copyWith(
          name: name,
          iconKey: _icon,
          hue: _hue,
          shapeKey: _shape.name,
          weekdays: _days,
          target: _target,
          unit: _target > 1 ? _unit.text.trim() : '',
          reminder: () => _reminder,
        ),
      );
    } else {
      habits.add(
        Habit(
          id: newId('h'),
          name: name,
          iconKey: _icon,
          hue: _hue,
          shapeKey: _shape.name,
          weekdays: _days,
          target: _target,
          unit: _target > 1 ? _unit.text.trim() : '',
          reminder: _reminder,
          createdAt: DateTime.now(),
        ),
      );
    }
    context.haptic(HapticKind.medium);
    AppToast.show(
      context,
      _editing ? 'Hábito atualizado' : 'Hábito “$name” criado',
      icon: _editing ? Icons.check_rounded : Icons.self_improvement_rounded,
      tone: ToastTone.success,
    );
    _saved = true;
    Navigator.pop(context);
  }

  bool _saved = false;

  bool get _dirty {
    final h = widget.habit;
    if (h == null) return _name.text.trim().isNotEmpty;
    return _name.text.trim() != h.name ||
        _icon != h.iconKey ||
        _hue != h.hue ||
        _shape != h.shape ||
        _days.length != h.weekdays.length ||
        !_days.containsAll(h.weekdays) ||
        _target != h.target ||
        (_target > 1 && _unit.text.trim() != h.unit) ||
        _reminder != h.reminder;
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final hs = HabitColors.of(_hue, brightness);
    final text = Theme.of(context).textTheme;
    final canSave = _name.text.trim().isNotEmpty && _days.isNotEmpty;

    // The whole sheet previews the habit's own palette as you pick it.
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
      child: AnimatedTheme(
        duration: Motion.effects(context).duration,
        data: Theme.of(context).copyWith(colorScheme: hs),
        child: Material(
          type: MaterialType.transparency,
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
                  Row(
                    children: [
                      AnimatedShape(
                        shape: _shape,
                        color: hs.primaryContainer,
                        size: 72,
                        child: Icon(
                          habitIcons[_icon],
                          size: 32,
                          color: hs.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: _name,
                          focusNode: _titleFocus,
                          textCapitalization: TextCapitalization.sentences,
                          style: text.headlineSmall,
                          decoration: const InputDecoration(
                            hintText: 'Nome do hábito',
                            filled: false,
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SectionHeader.compact('Ícone'),
                  SizedBox(
                    height: 56,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final e in habitIcons.entries)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: IconButton(
                              isSelected: _icon == e.key,
                              tooltip: e.key,
                              style: IconButton.styleFrom(
                                minimumSize: const Size.square(52),
                                backgroundColor: _icon == e.key
                                    ? hs.primary
                                    : hs.surfaceContainerHighest,
                                foregroundColor: _icon == e.key
                                    ? hs.onPrimary
                                    : hs.onSurfaceVariant,
                              ),
                              onPressed: () => setState(() => _icon = e.key),
                              icon: Icon(e.value),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SectionHeader.compact('Cor'),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final h in HabitColors.hues)
                        SwatchButton(
                          color: HabitColors.of(h, brightness).primary,
                          onColor: HabitColors.of(h, brightness).onPrimary,
                          selected: h == _hue,
                          onTap: () => setState(() => _hue = h),
                          label: 'Cor ${HabitColors.hues.indexOf(h) + 1}',
                        ),
                    ],
                  ),
                  const SectionHeader.compact('Forma'),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final s in MShape.avatarShapes)
                        SwatchButton(
                          onColor: hs.onPrimary,
                          color: s == _shape
                              ? hs.primary
                              : hs.surfaceContainerHighest,
                          shape: s,
                          selected: s == _shape,
                          onTap: () => setState(() => _shape = s),
                          label: 'Forma ${s.name}',
                        ),
                    ],
                  ),
                  const SectionHeader.compact('Frequência'),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final preset in const [
                        ('Todo dia', {1, 2, 3, 4, 5, 6, 7}),
                        ('Dias úteis', {1, 2, 3, 4, 5}),
                        ('Fins de semana', {6, 7}),
                      ])
                        ChoiceChip(
                          label: Text(preset.$1),
                          selected:
                              _days.length == preset.$2.length &&
                              _days.containsAll(preset.$2),
                          onSelected: (_) =>
                              setState(() => _days = {...preset.$2}),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var d = 1; d <= 7; d++)
                        _DayToggle(
                          weekday: d,
                          selected: _days.contains(d),
                          scheme: hs,
                          onTap: () => setState(() {
                            _days.contains(d) ? _days.remove(d) : _days.add(d);
                          }),
                        ),
                    ],
                  ),
                  if (_days.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Escolha ao menos um dia.',
                        style: text.bodySmall!.copyWith(color: hs.error),
                      ),
                    ),
                  const SectionHeader.compact('Meta diária'),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        tooltip: 'Diminuir meta',
                        onPressed: _target > 1
                            ? () => setState(() => _target--)
                            : null,
                        icon: const Icon(Icons.remove_rounded),
                      ),
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            _target == 1 ? 'Uma vez' : '$_target vezes',
                            textAlign: TextAlign.center,
                            style: text.titleLarge,
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Aumentar meta',
                        onPressed: _target < 99
                            ? () => setState(() => _target++)
                            : null,
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                  AnimatedSize(
                    duration: Motion.spatial(context).duration,
                    curve: Motion.spatial(context).curve,
                    alignment: Alignment.topCenter,
                    child: _target > 1
                        ? Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: TextField(
                              controller: _unit,
                              onTapOutside: dismissKeyboard,
                              maxLength: 16,
                              decoration: const InputDecoration(
                                hintText: 'Unidade (copos, páginas...)',
                                prefixIcon: Icon(Icons.straighten_rounded),
                                counterText: '',
                              ),
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                  const SectionHeader.compact('Lembrete'),
                  SegmentedGroup(
                    color: Theme.of(context).colorScheme.recessed,
                    children: [
                      PickerTile(
                        icon: Icons.notifications_rounded,
                        title: 'Horário do lembrete',
                        subtitle: 'Nos dias marcados',
                        value: _reminder == null
                            ? 'Sem lembrete'
                            : Dates.clock(_reminder!),
                        isSet: _reminder != null,
                        onTap: _pickReminder,
                        onClear: () => setState(() => _reminder = null),
                        clearTooltip: 'Remover lembrete',
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  EditorActions(
                    primaryLabel: _editing ? 'Salvar' : 'Criar hábito',
                    primaryIcon: _editing
                        ? Icons.check_rounded
                        : Icons.add_rounded,
                    onPrimary: canSave ? _save : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickReminder() async {
    final m = await pickMinutes(context, _reminder ?? 8 * 60);
    if (m == null || !mounted) return;
    if (!await ensureNotifications(context)) return;
    setState(() => _reminder = m);
  }
}

class _DayToggle extends StatelessWidget {
  const _DayToggle({
    required this.weekday,
    required this.selected,
    required this.scheme,
    required this.onTap,
  });

  final int weekday;
  final bool selected;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: Dates.weekdayLong(weekday),
      excludeSemantics: true,
      child: ShapeButton(
        shape: selected ? MShape.cookie6 : MShape.circle,
        color: selected ? scheme.primary : scheme.surfaceContainerHighest,
        size: 42,
        stateLayerColor: selected ? scheme.onPrimary : scheme.onSurface,
        onTap: onTap,
        child: Text(
          Dates.weekdayLetter(weekday),
          style: text.labelLarge!.copyWith(
            color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
