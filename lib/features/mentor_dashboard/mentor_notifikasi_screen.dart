import 'package:flutter/material.dart';

/// Mentor Notifikasi page — Figma node 320:1165.
/// Nearly identical to user's NotifikasiScreen but accessed from mentor dashboard.
class MentorNotifikasiScreen extends StatelessWidget {
  const MentorNotifikasiScreen({super.key});

  // Sample notification data (mentor perspective)
  static const List<Map<String, String>> _notifications = [
    {
      'title': 'Deadline penugasan tinggal 3 hari lagi! Kumpulkan segera!',
      'time': '12.01 - 16 Maret 2026',
    },
    {
      'title': 'Anda mendapat balasan dari Mentor!',
      'time': '13.12 - 16 Maret 2026',
    },
    {
      'title': 'Anda telah mencapai Checkpoint ke-3! Lanjutkan!',
      'time': '13.12 - 16 Maret 2026',
    },
    {
      'title': 'Mentoring Anda 2 hari lagi! Persiapkan segera!',
      'time': '13.12 - 16 Maret 2026',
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

          // ── "← Notifikasi" header ──
          Positioned(
            left: sx(13), top: sy(111),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.arrow_back_ios_new,
                      size: sx(20), color: const Color(0xFF132440)),
                ),
                SizedBox(width: sx(8)),
                Text(
                  'Notifikasi',
                  style: TextStyle(
                    color: const Color(0xFF132440),
                    fontSize: sx(16),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // ── Notification list ──
          Positioned(
            left: sx(20),
            right: sx(20),
            top: sy(151),
            bottom: 0,
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(bottom: sy(100)),
              itemCount: _notifications.length,
              separatorBuilder: (_, __) => SizedBox(height: sy(8)),
              itemBuilder: (context, index) {
                final notif = _notifications[index];
                return _buildNotificationCard(
                  sx, sy,
                  notif['title']!,
                  notif['time']!,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(
      double Function(double) sx, double Function(double) sy,
      String title, String time) {
    return Container(
      width: sx(362),
      height: sy(50),
      padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(8)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              color: const Color(0xFF016178),
              fontSize: sx(10),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          SizedBox(height: sy(2)),
          Text(
            time,
            style: TextStyle(
              color: Colors.black.withValues(alpha: 0.25),
              fontSize: sx(8),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
