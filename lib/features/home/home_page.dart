import 'package:flutter/material.dart';
import '../paket/paket_detail_screen.dart';
import '../paket/detail_paket_page.dart';
import '../mentor/mentor_chat_screen.dart';
import '../notifikasi/notifikasi_screen.dart';

/// Home tab content — matches Figma node 166:794 (402×874 canvas).
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return SizedBox.expand(
      child: Stack(
        children: [
          // ── BACKGROUND — gradient header ──
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: sy(230),
            child: Image.asset(
              'assets/images/backgroundBaru.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),

          // ── BACKGROUND — white content area ──
          Positioned(
            left: 0,
            right: 0,
            top: sy(149),
            bottom: 0,
            child: Image.asset(
              'assets/images/kotakmainPage.png',
              fit: BoxFit.fill,
            ),
          ),

          // ── NEXTGEN logo (left:20, top:55) ──
          Positioned(
            left: sx(20),
            top: sy(55),
            child: Image.asset(
              'assets/images/logoBaru.png',
              width: sx(84),
              height: sy(28.33),
              fit: BoxFit.contain,
            ),
          ),

          // ── Action icons (top right, y:58) ──
          Positioned(
            left: sx(293),
            top: sy(58),
            child: GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const NotifikasiScreen())),
              child: Icon(Icons.notifications_outlined,
                  size: sx(24), color: Colors.white),
            ),
          ),
          Positioned(
            left: sx(325),
            top: sy(58),
            child: Icon(Icons.settings_outlined,
                size: sx(24), color: Colors.white),
          ),
          Positioned(
            left: sx(357),
            top: sy(58),
            child: Icon(Icons.logout,
                size: sx(25), color: Colors.white),
          ),

          // ── PROFILE CARD ──
          Positioned(
            left: sx(21),
            top: sy(96),
            child: _buildProfileCard(sx, sy),
          ),

          // ── PENUGASAN & MENTORING TERDEKAT ──
          Positioned(
            left: sx(20),
            top: sy(236),
            child: _buildNearbySection(sx, sy),
          ),

          // ── ARTIKEL TERKINI label ──
          Positioned(
            left: sx(20),
            top: sy(333),
            child: Text(
              'Artikel Terkini',
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.50),
                fontSize: sx(12),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          // ── Article cards (horizontal scroll with actual images) ──
          Positioned(
            left: 0,
            right: 0,
            top: sy(359),
            height: sy(138),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: sx(20)),
              children: [
                _buildArticleImageCard(sx, sy,
                    'assets/images/artikel2.png'),
                SizedBox(width: sx(12)),
                _buildArticleImageCard(sx, sy,
                    'assets/images/artikel1.png'),
              ],
            ),
          ),

          // ── PAKET label ──
          Positioned(
            left: sx(20),
            top: sy(521),
            child: GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PaketDetailScreen())),
              child: Text(
                'Paket',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(12),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // ── "Lihat Selengkapnya →" ──
          Positioned(
            left: sx(290),
            top: sy(525),
            child: GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PaketDetailScreen())),
              child: Row(
                children: [
                  Text(
                    'Lihat Selengkapnya',
                    style: TextStyle(
                      color: Colors.black.withValues(alpha: 0.50),
                      fontSize: sx(8),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: sx(2)),
                  Icon(Icons.arrow_forward_ios,
                      size: sx(8),
                      color: Colors.black.withValues(alpha: 0.50)),
                ],
              ),
            ),
          ),

          // ── Paket cards (horizontal scroll) ──
          Positioned(
            left: 0,
            right: 0,
            top: sy(547),
            height: sy(51),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: sx(20)),
              children: [
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const DetailPaketPage(
                        title: 'Beasiswa Unggulan',
                        deadline: 'Ditutup 03 Juni 2026',
                        price: 'Rp 49.000',
                        oldPrice: 'Rp 99.000',
                        features: ['Akses full dokumen', '1 on 1 Mentoring', 'Kalender Beasiswa'],
                      ))),
                  child: _buildPaketCard(sx, sy,
                      'Beasiswa Unggulan', '03 Juni 2026'),
                ),
                SizedBox(width: sx(8)),
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const DetailPaketPage(
                        title: 'Beasiswa YAPI',
                        deadline: 'Ditutup 01 Agustus 2026',
                        price: 'Rp 19.000',
                        oldPrice: 'Rp 49.000',
                        features: ['Akses full dokumen', '1 on 1 Mentoring', 'Kalender Beasiswa'],
                      ))),
                  child: _buildPaketCard(sx, sy,
                      'Beasiswa YAPI', '01 Agustus 2026'),
                ),
                SizedBox(width: sx(8)),
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const DetailPaketPage(
                        title: 'Beasiswa YAPI',
                        deadline: 'Ditutup 01 Agustus 2026',
                        price: 'Rp 19.000',
                        oldPrice: 'Rp 49.000',
                        features: ['Akses full dokumen', '1 on 1 Mentoring', 'Kalender Beasiswa'],
                      ))),
                  child: _buildPaketCard(sx, sy,
                      'Beasiswa YAPI', '01 Agustus 2026'),
                ),
              ],
            ),
          ),

          // ── MENTOR NEXTGEN label ──
          Positioned(
            left: sx(20),
            top: sy(622),
            child: GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const MentorChatScreen())),
              child: Text(
                'Mentor NextGen',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(12),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // ── Mentor cards (horizontal scroll) ──
          Positioned(
            left: 0,
            right: 0,
            top: sy(648),
            height: sy(131),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: sx(20)),
              children: [
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const MentorChatScreen())),
                  child: _buildMentorCard(sx, sy,
                      'Bambang', 'Awardee BSI Scholarship', 5),
                ),
                SizedBox(width: sx(12)),
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const MentorChatScreen())),
                  child: _buildMentorCard(sx, sy,
                      'Bambang', 'Awardee BSI Scholarship', 5),
                ),
                SizedBox(width: sx(12)),
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const MentorChatScreen())),
                  child: _buildMentorCard(sx, sy,
                      'Bambang', 'Awardee BSI Scholarship', 5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Profile Card (362×124) ──────────────────────────
  Widget _buildProfileCard(
      double Function(double) sx, double Function(double) sy) {
    return SizedBox(
      width: sx(362),
      height: sy(124),
      child: Stack(
        children: [
          // Card background
          Container(
            width: sx(362),
            height: sy(124),
            decoration: ShapeDecoration(
              gradient: const LinearGradient(
                begin: Alignment(0.50, -0.00),
                end: Alignment(0.50, 1.00),
                colors: [Colors.white, Color(0xFFF0FCFF)],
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
          // Profile avatar with actual image
          Positioned(
            left: sx(16),
            top: sy(16),
            child: Container(
              width: sx(48),
              height: sx(48),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/avatar_profile.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Name
          Positioned(
            left: sx(72),
            top: sy(23),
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
          // University
          Positioned(
            left: sx(72),
            top: sy(41),
            child: Text(
              'IPB University',
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.50),
                fontSize: sx(10),
                fontFamily: 'Poppins',
              ),
            ),
          ),
          // Progress column
          Positioned(
            left: sx(242),
            top: sy(16),
            child: SizedBox(
              width: sx(52),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    Text('Progress',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.black.withValues(alpha: 0.50),
                            fontSize: sx(8),
                            fontFamily: 'Poppins')),
                    Text('75%',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: sx(16),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500)),
                    Text('fase dilewati',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.black.withValues(alpha: 0.50),
                            fontSize: sx(8),
                            fontFamily: 'Poppins')),
                  ],
                ),
              ),
            ),
          ),
          // Ditutup column
          Positioned(
            left: sx(306),
            top: sy(16),
            child: SizedBox(
              width: sx(40),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    Text('Ditutup',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.black.withValues(alpha: 0.50),
                            fontSize: sx(8),
                            fontFamily: 'Poppins')),
                    Text('24',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: sx(16),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500)),
                    Text('hari lagi',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.black.withValues(alpha: 0.50),
                            fontSize: sx(8),
                            fontFamily: 'Poppins')),
                  ],
                ),
              ),
            ),
          ),
          // Progress Penugasan label
          Positioned(
            left: sx(16),
            top: sy(73),
            child: Text('Progress Penugasan',
                style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.50),
                    fontSize: sx(8),
                    fontFamily: 'Poppins')),
          ),
          // 6/10
          Positioned(
            left: sx(203),
            top: sy(73),
            child: Text('6/10',
                style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.50),
                    fontSize: sx(8),
                    fontFamily: 'Poppins')),
          ),
          // Progress bar bg
          Positioned(
            left: sx(16),
            top: sy(89),
            child: Container(
              width: sx(205),
              height: sy(9),
              decoration: ShapeDecoration(
                color: const Color(0xFF132440),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(sx(8))),
              ),
            ),
          ),
          // Progress bar fill
          Positioned(
            left: sx(16),
            top: sy(89),
            child: Container(
              width: sx(128),
              height: sy(9),
              decoration: ShapeDecoration(
                color: const Color(0xFFF2BC45),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(sx(8)),
                    bottomLeft: Radius.circular(sx(8)),
                  ),
                ),
              ),
            ),
          ),
          // Legend
          Positioned(
            left: sx(16),
            top: sy(104),
            child: Row(
              children: [
                Container(
                  width: sx(6), height: sx(6),
                  decoration: ShapeDecoration(
                    color: const Color(0xFFF2BC45),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(1)),
                  ),
                ),
                SizedBox(width: sx(3)),
                Text('Selesai',
                    style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.50),
                        fontSize: sx(6), fontFamily: 'Poppins')),
                SizedBox(width: sx(8)),
                Container(
                  width: sx(6), height: sx(6),
                  decoration: ShapeDecoration(
                    color: const Color(0xFF132440),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(1)),
                  ),
                ),
                SizedBox(width: sx(3)),
                Text('Belum selesai',
                    style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.50),
                        fontSize: sx(6), fontFamily: 'Poppins')),
              ],
            ),
          ),
          // Beasiswa dibuka
          Positioned(
            left: sx(262),
            top: sy(71),
            child: SizedBox(
              width: sx(68),
              child: Column(
                children: [
                  Text('Beasiswa dibuka',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.black.withValues(alpha: 0.50),
                          fontSize: sx(8), fontFamily: 'Poppins')),
                  Text('10',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: sx(16),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Nearby Section ──────────────────────────────────
  Widget _buildNearbySection(
      double Function(double) sx, double Function(double) sy) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildNearbyCard(sx, sy, 'Penugasan Terdekat', 'Draft Esai Diri...',
            '24 Maret 2026', Icons.description_outlined,
            const Color(0xFFF0FCFF), const Color(0xFF016178), sx(173)),
        SizedBox(width: sx(15)),
        _buildNearbyCard(sx, sy, 'Mentoring Terdekat', 'Mentoring #1',
            '26 Maret 2026', Icons.groups_outlined,
            const Color(0xFFFFF8E6), const Color(0xFFF2BC45), sx(174)),
      ],
    );
  }

  Widget _buildNearbyCard(
      double Function(double) sx, double Function(double) sy,
      String label, String title, String date, IconData icon,
      Color iconBg, Color iconFg, double width) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(10), fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500)),
          SizedBox(height: sy(7)),
          Container(
            width: sx(173),
            height: sy(51),
            padding: EdgeInsets.symmetric(horizontal: sx(10)),
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(sx(8))),
              shadows: const [
                BoxShadow(color: Color(0x26000000),
                    blurRadius: 4, offset: Offset(0, 2)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: sx(27), height: sx(27),
                  decoration: ShapeDecoration(
                      color: iconBg, shape: const OvalBorder()),
                  child: Icon(icon, size: sx(14), color: iconFg),
                ),
                SizedBox(width: sx(8)),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              color: const Color(0xFF016178),
                              fontSize: sx(10), fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis),
                      SizedBox(height: sx(2)),
                      Text(date,
                          style: TextStyle(
                              color: Colors.black.withValues(alpha: 0.25),
                              fontSize: sx(8), fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Article Image Card (245×138) ─────────────────────
  Widget _buildArticleImageCard(double Function(double) sx,
      double Function(double) sy, String imagePath) {
    return Container(
      width: sx(245),
      height: sy(138),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(sx(8)),
        boxShadow: const [
          BoxShadow(color: Color(0x3F000000),
              blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        imagePath,
        fit: BoxFit.cover,
      ),
    );
  }

  // ─── Paket Card (160×51) ───────────────────────────
  Widget _buildPaketCard(double Function(double) sx,
      double Function(double) sy, String title, String date) {
    return Container(
      width: sx(160),
      height: sy(51),
      padding: EdgeInsets.symmetric(horizontal: sx(10)),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(sx(8))),
        shadows: const [
          BoxShadow(color: Color(0x26000000),
              blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: sx(27), height: sx(27),
            decoration: const ShapeDecoration(
                color: Color(0xFFF0FCFF), shape: OvalBorder()),
            child: Icon(Icons.school_outlined,
                size: sx(14), color: const Color(0xFF016178)),
          ),
          SizedBox(width: sx(8)),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: const Color(0xFF016178),
                        fontSize: sx(10), fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis),
                SizedBox(height: sx(2)),
                Text(date,
                    style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.25),
                        fontSize: sx(8), fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Mentor Card (131×131) ─────────────────────────
  Widget _buildMentorCard(double Function(double) sx,
      double Function(double) sy, String name, String title, int stars) {
    return Container(
      width: sx(131),
      height: sy(131),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(sx(8))),
        shadows: const [
          BoxShadow(color: Color(0x3F000000),
              blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Avatar with gold ring + actual image
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: sx(58.95), height: sx(58.95),
                decoration: const ShapeDecoration(
                    color: Color(0xFFEFAD05), shape: OvalBorder()),
              ),
              Container(
                width: sx(54), height: sx(54),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/images/avatar_profile.png',
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
          SizedBox(height: sy(6)),
          Text(name,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.black,
                  fontSize: sx(10), fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500)),
          SizedBox(height: sy(2)),
          Text(title,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(8), fontFamily: 'Poppins')),
          SizedBox(height: sy(3)),
          // Star rating
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (i) => Icon(
                i < stars ? Icons.star : Icons.star_border,
                size: sx(9),
                color: const Color(0xFFF2BC45),
              ),
            ),
          ),
        ],
      ),
    );
  }
} 
