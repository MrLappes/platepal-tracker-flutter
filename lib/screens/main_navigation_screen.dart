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

  /// Null until the switch has been read, so the first frame already has the
  /// right number of tabs.
  bool? _community;

  /// The Community tab is built on first selection and kept afterwards, so no
  /// feed request goes out until the user opens it.
  bool _communityOpened = false;

  late final Widget _meals = const MealsScreen();
  late final Widget _calendar = CalendarScreen(
    openLogFoodOnStart: widget.openLogFoodOnStart,
  );
  late final Widget _chat = const ChatScreen();
  late final Widget _menu = const MenuScreen();
  late final Widget _communityScreen = const CommunityScreen();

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

  /// The tab list follows the switch. At start it only adopts the stored
  /// state; the jump to the Community tab happens when the switch goes from
  /// off to on while the screen is open (the intro's "Browse").
  Future<void> _syncCommunity() async {
    final enabled = await const CommunitySettings().enabled();
    if (!mounted || enabled == _community) return;
    final before = _community;
    setState(() {
      _community = enabled;
      if (enabled && before == false) {
        _selectedIndex = _communityIndex;
        _communityOpened = true;
      } else if (!enabled && _selectedIndex >= _communityIndex) {
        _selectedIndex = 3;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final community = _community;
    if (community == null) return const Scaffold();
    final screens = [
      _meals,
      _calendar,
      _chat,
      if (community) _communityOpened ? _communityScreen : const SizedBox(),
      _menu,
    ];
    final index = _selectedIndex.clamp(0, screens.length - 1);
    return Scaffold(
      body: IndexedStack(index: index, children: screens),
      bottomNavigationBar: CustomTabBar(
        currentIndex: index,
        showCommunity: community,
        onTap: (tab) {
          setState(() {
            _selectedIndex = tab;
            if (community && tab == _communityIndex) _communityOpened = true;
          });
        },
      ),
    );
  }
}
