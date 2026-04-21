import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import 'detail_penugasan_page.dart';

/// Assignment Dashboard — matches Figma node 187:2202.
/// Scrollable page with: Paket terpilih, Fase Checkpoint, Penugasan,
/// Mentoring, Akses Dokumen sections.
class DashboardPenugasanPage extends StatelessWidget {
  const DashboardPenugasanPage({super.key});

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
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // ── Gradient header bar (h:99) ──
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

            // ── NEXTGEN logo (left:20, top:58) ──
            Positioned(
              left: sx(20), top: sy(58),
              child: Image.asset(
                'assets/images/logoBaru.png',
                width: sx(84),
                height: sy(28.33),
                fit: BoxFit.contain,
              ),
            ),

            // Header icons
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

            // ── Scrollable content area (below header) ──
            Positioned(
              left: 0, right: 0,
              top: sy(99),
              bottom: sy(874 - 807), // leave room for navbar
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.only(bottom: sy(20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: sy(12)),

                      // ── Back + "Dashboard" ──
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: sx(13)),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Icon(Icons.arrow_back_ios,
                                  size: sx(24),
                                  color: const Color(0xFF132440)),
                            ),
                            SizedBox(width: sx(5)),
                            Text(
                              'Dashboard',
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

                      SizedBox(height: sy(20)),

                      // ═══ PAKET TERPILIH ═══
                      _sectionLabel(sx, 'Paket terpilih'),
                      SizedBox(height: sy(6)),
                      _paketCard(sx, sy),

                      SizedBox(height: sy(18)),

                      // ═══ FASE CHECKPOINT ═══
                      _sectionLabel(sx, 'Fase Checkpoint'),
                      SizedBox(height: sy(6)),
                      _checkpointRow(sx, sy, 1, 'Seleksi Administrasi',
                          '30 Desember 2026', true),
                      SizedBox(height: sy(8)),
                      _checkpointRow(
                          sx, sy, 2, 'Paper Test', '07 Januari 2026', false),
                      SizedBox(height: sy(8)),
                      _checkpointRow(sx, sy, 3, 'Pengumuman',
                          '17 Januari 2026', false),

                      SizedBox(height: sy(18)),

                      // ═══ PENUGASAN ═══
                      _sectionLabel(sx, 'Penugasan'),
                      SizedBox(height: sy(6)),
                      _progressBar(sx, sy),
                      SizedBox(height: sy(10)),
                      _filterChips(sx, sy),
                      SizedBox(height: sy(10)),
                      _taskRow(sx, sy, 'Berkas Administrasi',
                          '13 November 2026', () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DetailPenugasanPage(
                              title: 'Berkas Administrasi',
                              deadline: '13 November 2026',
                            ),
                          ),
                        );
                      }),
                      SizedBox(height: sy(8)),
                      _taskRow(sx, sy, 'Pengetahuan Ekonomi Syariah',
                          '20 November 2026', () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DetailPenugasanPage(
                              title: 'Pengetahuan Ekonomi Syariah',
                              deadline: '20 November 2026',
                            ),
                          ),
                        );
                      }),
                      SizedBox(height: sy(8)),
                      _taskRow(
                          sx, sy, 'Latihan Paper Test', '01 Desember 2026', () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DetailPenugasanPage(
                              title: 'Latihan Paper Test',
                              deadline: '01 Desember 2026',
                            ),
                          ),
                        );
                      }),

                      SizedBox(height: sy(18)),

                      // ═══ MENTORING ═══
                      _sectionLabel(sx, 'Mentoring'),
                      SizedBox(height: sy(6)),
                      _filterChips(sx, sy),
                      SizedBox(height: sy(10)),
                      _mentoringRow(
                          sx, sy, 'Mentoring #2', '10 November 2026'),
                      SizedBox(height: sy(8)),
                      _mentoringRow(
                          sx, sy, 'Mentoring #3', '30 November 2026'),

                      SizedBox(height: sy(18)),

                      // ═══ AKSES DOKUMEN ═══
                      _sectionLabel(sx, 'Akses Dokumen'),
                      SizedBox(height: sy(6)),
                      _documentRow(sx, sy, 'Contoh Esai Eksyar 2024',
                          'Diupload pada 21 Januari 2025'),
                      SizedBox(height: sy(8)),
                      _documentRow(
                          sx,
                          sy,
                          'Berkas BSI Scholarship Inspirasi 2024',
                          'Diupload pada 21 Januari 2025'),

                      SizedBox(height: sy(30)),
                    ],
                  ),
                ),
              ),
            ),

            // ── NAVBAR — standard with FAB, assignment active ──
            AppBottomNavBar(
              activeItem: NavItem.assignment,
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

  // ─────────── Section Label ───────────
  Widget _sectionLabel(double Function(double) sx, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.black.withValues(alpha: 0.50),
          fontSize: sx(12),
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // ─────────── Paket Terpilih Card ───────────
  Widget _paketCard(double Function(double) sx, double Function(double) sy) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: Container(
        width: sx(362),
        height: sy(51),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(sx(8)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            SizedBox(width: sx(12)),
            // Graduate cap icon in circle
            Container(
              width: sx(27),
              height: sx(27),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF132440), Color(0xFF016178)],
                ),
              ),
              child: Icon(Icons.school_outlined,
                  size: sx(16), color: Colors.white),
            ),
            SizedBox(width: sx(8)),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BSI Scholarship Inspirasi',
                  style: TextStyle(
                    color: const Color(0xFF016178),
                    fontSize: sx(10),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '17 Januari 2027',
                  style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.25),
                    fontSize: sx(8),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─────────── Checkpoint Row ───────────
  Widget _checkpointRow(
    double Function(double) sx,
    double Function(double) sy,
    int number,
    String title,
    String date,
    bool isCompleted,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: Container(
        width: sx(362),
        height: sy(42),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(sx(8)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            SizedBox(width: sx(12)),
            // Numbered circle
            Container(
              width: sx(22),
              height: sx(22),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF132440), Color(0xFF016178)],
                ),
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
                      color: const Color(0xFF016178),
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
              color: isCompleted
                  ? const Color(0xFF4CAF50)
                  : const Color(0xFFB0BEC5),
            ),
            SizedBox(width: sx(12)),
          ],
        ),
      ),
    );
  }

  // ─────────── Progress Bar ───────────
  Widget _progressBar(
      double Function(double) sx, double Function(double) sy) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: Column(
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
            width: sx(361),
            height: sy(9),
            child: Stack(
              children: [
                // Dark background
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF132440),
                    borderRadius: BorderRadius.circular(sx(8)),
                  ),
                ),
                // Yellow fill (6/10 ≈ 60% → 225.4/361)
                FractionallySizedBox(
                  widthFactor: 225.405 / 361,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2BC45),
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
                  color: const Color(0xFFF2BC45),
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
                  color: const Color(0xFF132440),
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
      ),
    );
  }

  // ─────────── Filter Chips ───────────
  Widget _filterChips(
      double Function(double) sx, double Function(double) sy) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: Row(
        children: [
          // Filled chip — "Belum Selesai"
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: sx(16), vertical: sy(4)),
            decoration: BoxDecoration(
              color: const Color(0xFF016178),
              borderRadius: BorderRadius.circular(sx(16)),
            ),
            child: Text(
              'Belum Selesai',
              style: TextStyle(
                color: Colors.white,
                fontSize: sx(8),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: sx(8)),
          // Outlined chip — "Selesai"
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: sx(16), vertical: sy(4)),
            decoration: BoxDecoration(
              border: Border.all(
                  color: const Color(0xFF016178), width: 1.5),
              borderRadius: BorderRadius.circular(sx(16)),
            ),
            child: Text(
              'Selesai',
              style: TextStyle(
                color: const Color(0xFF016178),
                fontSize: sx(8),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────── Task Row (Penugasan) ───────────
 Widget _taskRow(
  double Function(double) sx,
  double Function(double) sy,
  String title,
  String date,
  VoidCallback onTap,
) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: sx(20)),
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: sx(362),
        height: sy(51),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(sx(8)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x26000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            )
          ],
        ),
        child: Row(
          children: [
            SizedBox(width: sx(12)),
            Container(
              width: sx(27),
              height: sx(27),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF132440), Color(0xFF016178)],
                ),
              ),
              child: Icon(
                Icons.assignment_outlined,
                size: sx(17),
                color: Colors.white,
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
                      color: Color(0xFF016178),
                      fontSize: sx(10),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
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
            SizedBox(width: sx(12)),
          ],
        ),
      ),
    ),
  );
}

  // ─────────── Mentoring Row ───────────
  Widget _mentoringRow(double Function(double) sx, double Function(double) sy,
      String title, String date) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: Container(
        width: sx(362),
        height: sy(51),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(sx(8)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            SizedBox(width: sx(12)),
            Container(
              width: sx(27),
              height: sx(27),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF132440), Color(0xFF016178)],
                ),
              ),
              child: Icon(Icons.people_outline_rounded,
                  size: sx(16), color: Colors.white),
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
                      color: const Color(0xFF016178),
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
            SizedBox(width: sx(12)),
          ],
        ),
      ),
    );
  }

  // ─────────── Document Row (Akses Dokumen) ───────────
  Widget _documentRow(double Function(double) sx, double Function(double) sy,
      String title, String date) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: Container(
        width: sx(362),
        height: sy(51),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(sx(8)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            SizedBox(width: sx(12)),
            Container(
              width: sx(27),
              height: sx(27),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF132440), Color(0xFF016178)],
                ),
              ),
              child: Icon(Icons.description_outlined,
                  size: sx(16), color: Colors.white),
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
                      color: const Color(0xFF016178),
                      fontSize: sx(10),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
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
            // Download icon
            Icon(Icons.download_rounded,
                size: sx(23), color: const Color(0xFF016178)),
            SizedBox(width: sx(12)),
          ],
        ),
      ),
    );
  }
}
