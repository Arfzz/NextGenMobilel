import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';

/// Profile page — matches Figma 402×874 canvas (node 211:3339).
/// Shows user profile info with Data Pribadi and Data Progress links.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-0.00, 0.37),
          end: Alignment(1.00, 0.63),
          colors: [Color(0xFF132440), Color(0xFF016178)],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            // BACKGROUND — backgroundBaru.png (header)
            Positioned(
              left: 0, right: 0, top: 0,
              height: sy(150),
              child: Image.asset(
                'assets/images/backgroundBaru.png',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),

            // BACKGROUND — kotakmainPage.png (left:0, top:99, w:402, h:801)
            Positioned(
              left: 0, right: 0,
              top: sy(99),
              height: sy(801),
              child: Image.asset(
                'assets/images/kotakmainPage.png',
                fit: BoxFit.fill,
              ),
            ),

            // NEXTGEN logo (left:20, top:58)
            Positioned(
              left: sx(20), top: sy(58),
              child: Image.asset(
                'assets/images/logoBaru.png',
                width: sx(84),
                height: sy(28.33),
                fit: BoxFit.contain,
              ),
            ),

            // Header action icons
            Positioned(
              left: sx(293), top: sy(58),
              child: Icon(Icons.notifications_outlined,
                  size: sx(24), color: Colors.white),
            ),
            Positioned(
              left: sx(325), top: sy(58),
              child: Icon(Icons.settings_outlined,
                  size: sx(24), color: Colors.white),
            ),
            Positioned(
              left: sx(357), top: sy(58),
              child: Icon(Icons.logout_outlined,
                  size: sx(25), color: Colors.white),
            ),

            // Back arrow (left:13, top:111, 24×24)
            Positioned(
              left: sx(13), top: sy(111),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Icon(Icons.arrow_back_ios,
                    size: sx(24), color: const Color(0xFF132440)),
              ),
            ),

            // "Profil" title (left:40, top:111)
            Positioned(
              left: sx(40), top: sy(111),
              child: Text(
                'Profil',
                style: TextStyle(
                  color: const Color(0xFF132440),
                  fontSize: sx(16),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            // ═══ PROFILE CARD (left:20, top:146, w:362, h:80) ═══
            Positioned(
              left: sx(20), top: sy(146),
              child: Container(
                width: sx(362),
                height: sy(80),
                decoration: ShapeDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment(0.0, -1.0),
                    end: Alignment(0.0, 1.0),
                    colors: [Color(0xFFFFFFFF), Color(0xFFF0FCFF)],
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(sx(16)),
                  ),
                  shadows: const [
                    BoxShadow(
                      color: Color(0x26000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),

            // Profile avatar (left:36, top:162, 48×48)
            Positioned(
              left: sx(36), top: sy(162),
              child: Container(
                width: sx(48),
                height: sx(48),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: AssetImage(
                        'assets/images/eb46a9db75eb73b7dbb0af2b8a79c63cf0d466f9.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            // Name (left:92, top:169)
            Positioned(
              left: sx(92), top: sy(169),
              child: Text(
                'Arief Adhitya Ramadhan',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: sx(12),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            // University (left:92, top:187)
            Positioned(
              left: sx(92), top: sy(187),
              child: Text(
                'IPB University',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(10),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            // ═══ "Profil" section label (left:20, top:250) ═══
            Positioned(
              left: sx(20), top: sy(250),
              child: SizedBox(
                width: sx(173),
                child: Text(
                  'Profil',
                  style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.50),
                    fontSize: sx(12),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

            // ═══ DATA CARD (left:20, top:276, w:362, h:67) ═══
            Positioned(
              left: sx(20), top: sy(276),
              child: Container(
                width: sx(362),
                height: sy(67),
                decoration: ShapeDecoration(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(sx(8)),
                  ),
                  shadows: const [
                    BoxShadow(
                      color: Color(0x26000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),

            // "Data Pribadi" (left:32, top:286)
            Positioned(
              left: sx(32), top: sy(286),
              child: Text(
                'Data Pribadi',
                style: TextStyle(
                  color: const Color(0xFF016178),
                  fontSize: sx(10),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            // Right arrow for Data Pribadi (left:359, top:286, 16×16, rotated 180°)
            Positioned(
              left: sx(359), top: sy(286),
              child: Icon(Icons.chevron_right,
                  size: sx(16), color: Colors.grey),
            ),

            // Divider line (left:32, top:309, w:338)
            Positioned(
              left: sx(32), top: sy(309),
              child: Container(
                width: sx(338),
                height: 1,
                color: Colors.black.withValues(alpha: 0.10),
              ),
            ),

            // "Data Progress" (left:32, top:318)
            Positioned(
              left: sx(32), top: sy(318),
              child: Text(
                'Data Progress',
                style: TextStyle(
                  color: const Color(0xFF016178),
                  fontSize: sx(10),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            // Right arrow for Data Progress (left:359, top:318, 16×16)
            Positioned(
              left: sx(359), top: sy(318),
              child: Icon(Icons.chevron_right,
                  size: sx(16), color: Colors.grey),
            ),

            // ═══ SHARED BOTTOM NAVBAR ═══
            AppBottomNavBar(
              activeItem: NavItem.profile,
              onItemTap: (item) {
                if (item == NavItem.home) {
                  Navigator.popUntil(context, (route) => route.isFirst);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
