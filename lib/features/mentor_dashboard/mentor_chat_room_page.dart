import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';

/// Mentor Chat Room Page — Figma node 320:1213 ("Chat Detail").
/// Shows chat conversation between mentor and a specific student.
/// Header: gradient with back arrow + student avatar + name.
/// Background: #EAF2FF. Navbar: 4 icons evenly spaced (no FAB).
class MentorChatRoomPage extends StatelessWidget {
  final String studentName;

  const MentorChatRoomPage({super.key, required this.studentName});

  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);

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
          // ── Gradient header + backgroundBaru.png ──
          Positioned(
            left: 0, right: 0, top: 0,
            height: sy(135),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.00, 0.37),
                  end: Alignment(1.00, 0.63),
                  colors: [_navy, _teal],
                ),
              ),
              child: Image.asset(
                'assets/images/backgroundBaru.png',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
          ),

          // ── NEXTGEN logo ──
          Positioned(
            left: sx(20), top: sy(55),
            child: Image.asset(
              'assets/images/logoBaru.png',
              width: sx(84),
              height: sy(28.33),
              fit: BoxFit.contain,
            ),
          ),

          // ── Header action icons ──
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

          // ── "← [avatar] Arief Adhitya Ramadhan" header row ──
          Positioned(
            left: sx(13), top: sy(105),
            child: Row(
              children: [
                // Back arrow
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.arrow_back_ios_new,
                      size: sx(18), color: Colors.white),
                ),
                SizedBox(width: sx(8)),
                // Avatar
                Container(
                  width: sx(28),
                  height: sx(28),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: AssetImage('assets/images/avatar_profile.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(width: sx(8)),
                // Student name
                Text(
                  studentName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: sx(12),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // ── Chat bubbles ──
          Positioned(
            left: sx(20), right: sx(20),
            top: sy(145),
            bottom: sy(874 - 770),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: sy(8)),

                  // Student message (left)
                  _ChatBubble(
                    text: 'Halo, Kak. Selamat Siang.',
                    time: '12.30',
                    isMe: false,
                    sx: sx, sy: sy,
                  ),
                  SizedBox(height: sy(10)),

                  // Mentor message (right)
                  _ChatBubble(
                    text: 'Halo! Ada yang bisa aku bantu?',
                    time: '12.33',
                    isMe: true,
                    sx: sx, sy: sy,
                  ),
                  SizedBox(height: sy(10)),

                  // Long student message (left)
                  _ChatBubble(
                    text:
                        'Jadi gini kak, aku lagi bingung buat isi dari esai buat beasiswa unggulan tuh harus tercantum apa aja, aku takut salah masukin isi esainya, boleh dibantu ga ya kak?',
                    time: '12.40',
                    isMe: false,
                    sx: sx, sy: sy,
                  ),

                  SizedBox(height: sy(16)),
                ],
              ),
            ),
          ),

          // ── Input bar ──
          Positioned(
            left: sx(20), right: sx(20),
            bottom: sy(874 - 790),
            child: Row(
              children: [
                // White pill text field
                Expanded(
                  child: Container(
                    height: sy(38),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(sx(20)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: sx(16)),
                        Expanded(
                          child: Text(
                            'Ketik di sini...',
                            style: TextStyle(
                              color: Colors.black.withValues(alpha: 0.28),
                              fontSize: sx(10),
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                        // Attachment icon inside pill
                        Icon(Icons.attach_file_rounded,
                            size: sx(18),
                            color: Colors.black.withValues(alpha: 0.35)),
                        SizedBox(width: sx(12)),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: sx(8)),
                // Send button (separate circle outside the pill)
                Container(
                  width: sx(38),
                  height: sx(38),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment(0.03, -0.06),
                      end: Alignment(0.95, 1.41),
                      colors: [_navy, _teal],
                    ),
                  ),
                  child: Center(
                    child: Icon(Icons.send_rounded,
                        size: sx(18), color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom navbar (no FAB, 4 icons evenly spaced) ──
          AppBottomNavBar(
            activeItem: NavItem.chat,
            showFab: false,
            onItemTap: (item) {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

// ─── Chat Bubble ──────────────────────────────────────
class _ChatBubble extends StatelessWidget {
  final String text;
  final String time;
  final bool isMe; // true = mentor (right, teal), false = student (left, white)
  final double Function(double) sx;
  final double Function(double) sy;

  const _ChatBubble({
    required this.text,
    required this.time,
    required this.isMe,
    required this.sx,
    required this.sy,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: sx(250)),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: sx(14),
            vertical: sy(10),
          ),
          decoration: BoxDecoration(
            color: isMe ? _teal : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(sx(16)),
              topRight: Radius.circular(sx(16)),
              bottomLeft: isMe
                  ? Radius.circular(sx(16))
                  : Radius.circular(sx(4)),
              bottomRight: isMe
                  ? Radius.circular(sx(4))
                  : Radius.circular(sx(16)),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x10000000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: TextStyle(
                  color: isMe ? Colors.white : const Color(0xFF132440),
                  fontSize: sx(10),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: sy(3)),
              Text(
                time,
                style: TextStyle(
                  color: isMe
                      ? Colors.white.withValues(alpha: 0.55)
                      : Colors.black.withValues(alpha: 0.30),
                  fontSize: sx(7),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const Color _teal = Color(0xFF016178);
}
