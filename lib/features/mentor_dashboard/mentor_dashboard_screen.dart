import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../widgets/app_bottom_nav_bar.dart';
import 'peserta_detail_page.dart';
import 'mentor_chat_list_page.dart';
import 'mentor_notifikasi_screen.dart';
import 'mentor_kelas_page.dart';
import 'mentor_kalender_page.dart';

/// Mentor / Admin Dashboard Screen — Figma node 320:934.
/// Accessible when login username is "admin".
class MentorDashboardScreen extends StatelessWidget {
  const MentorDashboardScreen({super.key});

  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);
  static const Color _gold = Color(0xFFF2BC45);

  // ── Sample peserta data ──
  static const _peserta = [
    {'name': 'Arief Adhitya Ramadhan', 'paket': 'Beasiswa Unggulan', 'progress': 75},
    {'name': 'Daffa Ar-Rasyid', 'paket': 'BSI Scholarship Unggulan', 'progress': 50},
    {'name': 'Rifaldi', 'paket': 'Beasiswa KIP Kuliah', 'progress': 80},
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
          // ── Full gradient background ──
          Positioned(
            left: 0, right: 0, top: 0,
            height: sy(200),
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

          // ── White content area with rounded top ──
          Positioned(
            left: 0, right: 0,
            top: sy(149),
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFFDFDFD),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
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
            child: GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const MentorNotifikasiScreen())),
              child: Icon(Icons.notifications_outlined,
                  size: sx(24), color: Colors.white),
            ),
          ),
          Positioned(
            left: sx(325), top: sy(58),
            child: Icon(Icons.settings_outlined,
                size: sx(24), color: Colors.white),
          ),
          Positioned(
            left: sx(357), top: sy(58),
            child: GestureDetector(
              onTap: () =>
                  Navigator.of(context).popUntil((r) => r.isFirst),
              child: Icon(Icons.logout_outlined,
                  size: sx(25), color: Colors.white),
            ),
          ),

          // ── Scrollable content (profile card overlaps header) ──
          Positioned(
            left: 0, right: 0,
            top: sy(96),
            bottom: sy(874 - 807),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: sx(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ═══ MENTOR PROFILE CARD ═══
                    _buildProfileCard(sx, sy),

                    SizedBox(height: sy(20)),

                    // ═══ UPCOMING ACTIVITIES (2 col) ═══
                    _buildUpcomingSection(sx, sy),

                    SizedBox(height: sy(20)),

                    // ═══ PESERTA HEADER ═══
                    Text(
                      'Peserta',
                      style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.50),
                        fontSize: sx(13),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: sy(10)),

                    // ═══ PESERTA LIST ═══
                    ..._peserta.map((p) => Padding(
                          padding: EdgeInsets.only(bottom: sy(8)),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PesertaDetailPage(
                                    name: p['name'] as String,
                                    paket: p['paket'] as String,
                                    progress: p['progress'] as int,
                                  ),
                                ),
                              );
                            },
                            child: _buildPesertaCard(
                              sx, sy,
                              p['name'] as String,
                              p['paket'] as String,
                              p['progress'] as int,
                            ),
                          ),
                        )),

                    SizedBox(height: sy(30)),
                  ],
                ),
              ),
            ),
          ),

          // ── Bottom navbar ──
          AppBottomNavBar(
            activeItem: NavItem.home,
            onItemTap: (item) {
              if (item == NavItem.chat) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const MentorChatListPage()),
                );
              } else if (item == NavItem.assignment) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const MentorKelasPage()),
                );
              } else if (item == NavItem.calendar) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const MentorKalenderPage()),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  // ─── Mentor Profile Card (White→LightBlue gradient) ──────
  Widget _buildProfileCard(
      double Function(double) sx, double Function(double) sy) {
    return Container(
      width: double.infinity,
      height: sy(80),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xFFF0FCFF)],
        ),
        borderRadius: BorderRadius.circular(sx(16)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: sx(16)),
        child: Row(
          children: [
            // Avatar photo
            Container(
              width: sx(48),
              height: sx(48),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage('assets/images/avatar_profile.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(width: sx(8)),

            // Name + subtitle
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Julyandre Hikari K.',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: sx(12),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Mentor NextGen',
                    style: TextStyle(
                      color: Colors.black.withValues(alpha: 0.50),
                      fontSize: sx(10),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),

            // Stats: Rating | Ongoing | Lulus
            _statItem(sx, 'Rating', '4.7', showStar: true),
            _vertDivider(sx, sy),
            _statItem(sx, 'Ongoing', '3'),
            _vertDivider(sx, sy),
            _statItem(sx, 'Lulus', '10'),
          ],
        ),
      ),
    );
  }

  Widget _statItem(double Function(double) sx, String label, String value,
      {bool showStar = false}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.black.withValues(alpha: 0.50),
            fontSize: sx(8),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(height: sx(1)),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showStar) ...[
              Icon(Icons.star_rounded,
                  color: _gold, size: sx(16)),
              SizedBox(width: sx(1)),
            ],
            Text(
              value,
              style: TextStyle(
                color: Colors.black,
                fontSize: sx(16),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _vertDivider(double Function(double) sx, double Function(double) sy) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(4)),
      child: Container(
        width: 1,
        height: sy(30),
        color: Colors.black.withValues(alpha: 0.12),
      ),
    );
  }

  // ─── Upcoming Activities (2-column) ──────────────────
  Widget _buildUpcomingSection(
      double Function(double) sx, double Function(double) sy) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Penugasan Terdekat
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Penugasan Terdekat',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(12),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: sy(7)),
              _activityCard(
                sx, sy,
                'Draft Esai Diri...',
                '24 Maret 2026',
                const Color(0xFFF0FCFF),
                _teal,
                Icons.description_outlined,
              ),
              SizedBox(height: sy(7)),
              _activityCard(
                sx, sy,
                'Draft Esai Diri...',
                '24 Maret 2026',
                const Color(0xFFF0FCFF),
                _teal,
                Icons.description_outlined,
              ),
            ],
          ),
        ),

        SizedBox(width: sx(15)),

        // Mentoring Terdekat
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mentoring Terdekat',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(12),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: sy(7)),
              _activityCard(
                sx, sy,
                'Mentoring #1',
                '26 Maret 2026',
                const Color(0xFFFFF8EE),
                const Color(0xFFE8A317),
                Icons.people_outline_rounded,
              ),
              SizedBox(height: sy(7)),
              _activityCard(
                sx, sy,
                'Mentoring #1',
                '26 Maret 2026',
                const Color(0xFFFFF8EE),
                const Color(0xFFE8A317),
                Icons.people_outline_rounded,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _activityCard(
    double Function(double) sx,
    double Function(double) sy,
    String title,
    String date,
    Color iconBg,
    Color iconColor,
    IconData icon,
  ) {
    return Container(
      width: double.infinity,
      height: sy(51),
      padding: EdgeInsets.symmetric(horizontal: sx(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(8)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Row(
        children: [
          // Circle icon
          Container(
            width: sx(27),
            height: sx(27),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(icon, size: sx(15), color: iconColor),
            ),
          ),
          SizedBox(width: sx(8)),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: _teal,
                    fontSize: sx(12),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: sy(1)),
                Text(
                  date,
                  style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.25),
                    fontSize: sx(10),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Peserta Card ─────────────────────────────────────
  Widget _buildPesertaCard(
    double Function(double) sx,
    double Function(double) sy,
    String name,
    String paket,
    int progress,
  ) {
    return Container(
      width: double.infinity,
      height: sy(58),
      padding: EdgeInsets.symmetric(horizontal: sx(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(8)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Row(
        children: [
          // Avatar photo
          Container(
            width: sx(40),
            height: sx(40),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: AssetImage('assets/images/avatar_profile.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: sx(8)),

          // Name + paket
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: sx(14),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  paket,
                  style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.50),
                    fontSize: sx(12),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: sx(4)),

          // Donut chart icon + percentage
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MiniDonutChart(
                progress: progress / 100,
                size: sx(15),
                color: _teal,
              ),
              SizedBox(width: sx(4)),
              Text(
                '$progress%',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(16),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Donut chart icon matching Figma ri:donut-chart-fill ──
class _MiniDonutChart extends StatelessWidget {
  final double progress;
  final double size;
  final Color color;

  const _MiniDonutChart({
    required this.progress,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DonutPainter(progress: progress, color: color),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final double progress;
  final Color color;
  const _DonutPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final strokeW = size.width * 0.22;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeW) / 2;

    // Track
    canvas.drawCircle(
      center, radius,
      Paint()
        ..color = const Color(0xFFE8E8E8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW,
    );

    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.progress != progress || old.color != color;
}
