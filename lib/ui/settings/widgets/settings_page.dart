import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/ui/settings/widgets/settings_sections.dart';
import 'package:momentum/ui/shell/widgets/page_app_bar.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.settings;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.value;
        return Scaffold(
          body: ReadableWidth(
            child: CustomScrollView(
              slivers: [
                const SliverAppBar.large(title: Text('Ajustes')),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.list(
                    children: [
                      AppearanceSettings(settings: s),
                      MotionSettings(settings: s),
                      NotificationSettings(settings: s),
                      const DataSettings(),
                      const SettingsFooter(),
                    ],
                  ),
                ),
                const BottomClearance(fab: false),
              ],
            ),
          ),
        );
      },
    );
  }
}
