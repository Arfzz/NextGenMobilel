import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import 'mentor_chat_room_page.dart';

/// Mentor Chat List Page — Figma node 320:1370.
/// Displays a list of students the mentor can chat with.
/// Reached by tapping the FAB (chat icon) on the mentor dashboard navbar.
class MentorChatListPage extends StatelessWidget {
  const MentorChatListPage({super.key});

  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);

  // Sample chat contacts
  static const List<Map<String, dynamic>> _contacts = [
    {
      'name': 'Arief Adhitya Ramadhan',
      'message': 'Jadi gini kak, aku lagi bingung...',
      'time': '12:40',
      'isOnline': true,
    },
    {
      'name': 'Daffa Ar-Rasyid',
      'message': 'Baik kak, terima kasih banyak!',
      'time': '11:20',
      'isOnline': false,
    },
    {
      'name': 'Rifaldi',
      'message': 'Kak, boleh tanya tentang esai?',
      'time': '09:15',
      'isOnline': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ── Gradient header + backgroundBaru.png ──
          Positioned(
            left: 0, right: 0, top: 0,
            height: sy(99),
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

          // ── White content area ──
          Positioned(
            left: 0, right: 0,
            top: sy(99),
            bottom: 0,
            child: Container(color: Colors.white),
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

          // ── "← Chat" header ──
          Positioned(
            left: sx(13), top: sy(111),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.arrow_back_ios_new,
                      size: sx(20), color: _navy),
                ),
                SizedBox(width: sx(8)),
                Text(
                  'Chat',
                  style: TextStyle(
                    color: _navy,
                    fontSize: sx(16),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // ── Chat list ──
          Positioned(
            left: 0, right: 0,
            top: sy(151),
            bottom: sy(874 - 807),
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: sx(20)),
              itemCount: _contacts.length,
              separatorBuilder: (_, __) => Divider(
                color: const Color(0xFFEAF2FF),
                thickness: 1,
                height: sy(1),
              ),
              itemBuilder: (context, index) {
                final contact = _contacts[index];
                return _buildChatRow(
                  context, sx, sy,
                  contact['name'] as String,
                  contact['message'] as String,
                  contact['time'] as String,
                  contact['isOnline'] as bool,
                );
              },
            ),
          ),

          // ── Bottom navbar (with FAB active) ──
          AppBottomNavBar(
            activeItem: NavItem.chat,
            onItemTap: (item) {
              if (item != NavItem.chat) {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildChatRow(
    BuildContext context,
    double Function(double) sx,
    double Function(double) sy,
    String name,
    String message,
    String time,
    bool isOnline,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MentorChatRoomPage(studentName: name),
          ),
        );
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: sy(14)),
        child: Row(
          children: [
            // Avatar
            Container(
              width: sx(46),
              height: sx(46),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage('assets/images/avatar_profile.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(width: sx(12)),

            // Name + message preview
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      color: _navy,
                      fontSize: sx(12),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: sy(2)),
                  Text(
                    message,
                    style: TextStyle(
                      color: Colors.black.withValues(alpha: 0.45),
                      fontSize: sx(10),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
            SizedBox(width: sx(8)),

            // Time + Online indicator
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  time,
                  style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.35),
                    fontSize: sx(9),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                if (isOnline)
                  Padding(
                    padding: EdgeInsets.only(top: sy(4)),
                    child: Container(
                      width: sx(8),
                      height: sx(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
