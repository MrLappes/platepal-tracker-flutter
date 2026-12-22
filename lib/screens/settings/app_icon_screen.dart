import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/services/app_icon_service.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

/// Settings > app icon: every launcher icon as a tile, the chosen one marked.
class AppIconScreen extends StatefulWidget {
  const AppIconScreen({super.key});

  @override
  State<AppIconScreen> createState() => _AppIconScreenState();
}

class _AppIconScreenState extends State<AppIconScreen> {
  AppIconChoice? _selected;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    AppIconChoice current = AppIconChoice.classic;
    try {
      current = await AppIconService.current();
    } on Exception catch (e) {
      debugPrint('Could not read the app icon: $e');
    }
    if (mounted) setState(() => _selected ??= current);
  }

  Future<void> _select(AppIconChoice choice) async {
    final AppIconChoice? previous = _selected;
    if (choice == previous) return;
    setState(() => _selected = choice);
    try {
      await AppIconService.select(choice);
    } on Exception catch (e) {
      debugPrint('Could not change the app icon: $e');
      if (!mounted) return;
      setState(() => _selected = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).screensAppIconChangeFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('${l10n.screensAppIconTitle.toUpperCase()} //')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.screensAppIconHint, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                const double gap = 12;
                // Two columns on phones; wider windows get more.
                final int columns = (constraints.maxWidth / 180).floor().clamp(2, 5);
                final double width =
                    (constraints.maxWidth - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final AppIconChoice choice in AppIconChoice.values)
                      SizedBox(
                        width: width.floorToDouble(),
                        child: _IconTile(
                          key: ValueKey('app-icon-${choice.name}'),
                          choice: choice,
                          label: _label(l10n, choice),
                          selected: choice == _selected,
                          onTap: _selected == null ? null : () => _select(choice),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  static String _label(AppLocalizations l10n, AppIconChoice choice) =>
      switch (choice) {
        AppIconChoice.classic => l10n.screensAppIconClassic,
        AppIconChoice.neon => l10n.screensAppIconNeon,
        AppIconChoice.beast => l10n.screensAppIconBeast,
        AppIconChoice.ninja => l10n.screensAppIconNinja,
        AppIconChoice.lift => l10n.screensAppIconLift,
        AppIconChoice.pixel => l10n.screensAppIconPixel,
      };
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    super.key,
    required this.choice,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppIconChoice choice;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool classic = choice == AppIconChoice.classic;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outline.withValues(alpha: 0.5),
            width: selected ? 2.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            child: Column(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  clipBehavior: Clip.antiAlias,
                  // The classic icon is line art on white, like on the launcher.
                  padding: classic ? const EdgeInsets.all(14) : EdgeInsets.zero,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Image.asset(choice.preview, excludeFromSemantics: true),
                ),
                const SizedBox(height: 12),
                Text(label, textAlign: TextAlign.center, style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Icon(
                  selected ? AppIcons.checkCircleFilled : AppIcons.circle,
                  size: 20,
                  color: selected ? scheme.primary : scheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
