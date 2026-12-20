import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/widgets/brand/tilli.dart';

/// Empty or recoverable-error state: Tilli, a headline, one line of text and
/// optional actions. Scrollable so pull-to-refresh works on it and large text
/// scales do not overflow. Never use it for the no-Tilli areas (see [TilliPose]).
class TilliEmptyState extends StatelessWidget {
  const TilliEmptyState({
    super.key,
    required this.pose,
    required this.title,
    this.message,
    this.action,
    this.secondaryAction,
    this.tilliSize = 160,
  });

  final TilliPose pose;
  final String title;
  final String? message;
  final Widget? action;
  final Widget? secondaryAction;
  final double tilliSize;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return LayoutBuilder(
      builder:
          (BuildContext context, BoxConstraints constraints) =>
              SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Tilli(pose: pose, size: tilliSize),
                            const SizedBox(height: 16),
                            Text(
                              title,
                              style: theme.textTheme.headlineSmall,
                              textAlign: TextAlign.center,
                            ),
                            if (message != null) ...<Widget>[
                              const SizedBox(height: 8),
                              Text(
                                message!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                            if (action != null) ...<Widget>[
                              const SizedBox(height: 24),
                              action!,
                            ],
                            if (secondaryAction != null) ...<Widget>[
                              const SizedBox(height: 8),
                              secondaryAction!,
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
    );
  }
}
