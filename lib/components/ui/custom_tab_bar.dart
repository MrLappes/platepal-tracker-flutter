import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

class CustomTabBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  /// Adds the Community tab before Menu; only after the user turned it on.
  final bool showCommunity;

  const CustomTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.showCommunity = false,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      onTap: onTap,
      selectedItemColor: Theme.of(context).colorScheme.primary,
      unselectedItemColor: Theme.of(
        context,
      ).colorScheme.onSurface.withValues(alpha: 0.5),
      items: [
        BottomNavigationBarItem(
          icon: const Icon(AppIcons.cutlery),
          label: AppLocalizations.of(context).componentsUiCustomTabBarMeals,
        ),
        BottomNavigationBarItem(
          icon: const Icon(AppIcons.calendar),
          label: AppLocalizations.of(context).componentsUiCustomTabBarCalendar,
        ),
        BottomNavigationBarItem(
          icon: const Icon(AppIcons.chatDots),
          label: AppLocalizations.of(context).componentsUiCustomTabBarChat,
        ),
        if (showCommunity)
          BottomNavigationBarItem(
            icon: const Icon(AppIcons.people),
            label: AppLocalizations.of(context).communityTabLabel,
          ),
        BottomNavigationBarItem(
          icon: const Icon(AppIcons.menu),
          label: AppLocalizations.of(context).componentsUiCustomTabBarMenu,
        ),
      ],
    );
  }
}
