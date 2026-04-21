import 'package:flutter/material.dart';
import '../notifikasi/notifikasi_screen.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import 'detail_paket_page.dart';

/// Detail Paket page — matches Figma 402×874 canvas (node 178:1504).
/// Background: backgroundBaru.png (header) + kotakmainPage.png (main).
/// Scrollable list of package cards with bottom navbar.
class PaketDetailScreen extends StatelessWidget {
  const PaketDetailScreen({super.key});

  // Package data
  static const _packages = [
    {
      'title': 'Beasiswa Unggulan',
      'deadline': 'Ditutup 03 Juni 2026',
      'price': 'Rp 49.000',
      'oldPrice': 'Rp 99.000',
    },
    {
      'title': 'Beasiswa YAPI',
      'deadline': 'Ditutup 01 Agustus 2026',
      'price': 'Rp 19.000',
      'oldPrice': 'Rp 49.000',
    },
    {
      'title': 'BSI Scholarship Unggulan',
      'deadline': 'Ditutup 01 September 2026',
      'price': 'Rp 39.000',
      'oldPrice': 'Rp 79.000',
    },
    {
      'title': 'BSI Scholarship Inspirasi',
      'deadline': 'Ditutup 17 Januari 2027',
      'price': 'Rp 39.000',
      'oldPrice': 'Rp 79.000',
    },
  ];

  static const _features = [
    'Akses full dokumen',
    '1 on 1 Mentoring',
    'Kalender Beasiswa',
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
            // BACKGROUND — backgroundBaru.png (header)
            Positioned(
              left: 0, right: 0, top: 0,
              height: sy(150),
              child: Image.asset(
                'assets/images/backgroundBaru.png',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),

            // BACKGROUND — kotakmainPage.png (left:0, top:99, w:402, h:801)
            Positioned(
              left: 0, right: 0,
              top: sy(99),
              height: sy(801),
              child: Image.asset(
                'assets/images/kotakmainPage.png',
                fit: BoxFit.fill,
              ),
            ),

            // NEXTGEN logo (matches home_page.dart)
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
              child: GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const NotifikasiScreen())),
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
              child: Icon(Icons.logout_outlined,
                  size: sx(25), color: Colors.white),
            ),

            // Back arrow (left:13, top:111, 24×24)
            Positioned(
              left: sx(13), top: sy(111),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Icon(Icons.arrow_back_ios,
                    size: sx(24), color: const Color(0xFF132440)),
              ),
            ),

            // "Paket" title (left:40, top:111)
            Positioned(
              left: sx(40), top: sy(111),
              child: Text(
                'Paket',
                style: TextStyle(
                  color: const Color(0xFF132440),
                  fontSize: sx(16),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            // Scrollable card area (from top:151 to just above navbar)
            Positioned(
              left: 0, right: 0,
              top: sy(143),
              bottom: sy(874 - 807), // stop at navbar top
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(bottom: sy(40)),
                  child: Column(
                    children: List.generate(_packages.length, (i) {
                      return Padding(
                        padding: EdgeInsets.only(
                          top: i == 0 ? sy(8) : sy(12),
                        ),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailPaketPage(
                                  title: _packages[i]['title']!,
                                  deadline: _packages[i]['deadline']!,
                                  price: _packages[i]['price']!,
                                  oldPrice: _packages[i]['oldPrice']!,
                                  features: _features,
                                ),
                              ),
                            );
                          },
                          child: _PaketCard(
                            sx: sx, sy: sy,
                            title: _packages[i]['title']!,
                            deadline: _packages[i]['deadline']!,
                            price: _packages[i]['price']!,
                            oldPrice: _packages[i]['oldPrice']!,
                            features: _features,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),

            // ═══ SHARED BOTTOM NAVBAR ═══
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
}

// ─── Package Card (362×158) ──────────────────────────
class _PaketCard extends StatelessWidget {
  final double Function(double) sx;
  final double Function(double) sy;
  final String title;
  final String deadline;
  final String price;
  final String oldPrice;
  final List<String> features;

  const _PaketCard({
    required this.sx,
    required this.sy,
    required this.title,
    required this.deadline,
    required this.price,
    required this.oldPrice,
    required this.features,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: sx(362),
      height: sy(158),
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
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Icon circle (left:16, top:16, 40×40)
          Positioned(
            left: sx(16), top: sy(16),
            child: Container(
              width: sx(40),
              height: sx(40),
              decoration: const ShapeDecoration(
                color: Color(0xFFF0FCFF),
                shape: OvalBorder(),
              ),
              child: Icon(Icons.school_outlined,
                  size: sx(24), color: const Color(0xFF016178)),
            ),
          ),

          // Title (left:67, top:20)
          Positioned(
            left: sx(67), top: sy(20),
            child: Text(
              title,
              style: TextStyle(
                color: const Color(0xFF016178),
                fontSize: sx(12),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Deadline (left:67, top:37)
          Positioned(
            left: sx(67), top: sy(37),
            child: Text(
              deadline,
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.25),
                fontSize: sx(10),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          // Price (right-aligned, top:20)
          Positioned(
            right: sx(16), top: sy(20),
            child: Text(
              price,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: const Color(0xFF016178),
                fontSize: sx(12),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Old price (right-aligned, top:37)
          Positioned(
            right: sx(16), top: sy(37),
            child: Text(
              oldPrice,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.25),
                fontSize: sx(10),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ),

          // Feature rows — each at 27px apart starting from top:65
          ...List.generate(features.length, (i) {
            final featureTop = sy(65 + (i * 27));
            return Stack(
              children: [
                // Green check circle (left:16, 14×14)
                Positioned(
                  left: sx(16), top: featureTop,
                  child: Container(
                    width: sx(14),
                    height: sx(14),
                    decoration: const ShapeDecoration(
                      color: Color(0xFF07DC00),
                      shape: OvalBorder(),
                    ),
                    child: Icon(Icons.check,
                        size: sx(8.4), color: Colors.white),
                  ),
                ),
                // Feature text (left:38)
                Positioned(
                  left: sx(38), top: featureTop - sy(5),
                  child: SizedBox(
                    width: sx(263),
                    child: Text(
                      features[i],
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: sx(10),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                        height: 2.4,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),

          // "Beli" button (right:16, bottom at ~top:120)
          Positioned(
            right: sx(16), top: sy(120),
            child: GestureDetector(
              onTap: () {},
              child: Container(
                padding: EdgeInsets.symmetric(
                    horizontal: sx(16), vertical: sx(2)),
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
    );
  }
}
