import 'package:flutter/material.dart';

/// Active nav item identifiers
enum NavItem { home, assignment, chat, calendar, profile }

/// Reusable Bottom Navigation Bar matching Figma design.
///
/// Standard mode (nodes 178:1425 / 187:2550): 5 items with FAB in center
/// Chat mode [showFab=false] (node 183:1915): 4 icons evenly spaced, no FAB
class AppBottomNavBar extends StatelessWidget {
  final NavItem activeItem;
  final void Function(NavItem item) onItemTap;
  /// When false, hides the center FAB and evenly spaces the 4 nav icons.
  final bool showFab;

  const AppBottomNavBar({
    super.key,
    required this.activeItem,
    required this.onItemTap,
    this.showFab = true,
  });

  static const Color _activeColor = Color(0xFF016178);
  static const Color _inactiveColor = Color(0xFF9E9E9E);

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    // Active indicator X position per nav item (standard mode only)
    double indicatorLeft(NavItem item) {
      switch (item) {
        case NavItem.home:
          return sx(51);
        case NavItem.assignment:
          return sx(118);
        case NavItem.calendar:
          return sx(277);
        case NavItem.profile:
          return sx(346);
        case NavItem.chat:
          return sx(198);
      }
    }

    // Shared white bar decoration
    const barDecoration = BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Color(0x3F000000),
          blurRadius: 20,
          offset: Offset(0, 4),
        ),
      ],
    );

    // ─────────────────────────────────────────────────────
    // NO-FAB VARIANT: 4 icons in evenly-spaced Row
    // ─────────────────────────────────────────────────────
    if (!showFab) {
      return Positioned(
        left: 0, right: 0,
        top: sy(807),
        height: sy(67),
        child: Container(
          decoration: barDecoration,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _rowNavIcon(
                icon: activeItem == NavItem.home
                    ? Icons.home_rounded
                    : Icons.home_outlined,
                size: sx(27),
                color: activeItem == NavItem.home ? _activeColor : _inactiveColor,
                isActive: activeItem == NavItem.home,
                indicatorW: sx(5),
                onTap: () => onItemTap(NavItem.home),
              ),
              _rowNavIcon(
                icon: activeItem == NavItem.assignment
                    ? Icons.assignment_rounded
                    : Icons.assignment_outlined,
                size: sx(27),
                color: activeItem == NavItem.assignment
                    ? _activeColor
                    : _inactiveColor,
                isActive: activeItem == NavItem.assignment,
                indicatorW: sx(5),
                onTap: () => onItemTap(NavItem.assignment),
              ),
              _rowNavIcon(
                icon: activeItem == NavItem.calendar
                    ? Icons.calendar_month_rounded
                    : Icons.calendar_month_outlined,
                size: sx(30),
                color: activeItem == NavItem.calendar
                    ? _activeColor
                    : _inactiveColor,
                isActive: activeItem == NavItem.calendar,
                indicatorW: sx(5),
                onTap: () => onItemTap(NavItem.calendar),
              ),
              _rowNavIcon(
                icon: activeItem == NavItem.profile
                    ? Icons.person_rounded
                    : Icons.person_outline_rounded,
                size: sx(27),
                color: activeItem == NavItem.profile
                    ? _activeColor
                    : _inactiveColor,
                isActive: activeItem == NavItem.profile,
                indicatorW: sx(5),
                onTap: () => onItemTap(NavItem.profile),
              ),
            ],
          ),
        ),
      );
    }

    // ─────────────────────────────────────────────────────
    // STANDARD VARIANT: absolute-positioned icons + FAB
    // ─────────────────────────────────────────────────────
    return Stack(
      children: [
        // White bar (left:0, top:807, w:402, h:67)
        Positioned(
          left: 0, right: 0,
          top: sy(807),
          height: sy(67),
          child: Container(decoration: barDecoration),
        ),

        // Center FAB (left:172, top:778, 58×58)
        Positioned(
          left: sx(172), top: sy(778),
          child: GestureDetector(
            onTap: () => onItemTap(NavItem.chat),
            child: SizedBox(
              width: sx(58),
              height: sx(58),
              child: Stack(
                children: [
                  // Outer gradient circle
                  Container(
                    width: sx(58),
                    height: sx(58),
                    decoration: const ShapeDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(0.03, -0.06),
                        end: Alignment(0.95, 1.41),
                        colors: [Color(0xFF132440), Color(0xFF016178)],
                      ),
                      shape: OvalBorder(),
                    ),
                  ),
                  // Inner gradient circle (reversed)
                  Positioned(
                    left: sx(3.57),
                    top: sx(3.57),
                    child: Container(
                      width: sx(51.75),
                      height: sx(51.75),
                      decoration: const ShapeDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(0.03, -0.06),
                          end: Alignment(0.95, 1.41),
                          colors: [Color(0xFF016178), Color(0xFF132440)],
                        ),
                        shape: OvalBorder(),
                      ),
                    ),
                  ),
                  Center(
                    child: Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: Colors.white,
                      size: sx(24),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Home (left:40, top:827, 27×27)
        Positioned(
          left: sx(40), top: sy(827),
          child: GestureDetector(
            onTap: () => onItemTap(NavItem.home),
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: sx(27), height: sx(27),
              child: Icon(
                activeItem == NavItem.home
                    ? Icons.home_rounded
                    : Icons.home_outlined,
                size: sx(27),
                color: activeItem == NavItem.home ? _activeColor : _inactiveColor,
              ),
            ),
          ),
        ),

        // Assignment (left:107, top:828, 27×27)
        Positioned(
          left: sx(107), top: sy(828),
          child: GestureDetector(
            onTap: () => onItemTap(NavItem.assignment),
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: sx(27), height: sx(27),
              child: Icon(
                activeItem == NavItem.assignment
                    ? Icons.assignment_rounded
                    : Icons.assignment_outlined,
                size: sx(27),
                color: activeItem == NavItem.assignment
                    ? _activeColor
                    : _inactiveColor,
              ),
            ),
          ),
        ),

        // Calendar (left:265, top:827, 30×30)
        Positioned(
          left: sx(265), top: sy(827),
          child: GestureDetector(
            onTap: () => onItemTap(NavItem.calendar),
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: sx(30), height: sx(30),
              child: Icon(
                activeItem == NavItem.calendar
                    ? Icons.calendar_month_rounded
                    : Icons.calendar_month_outlined,
                size: sx(30),
                color: activeItem == NavItem.calendar
                    ? _activeColor
                    : _inactiveColor,
              ),
            ),
          ),
        ),

        // Person (left:335, top:828, 27×27)
        Positioned(
          left: sx(335), top: sy(828),
          child: GestureDetector(
            onTap: () => onItemTap(NavItem.profile),
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: sx(27), height: sx(27),
              child: Icon(
                activeItem == NavItem.profile
                    ? Icons.person_rounded
                    : Icons.person_outline_rounded,
                size: sx(27),
                color: activeItem == NavItem.profile
                    ? _activeColor
                    : _inactiveColor,
              ),
            ),
          ),
        ),

        // Active indicator dot (top:858, w:5, h:2)
        if (activeItem != NavItem.chat)
          Positioned(
            left: indicatorLeft(activeItem),
            top: sy(858),
            child: Container(
              width: sx(5),
              height: 2,
              decoration: const BoxDecoration(
                color: _activeColor,
                borderRadius: BorderRadius.all(Radius.circular(1)),
              ),
            ),
          ),
      ],
    );
  }

  /// Icon + indicator dot column used in the no-FAB evenly-spaced Row.
  Widget _rowNavIcon({
    required IconData icon,
    required double size,
    required Color color,
    required bool isActive,
    required double indicatorW,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: size, color: color),
          const SizedBox(height: 4),
          Container(
            width: indicatorW,
            height: 2,
            decoration: BoxDecoration(
              color: isActive ? _activeColor : Colors.transparent,
              borderRadius: const BorderRadius.all(Radius.circular(1)),
            ),
          ),
        ],
      ),
    );
  }
}
