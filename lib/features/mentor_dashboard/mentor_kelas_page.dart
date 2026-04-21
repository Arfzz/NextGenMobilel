import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import 'mentor_isi_kelas_page.dart';

/// Mentor Kelas Page — Figma node 382:766.
/// Shows a 2-column grid of beasiswa/kelas cards.
/// Each card has an image area on top and a label with icon below.
class MentorKelasPage extends StatelessWidget {
  const MentorKelasPage({super.key});

  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);

  // Sample kelas data — using actual Figma assets
  static const List<Map<String, String>> _kelasList = [
    {'name': 'Beasiswa Unggulan', 'image': 'assets/images/5cd5f7dbecf513952608cffd8af2c93e8458a78b.png'},
    {'name': 'Beasiswa Tanoto Foundation', 'image': 'assets/images/119108c05014ed77b0fd9a3579a7283cd4483719.png'},
    {'name': 'Beasiswa KIP Kuliah', 'image': 'assets/images/d84a43624fc32edd64822320755983245ee3bd91.png'},
    {'name': 'BSI Scholarship Inspirasi', 'image': 'assets/images/39a4844a919759484c9150372b6a1c9f73562cf9.png'},
    {'name': 'Beasiswa Tanoto Foundation', 'image': 'assets/images/119108c05014ed77b0fd9a3579a7283cd4483719.png'},
    {'name': 'Beasiswa Unggulan', 'image': 'assets/images/5cd5f7dbecf513952608cffd8af2c93e8458a78b.png'},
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

          // ── "← Kelas" header ──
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
                  'Kelas',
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

          // ── Grid of kelas cards ──
          Positioned(
            left: sx(20),
            right: sx(20),
            top: sy(151),
            bottom: sy(874 - 807),
            child: GridView.builder(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(bottom: sy(30)),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: sy(16),
                crossAxisSpacing: sx(16),
                childAspectRatio: 173 / 117,
              ),
              itemCount: _kelasList.length,
              itemBuilder: (context, index) {
                final kelas = _kelasList[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MentorIsiKelasPage(
                            kelasName: kelas['name']!),
                      ),
                    );
                  },
                  child: _buildKelasCard(
                    sx, sy,
                    kelas['name']!,
                    kelas['image']!,
                  ),
                );
              },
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

  Widget _buildKelasCard(
    double Function(double) sx,
    double Function(double) sy,
    String name,
    String imagePath,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image area (top portion ~66% of card height)
          Expanded(
            flex: 77,
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(sx(8)),
                topRight: Radius.circular(sx(8)),
              ),
              child: Image.asset(
                imagePath,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Label area (bottom ~34%)
          Expanded(
            flex: 40,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: sx(8),
                vertical: sy(4),
              ),
              child: Row(
                children: [
                  // Light blue circle with icon
                  Container(
                    width: sx(24),
                    height: sx(24),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF0FCFF),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.school_outlined,
                        size: sx(14),
                        color: _teal,
                      ),
                    ),
                  ),
                  SizedBox(width: sx(5)),
                  // Beasiswa name
                  Expanded(
                    child: Text(
                      name,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: sx(9),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        height: 1.33,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
