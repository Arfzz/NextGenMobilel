import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';

/// Detail page for a selected Paket — matches Figma node 479:1157.
/// Shows: scholarship info card, Fase Checkpoint list, and Persyaratan grid.
class DetailPaketPage extends StatelessWidget {
  final String title;
  final String deadline;
  final String price;
  final String oldPrice;
  final List<String> features;

  const DetailPaketPage({
    super.key,
    required this.title,
    required this.deadline,
    required this.price,
    required this.oldPrice,
    required this.features,
  });

  // Checkpoint data
  static const _checkpoints = [
    {'number': '1', 'title': 'Seleksi Administrasi', 'date': '30 Desember 2026'},
    {'number': '2', 'title': 'Paper Test', 'date': '07 Januari 2026'},
    {'number': '3', 'title': 'Pengumuman', 'date': '17 Januari 2026'},
  ];

  // Persyaratan data
  static const _persyaratan = [
    'Khusus semester 3',
    'Wajib memiliki SKTM',
    'Slip gaji orang tua',
    'Kartu Keluarga',
    'Esai tentang Ekonomi Syariah',
  ];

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
            // ── BACKGROUND — header ──
            Positioned(
              left: 0, right: 0, top: 0,
              height: sy(150),
              child: Image.asset(
                'assets/images/backgroundBaru.png',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),

            // ── BACKGROUND — white content area ──
            Positioned(
              left: 0, right: 0,
              top: sy(99),
              height: sy(801),
              child: Image.asset(
                'assets/images/kotakmainPage.png',
                fit: BoxFit.fill,
              ),
            ),

            // ── NEXTGEN logo ──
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

            // ── Scrollable content ──
            Positioned(
              left: 0, right: 0,
              top: sy(99),
              bottom: sy(874 - 807),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.only(bottom: sy(40)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: sy(12)),

                      // ── Back + "Paket" ──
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
                              'Paket',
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

                      SizedBox(height: sy(16)),

                      // ═══ SCHOLARSHIP INFO CARD ═══
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: sx(20)),
                        child: _buildInfoCard(sx, sy),
                      ),

                      SizedBox(height: sy(24)),

                      // ═══ FASE CHECKPOINT ═══
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: sx(20)),
                        child: Text(
                          'Fase Checkpoint',
                          style: TextStyle(
                            color: Colors.black.withValues(alpha: 0.50),
                            fontSize: sx(12),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      SizedBox(height: sy(8)),
                      ...List.generate(_checkpoints.length, (i) {
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: i < _checkpoints.length - 1 ? sy(8) : 0,
                          ),
                          child: _buildCheckpointRow(
                            sx, sy,
                            _checkpoints[i]['number']!,
                            _checkpoints[i]['title']!,
                            _checkpoints[i]['date']!,
                          ),
                        );
                      }),

                      SizedBox(height: sy(24)),

                      // ═══ PERSYARATAN ═══
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: sx(20)),
                        child: Text(
                          'Persyaratan',
                          style: TextStyle(
                            color: Colors.black.withValues(alpha: 0.50),
                            fontSize: sx(12),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      SizedBox(height: sy(8)),
                      _buildPersyaratanGrid(sx, sy),

                      SizedBox(height: sy(30)),
                    ],
                  ),
                ),
              ),
            ),

            // ── NAVBAR ──
            AppBottomNavBar(
              activeItem: NavItem.home,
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

  // ─────────── Scholarship Info Card ───────────
  Widget _buildInfoCard(
      double Function(double) sx, double Function(double) sy) {
    return Container(
      width: sx(362),
      decoration: ShapeDecoration(
        color: Colors.white,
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
      child: Padding(
        padding: EdgeInsets.all(sx(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: icon + title/deadline + price
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon circle
                Container(
                  width: sx(40),
                  height: sx(40),
                  decoration: const ShapeDecoration(
                    color: Color(0xFFF0FCFF),
                    shape: OvalBorder(),
                  ),
                  child: Icon(Icons.school_outlined,
                      size: sx(24), color: const Color(0xFF016178)),
                ),
                SizedBox(width: sx(11)),
                // Title + deadline
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: const Color(0xFF016178),
                          fontSize: sx(12),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: sy(2)),
                      Text(
                        deadline,
                        style: TextStyle(
                          color: Colors.black.withValues(alpha: 0.25),
                          fontSize: sx(10),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // Price column
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      price,
                      style: TextStyle(
                        color: const Color(0xFF016178),
                        fontSize: sx(12),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: sy(2)),
                    Text(
                      oldPrice,
                      style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.25),
                        fontSize: sx(10),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            SizedBox(height: sy(12)),

            // Feature rows with green checks
            ...features.map((feature) => Padding(
              padding: EdgeInsets.only(bottom: sy(6)),
              child: Row(
                children: [
                  Container(
                    width: sx(14),
                    height: sx(14),
                    decoration: const ShapeDecoration(
                      color: Color(0xFF07DC00),
                      shape: OvalBorder(),
                    ),
                    child: Icon(Icons.check,
                        size: sx(8.4), color: Colors.white),
                  ),
                  SizedBox(width: sx(10)),
                  Text(
                    feature,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: sx(10),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            )),

            SizedBox(height: sy(4)),

            // "Beli" button — aligned right
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: sx(16), vertical: sx(4)),
                  decoration: ShapeDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment(0.03, -0.06),
                      end: Alignment(0.95, 1.41),
                      colors: [Color(0xFF132440), Color(0xFF016178)],
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(sx(16)),
                    ),
                  ),
                  child: Text(
                    'Beli',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: sx(12),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────── Checkpoint Row ───────────
  Widget _buildCheckpointRow(
    double Function(double) sx,
    double Function(double) sy,
    String number,
    String titleText,
    String date,
  ) {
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
              color: Color(0x26000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            )
          ],
        ),
        child: Row(
          children: [
            SizedBox(width: sx(12)),
            // Numbered circle
            Container(
              width: sx(27),
              height: sx(27),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF132440), Color(0xFF016178)],
                ),
              ),
              child: Center(
                child: Text(
                  number,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: sx(12),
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
                    titleText,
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

  // ─────────── Persyaratan Grid (2 columns) ───────────
  Widget _buildPersyaratanGrid(
      double Function(double) sx, double Function(double) sy) {
    // Build two-column layout from the single list
    final leftCol = _persyaratan;
    final rightCol = _persyaratan; // duplicated as shown in Figma

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: leftCol
                  .map((item) => Padding(
                        padding: EdgeInsets.only(bottom: sy(8)),
                        child: _buildPersyaratanItem(sx, sy, item),
                      ))
                  .toList(),
            ),
          ),
          SizedBox(width: sx(16)),
          // Right column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: rightCol
                  .map((item) => Padding(
                        padding: EdgeInsets.only(bottom: sy(8)),
                        child: _buildPersyaratanItem(sx, sy, item),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersyaratanItem(
      double Function(double) sx, double Function(double) sy, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: sx(14),
          height: sx(14),
          margin: EdgeInsets.only(top: sy(2)),
          decoration: const ShapeDecoration(
            color: Color(0xFF07DC00),
            shape: OvalBorder(),
          ),
          child: Icon(Icons.check, size: sx(8.4), color: Colors.white),
        ),
        SizedBox(width: sx(8)),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.black,
              fontSize: sx(10),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
