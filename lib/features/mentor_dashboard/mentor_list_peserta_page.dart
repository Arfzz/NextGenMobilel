import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../widgets/app_bottom_nav_bar.dart';
import 'peserta_detail_page.dart';

/// List Peserta Page — shows all students in a specific kelas.
/// Navigated to from MentorIsiKelasPage when mentor taps the class info card.
class MentorListPesertaPage extends StatelessWidget {
  final String kelasName;

  const MentorListPesertaPage({super.key, required this.kelasName});

  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);

  // Sample peserta data
  static const List<Map<String, dynamic>> _pesertaList = [
    {'name': 'Arief Adhitya Ramadhan', 'univ': 'IPB University', 'progress': 75},
    {'name': 'Siti Nurhaliza', 'univ': 'Universitas Indonesia', 'progress': 60},
    {'name': 'Budi Santoso', 'univ': 'ITB', 'progress': 90},
    {'name': 'Dewi Lestari', 'univ': 'UGM', 'progress': 45},
    {'name': 'Rina Anggraeni', 'univ': 'Universitas Brawijaya', 'progress': 80},
    {'name': 'Ahmad Fauzi', 'univ': 'Universitas Airlangga', 'progress': 55},
    {'name': 'Putri Maharani', 'univ': 'Universitas Padjadjaran', 'progress': 70},
    {'name': 'Rizky Pratama', 'univ': 'ITS', 'progress': 85},
    {'name': 'Nadia Safitri', 'univ': 'Universitas Diponegoro', 'progress': 65},
    {'name': 'Fajar Hidayat', 'univ': 'Universitas Hasanuddin', 'progress': 50},
  ];

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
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
            child: Container(color: const Color(0xFFFDFDFD)),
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

          // ── "← Peserta" header ──
          Positioned(
            left: sx(13), top: sy(111),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.arrow_back_ios_new,
                      size: sx(20), color: _navy),
                ),
                SizedBox(width: sx(4)),
                Text(
                  'Peserta',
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

          // ── Scrollable content ──
          Positioned(
            left: sx(20),
            right: sx(20),
            top: sy(148),
            bottom: sy(874 - 807),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ═══ CLASS INFO CARD (same style as MentorIsiKelasPage) ═══
                  _buildClassInfoCard(sx, sy),
                  SizedBox(height: sy(16)),

                  // ═══ PESERTA COUNT ═══
                  Text(
                    'Daftar Peserta (${_pesertaList.length})',
                    style: TextStyle(
                      color: _navy,
                      fontSize: sx(12),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: sy(10)),

                  // ═══ PESERTA LIST ═══
                  ...List.generate(_pesertaList.length, (i) {
                    final peserta = _pesertaList[i];
                    return Padding(
                      padding: EdgeInsets.only(bottom: sy(8)),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PesertaDetailPage(
                                name: peserta['name'] as String,
                                paket: kelasName,
                                progress: peserta['progress'] as int,
                              ),
                            ),
                          );
                        },
                        child: _buildPesertaCard(
                          sx, sy,
                          peserta['name'] as String,
                          peserta['univ'] as String,
                          peserta['progress'] as int,
                          i + 1,
                        ),
                      ),
                    );
                  }),

                  SizedBox(height: sy(80)),
                ],
              ),
            ),
          ),

          // ── Bottom navbar ──
          AppBottomNavBar(
            activeItem: NavItem.assignment,
            onItemTap: (item) {
              if (item != NavItem.assignment) {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  // ─── Class Info Card ──────────────────────────────────
  Widget _buildClassInfoCard(
      double Function(double) sx, double Function(double) sy) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(10)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: sx(32),
            height: sx(32),
            decoration: const BoxDecoration(
              color: Color(0xFFF0FCFF),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(Icons.school_outlined, size: sx(18), color: _teal),
            ),
          ),
          SizedBox(width: sx(10)),
          // Name + peserta count
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kelasName,
                  style: TextStyle(
                    color: _navy,
                    fontSize: sx(12),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${_pesertaList.length} Peserta',
                  style: TextStyle(
                    color: const Color(0xFF94A3B8),
                    fontSize: sx(9),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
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
    String univ,
    int progress,
    int index,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(10)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: sx(36),
            height: sx(36),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              'assets/images/avatar_profile.png',
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: sx(10)),

          // Name + University
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: _navy,
                    fontSize: sx(11),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  univ,
                  style: TextStyle(
                    color: const Color(0xFF94A3B8),
                    fontSize: sx(8),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: sx(8)),

          // Progress donut + percentage
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DonutChart(
                progress: progress / 100,
                size: sx(15),
                color: _teal,
              ),
              SizedBox(width: sx(4)),
              Text(
                '$progress%',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(11),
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

// ─── Donut Chart ──────────────────────────────────────
class _DonutChart extends StatelessWidget {
  final double progress;
  final double size;
  final Color color;

  const _DonutChart({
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
