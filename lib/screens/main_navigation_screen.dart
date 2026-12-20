import 'package:material_ui/material_ui.dart';
import '../components/ui/custom_tab_bar.dart';
import 'meals_screen.dart';
import 'calendar_screen.dart';
import 'chat_screen.dart';
import 'menu_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({
    super.key,
    this.initialIndex = 0,
    this.openLogFoodOnStart = false,
  });

  /// Tab shown first (0 meals, 1 calendar, 2 chat, 3 menu).
  final int initialIndex;

  /// Opens the log food sheet on the calendar, e.g. after onboarding.
  final bool openLogFoodOnStart;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _selectedIndex = widget.initialIndex;

  late final List<Widget> _screens = [
    const MealsScreen(),
    CalendarScreen(openLogFoodOnStart: widget.openLogFoodOnStart),
    const ChatScreen(),
    const MenuScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: CustomTabBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}
