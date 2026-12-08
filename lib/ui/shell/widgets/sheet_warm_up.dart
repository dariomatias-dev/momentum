import 'package:material_ui/material_ui.dart';
import 'package:momentum/ui/habits/widgets/habit_editor.dart';
import 'package:momentum/ui/tasks/widgets/task_editor.dart';

/// Builds the editors once, offstage, right after the shell appears. The
/// first real open then reuses warm text layout and font variations instead
/// of paying for them in the sheet's first animation frame (which made the
/// entrance jump straight to the end).
class SheetWarmUp extends StatefulWidget {
  const SheetWarmUp({super.key});

  @override
  State<SheetWarmUp> createState() => _SheetWarmUpState();
}

class _SheetWarmUpState extends State<SheetWarmUp> {
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _done = true);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return const SizedBox.shrink();
    return const Offstage(
      child: ExcludeFocus(
        child: Material(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [TaskEditor(), HabitEditor()],
          ),
        ),
      ),
    );
  }
}
