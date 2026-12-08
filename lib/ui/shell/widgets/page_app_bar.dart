import 'package:material_ui/material_ui.dart';
import 'package:momentum/ui/settings/widgets/settings_page.dart';

class SettingsAction extends StatelessWidget {
  const SettingsAction({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: IconButton(
        tooltip: 'Ajustes',
        icon: const Icon(Icons.tune_rounded),
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage())),
      ),
    );
  }
}

/// Pinned page header: headline-sized title, no dead space, and a hairline
/// that appears only once content scrolls underneath.
class ExpressiveSliverAppBar extends StatelessWidget {
  const ExpressiveSliverAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [SettingsAction()],
    this.backgroundColor,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return SliverAppBar(
      pinned: true,
      toolbarHeight: subtitle == null ? 72 : 84,
      titleSpacing: 20,
      backgroundColor: backgroundColor,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (subtitle != null)
            Text(
              subtitle!,
              style: text.labelLarge!.copyWith(color: cs.onSurfaceVariant),
            ),
          Text(title, style: text.headlineMedium),
        ],
      ),
      actions: actions,
    );
  }
}

/// Space after the last item of a page: a comfortable margin plus the
/// system gesture area (when no bottom bar already covers it), and room for
/// the FAB when [fab] is true.
class BottomClearance extends StatelessWidget {
  const BottomClearance({super.key, this.fab = true});

  final bool fab;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: SizedBox(
      height: (fab ? 96 : 32) + MediaQuery.paddingOf(context).bottom,
    ),
  );
}
