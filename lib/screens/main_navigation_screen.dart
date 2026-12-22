import 'package:material_ui/material_ui.dart';
import '../components/ui/custom_tab_bar.dart';
import '../services/community/community_settings.dart';
import 'community/community_screen.dart';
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

  /// Tab shown first (0 meals, 1 calendar, 2 chat, 3 menu; with the community
  /// on: 3 community, 4 menu).
  final int initialIndex;

  /// Opens the log food sheet on the calendar, e.g. after onboarding.
  final bool openLogFoodOnStart;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  static const int _communityIndex = 3;

  late int _selectedIndex = widget.initialIndex;
  bool _community = false;

  late final Widget _meals = const MealsScreen();
  late final Widget _calendar = CalendarScreen(
    openLogFoodOnStart: widget.openLogFoodOnStart,
  );
  late final Widget _chat = const ChatScreen();
  late final Widget _menu = const MenuScreen();
  Widget? _communityScreen;

  @override
  void initState() {
    super.initState();
    CommunitySettings.changes.addListener(_syncCommunity);
    _syncCommunity();
  }

  @override
  void dispose() {
    CommunitySettings.changes.removeListener(_syncCommunity);
    super.dispose();
  }

  /// The tab list follows the switch: the fifth tab appears when the user
  /// turned the community on, and goes away when it is turned off.
  Future<void> _syncCommunity() async {
    final enabled = await const CommunitySettings().enabled();
    if (!mounted || enabled == _community) return;
    setState(() {
      _community = enabled;
      if (enabled) {
        _communityScreen = const CommunityScreen();
        // The user just chose "Browse": show what they asked for.
        _selectedIndex = _communityIndex;
      } else {
        _communityScreen = null;
        if (_selectedIndex >= _communityIndex) _selectedIndex = 3;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _meals,
      _calendar,
      _chat,
      if (_community) _communityScreen!,
      _menu,
    ];
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex.clamp(0, screens.length - 1),
        children: screens,
      ),
      bottomNavigationBar: CustomTabBar(
        currentIndex: _selectedIndex.clamp(0, screens.length - 1),
        showCommunity: _community,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}
