import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';

/// Mentor Chat Screen — matches Figma 402×874 canvas (node 183:1808).
/// Shows chat interface with Mentor NextGen.
/// Background: gradient header + flat #EAF2FF (no kotakmainPage).
/// Navbar: no FAB variant (node 183:1915).
class MentorChatScreen extends StatelessWidget {
  const MentorChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return Scaffold(
      backgroundColor: const Color(0xFFEAF2FF),
      body: Stack(
        children: [
          // BACKGROUND — gradient header area (top portion)
          Positioned(
            left: 0, right: 0, top: 0,
            height: sy(135),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.00, 0.37),
                  end: Alignment(1.00, 0.63),
                  colors: [Color(0xFF132440), Color(0xFF016178)],
                ),
              ),
              child: Image.asset(
                'assets/images/backgroundBaru.png',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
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
          // Notification (left:293, top:58, 24×24)
          Positioned(
            left: sx(293), top: sy(58),
            child: Icon(Icons.notifications_outlined,
                size: sx(24), color: Colors.white),
          ),
          // Settings (left:325, top:58, 24×24)
          Positioned(
            left: sx(325), top: sy(58),
            child: Icon(Icons.settings_outlined,
                size: sx(24), color: Colors.white),
          ),
          // Logout (left:357, top:58, 25×25)
          Positioned(
            left: sx(357), top: sy(58),
            child: Icon(Icons.logout_outlined,
                size: sx(25), color: Colors.white),
          ),

          // Back Button (left:13, top:99, 24×24)
          Positioned(
            left: sx(13), top: sy(99),
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Icon(Icons.arrow_back_ios,
                  size: sx(24), color: Colors.white),
            ),
          ),

          // Mentor Avatar (left:45, top:95, 32×32)
          Positioned(
            left: sx(45), top: sy(95),
            child: Container(
              width: sx(32),
              height: sx(32),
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

          // "Mentor NextGen" text (left:85, top:100)
          Positioned(
            left: sx(85), top: sy(100),
            child: Text(
              'Mentor NextGen',
              style: TextStyle(
                color: Colors.white,
                fontSize: sx(14),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          // ═══ CHAT BUBBLES ═══

          // Bubble 1 (right): "Halo, Kak. Selamat Siang."
          // Container: left:200, top:151, w:184, h:26
          _ChatBubble(
            left: sx(200), top: sy(151), width: sx(184), height: sy(26),
            textLeft: sx(208), textTop: sy(151),
            text: 'Halo, Kak. Selamat Siang.',
            textLineHeight: 2.40,
            timeLeft: sx(362), timeTop: sy(163),
            time: '12:30',
            sx: sx, sy: sy,
          ),

          // Bubble 2 (left): "Halo! Ada yang bisa aku bantu?"
          // Container: left:20, top:193, w:197, h:26
          _ChatBubble(
            left: sx(20), top: sy(193), width: sx(197), height: sy(26),
            textLeft: sx(28), textTop: sy(193),
            text: 'Halo! Ada yang bisa aku bantu?',
            textLineHeight: 2.40,
            timeLeft: sx(193), timeTop: sy(205),
            time: '12:33',
            sx: sx, sy: sy,
          ),

          // Bubble 3 (right): long text
          // Container: left:104, top:235, w:280, h:84
          _ChatBubble(
            left: sx(104), top: sy(235), width: sx(280), height: sy(84),
            textLeft: sx(112), textTop: sy(240),
            text:
                'Jadi gini kak, aku lagi bingung buat isi dari esai buat beasiswa unggulan tuh harus tercantum apa aja, aku takut salah masukin isi esainya, boleh dibantu ga ya kak?',
            textWidth: sx(252),
            textLineHeight: 1.60,
            timeLeft: sx(362), timeTop: sy(305),
            time: '12:40',
            sx: sx, sy: sy,
          ),

          // ═══ BOTTOM INPUT BAR ═══

          // Input pill (left:20, top:753, w:318, h:38)
          Positioned(
            left: sx(20), top: sy(753),
            child: Container(
              width: sx(318),
              height: sy(38),
              decoration: ShapeDecoration(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(sx(24)),
                ),
              ),
            ),
          ),

          // "Ketik di sini..." placeholder (left:36, top:763)
          Positioned(
            left: sx(36), top: sy(763),
            child: SizedBox(
              width: sx(163),
              height: sy(18),
              child: Text(
                'Ketik di sini...',
                style: TextStyle(
                  color: const Color(0x66016178),
                  fontSize: sx(12),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),

          // Link icon rotated (left:301, top:760, rotate -89.04deg)
          Positioned(
            left: sx(301), top: sy(760),
            child: Transform.rotate(
              angle: -89.04 * 3.14159265 / 180,
              child: Icon(Icons.link,
                  size: sx(24), color: Colors.grey),
            ),
          ),

          // Send button — gradient circle (left:344, top:753, 38×38)
          Positioned(
            left: sx(344), top: sy(753),
            child: Container(
              width: sx(38),
              height: sx(38),
              decoration: const ShapeDecoration(
                gradient: LinearGradient(
                  begin: Alignment(0.03, -0.06),
                  end: Alignment(0.95, 1.41),
                  colors: [Color(0xFF132440), Color(0xFF016178)],
                ),
                shape: OvalBorder(),
              ),
              child: Center(
                child: Icon(Icons.send_rounded,
                    size: sx(21), color: Colors.white),
              ),
            ),
          ),

          // ═══ BOTTOM NAVBAR — no FAB variant (node 183:1915) ═══
          AppBottomNavBar(
            activeItem: NavItem.home,
            showFab: false,
            onItemTap: (item) {
              if (item == NavItem.home) {
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            },
          ),
        ],
      ),
    );
  }
}

/// Reusable chat bubble that uses absolute positioning for text and time.
class _ChatBubble extends StatelessWidget {
  final double left, top, width, height;
  final double textLeft, textTop;
  final String text;
  final double? textWidth;
  final double textLineHeight;
  final double timeLeft, timeTop;
  final String time;
  final double Function(double) sx;
  final double Function(double) sy;

  const _ChatBubble({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.textLeft,
    required this.textTop,
    required this.text,
    this.textWidth,
    required this.textLineHeight,
    required this.timeLeft,
    required this.timeTop,
    required this.time,
    required this.sx,
    required this.sy,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: left, top: top,
          child: Container(
            width: width,
            height: height,
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(sx(8))),
              shadows: const [
                BoxShadow(
                  color: Color(0x3F000000),
                  blurRadius: 2,
                  offset: Offset(0, 1),
                )
              ],
            ),
          ),
        ),
        Positioned(
          left: textLeft, top: textTop,
          child: SizedBox(
            width: textWidth,
            child: Text(
              text,
              style: TextStyle(
                color: Colors.black,
                fontSize: sx(10),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                height: textLineHeight,
              ),
            ),
          ),
        ),
        Positioned(
          left: timeLeft, top: timeTop,
          child: Text(
            time,
            style: TextStyle(
              color: Colors.black.withValues(alpha: 0.25),
              fontSize: sx(6),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
