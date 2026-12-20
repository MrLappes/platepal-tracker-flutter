import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/widgets/brand/tilli.dart';

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;

  /// When set, Tilli is shown instead of [icon]. Never for the no-Tilli areas.
  final TilliPose? pose;
  final String title;
  final String? subtitle;
  final VoidCallback? onAction;
  final String? actionLabel;

  /// Further actions shown below the primary one.
  final List<Widget> secondaryActions;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onAction,
    this.actionLabel,
    this.secondaryActions = const [],
    this.pose,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (pose != null)
              Tilli(pose: pose!, size: 160)
            else
              Icon(
                icon,
                size: 80,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 12),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onAction != null && actionLabel != null) ...[
              const SizedBox(height: 32),
              ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
            if (secondaryActions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: secondaryActions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
