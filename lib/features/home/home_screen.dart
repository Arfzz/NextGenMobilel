import 'package:flutter/material.dart';
import 'home_page.dart';
import '../mentor/mentor_chat_screen.dart';
import '../kalender/kalender_page.dart';
import '../profile/profile_page.dart';
import '../penugasan/dashboard_penugasan_page.dart';
import '../../widgets/app_bottom_nav_bar.dart';

/// Main scaffold with bottom navigation bar and center FAB.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomePage(),
    const DashboardPenugasanPage(),
    const SizedBox.shrink(), // FAB placeholder
    const KalenderPage(),
    const ProfilePage(),
  ];

  void _handleNavTap(NavItem item) {
    switch (item) {
      case NavItem.home:
        setState(() => _currentIndex = 0);
      case NavItem.assignment:
        setState(() => _currentIndex = 1);
      case NavItem.chat:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MentorChatScreen()),
        );
      case NavItem.calendar:
        setState(() => _currentIndex = 3);
      case NavItem.profile:
        setState(() => _currentIndex = 4);
    }
  }

  NavItem get _activeNavItem {
    switch (_currentIndex) {
      case 0:
        return NavItem.home;
      case 1:
        return NavItem.assignment;
      case 3:
        return NavItem.calendar;
      case 4:
        return NavItem.profile;
      default:
        return NavItem.home;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Page content
          IndexedStack(
            index: _currentIndex,
            children: _pages,
          ),
          // Shared bottom nav bar
          AppBottomNavBar(
            activeItem: _activeNavItem,
            onItemTap: _handleNavTap,
          ),
        ],
      ),
    );
  }
}

