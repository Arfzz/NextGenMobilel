import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../widgets/app_bottom_nav_bar.dart';

/// Peserta Detail Page — Figma node 390:1895.
/// Shown when a mentor taps a peserta card on the mentor dashboard.
/// Displays the student's profile, checkpoint status, and progress.
class PesertaDetailPage extends StatelessWidget {
  final String name;
  final String paket;
  final int progress;

  const PesertaDetailPage({
    super.key,
    required this.name,
    required this.paket,
    required this.progress,
  });

  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);
  static const Color _gold = Color(0xFFF2BC45);
  static const Color _green = Color(0xFF4CAF50);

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
          colors: [_navy, _teal],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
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

            // ── Scrollable content ──
            Positioned(
              left: 0, right: 0,
              top: sy(99),
              bottom: sy(874 - 807),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: sx(20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: sy(12)),

                      // ── Back arrow ──
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Icon(Icons.arrow_back_ios,
                            size: sx(20), color: _navy),
                      ),

                      SizedBox(height: sy(12)),

                      // ═══ PROFILE CARD ═══
                      _buildProfileCard(sx, sy),

                      SizedBox(height: sy(20)),

                      // ═══ FASE CHECKPOINT ═══
                      Text(
                        'Fase Checkpoint',
                        style: TextStyle(
                          color: Colors.black.withValues(alpha: 0.50),
                          fontSize: sx(12),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: sy(8)),
                      _buildCheckpointRow(sx, sy, 1, 'Seleksi Administrasi',
                          '30 Desember 2026', true),
                      SizedBox(height: sy(8)),
                      _buildCheckpointRow(sx, sy, 2, 'Paper Test',
                          '07 Januari 2027', true),
                      SizedBox(height: sy(8)),
                      _buildCheckpointRow(
                          sx, sy, 3, 'Pengumuman', '17 Januari 2027', false),

                      SizedBox(height: sy(20)),

                      // ═══ PROGRESS PENUGASAN ═══
                      _buildProgressBar(sx, sy),

                      SizedBox(height: sy(40)),
                    ],
                  ),
                ),
              ),
            ),

            // ── Bottom navbar ──
            AppBottomNavBar(
              activeItem: NavItem.home,
              onItemTap: (item) {
                if (item == NavItem.home) {
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // ─── Profile Card ─────────────────────────────────────
  Widget _buildProfileCard(
      double Function(double) sx, double Function(double) sy) {

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(sx(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(12)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x26000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          // Avatar with gradient fallback
          Container(
            width: sx(52),
            height: sx(52),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [_navy, _teal]),
              image: const DecorationImage(
                image: AssetImage('assets/images/avatar_profile.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: sx(12)),

          // Name + paket
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: _navy,
                    fontSize: sx(13),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: sy(2)),
                Text(
                  paket,
                  style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.40),
                    fontSize: sx(10),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: sx(8)),

          // Donut progress icon + percentage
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

  // ─── Checkpoint Row ───────────────────────────────────
  Widget _buildCheckpointRow(
    double Function(double) sx,
    double Function(double) sy,
    int number,
    String title,
    String date,
    bool isCompleted,
  ) {
    return Container(
      width: double.infinity,
      height: sy(42),
      padding: EdgeInsets.symmetric(horizontal: sx(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(8)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          // Numbered circle
          Container(
            width: sx(22),
            height: sx(22),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [_navy, _teal]),
            ),
            child: Center(
              child: Text(
                '$number',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: sx(10),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(width: sx(9)),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: _teal,
                    fontSize: sx(10),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  date,
                  style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.25),
                    fontSize: sx(8),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // Check icon
          Icon(
            Icons.check_circle,
            size: sx(18),
            color: isCompleted ? _green : const Color(0xFFB0BEC5),
          ),
        ],
      ),
    );
  }

  // ─── Progress Bar ─────────────────────────────────────
  Widget _buildProgressBar(
      double Function(double) sx, double Function(double) sy) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label row: "Progress Penugasan" + "6/10"
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progress Penugasan',
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.50),
                fontSize: sx(8),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
              ),
            ),
            Text(
              '6/10',
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.50),
                fontSize: sx(8),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        SizedBox(height: sy(4)),

        // Progress bar
        SizedBox(
          width: double.infinity,
          height: sy(9),
          child: Stack(
            children: [
              // Dark background
              Container(
                decoration: BoxDecoration(
                  color: _navy,
                  borderRadius: BorderRadius.circular(sx(8)),
                ),
              ),
              // Yellow fill (6/10 = 60%)
              FractionallySizedBox(
                widthFactor: 0.60,
                child: Container(
                  decoration: BoxDecoration(
                    color: _gold,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(sx(8)),
                      bottomLeft: Radius.circular(sx(8)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: sy(6)),

        // Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: sx(10),
              height: sx(10),
              decoration: BoxDecoration(
                color: _gold,
                borderRadius: BorderRadius.circular(sx(3)),
              ),
            ),
            SizedBox(width: sx(5)),
            Text(
              'Selesai',
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.50),
                fontSize: sx(8),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(width: sx(15)),
            Container(
              width: sx(10),
              height: sx(10),
              decoration: BoxDecoration(
                color: _navy,
                borderRadius: BorderRadius.circular(sx(3)),
              ),
            ),
            SizedBox(width: sx(5)),
            Text(
              'Belum selesai',
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.50),
                fontSize: sx(8),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─── Donut Chart matching mentor dashboard style ──────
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

