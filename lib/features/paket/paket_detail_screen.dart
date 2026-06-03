import 'package:flutter/material.dart';
import '../notifikasi/notifikasi_screen.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import 'detail_paket_page.dart';
import '../../core/services/student_service.dart';
import '../../core/models/package_model.dart';
import '../../core/services/auth_service.dart';

/// Detail Paket page — matches Figma 402×874 canvas (node 178:1504).
class PaketDetailScreen extends StatefulWidget {
  const PaketDetailScreen({super.key});

  @override
  State<PaketDetailScreen> createState() => _PaketDetailScreenState();
}

class _PaketDetailScreenState extends State<PaketDetailScreen> {
  final _studentService = StudentService();
  List<PackageModel> _packages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await _studentService.getPackages();
    if (!mounted) return;
    setState(() {
      _packages = data;
      _isLoading = false;
    });
  }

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
            Positioned(
              left: 0, right: 0, top: 0, height: sy(150),
              child: Image.asset('assets/images/backgroundBaru.png',
                  fit: BoxFit.cover, alignment: Alignment.topCenter),
            ),
            Positioned(
              left: 0, right: 0, top: sy(99), height: sy(801),
              child: Image.asset('assets/images/kotakmainPage.png',
                  fit: BoxFit.fill),
            ),
            Positioned(
              left: sx(20), top: sy(58),
              child: Image.asset('assets/images/logoBaru.png',
                  width: sx(84), height: sy(28.33), fit: BoxFit.contain),
            ),
            Positioned(
              left: sx(325), top: sy(58),
              child: GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const NotifikasiScreen())),
                child: Icon(Icons.notifications_outlined,
                    size: sx(24), color: Colors.white),
              ),
            ),
            Positioned(
              left: sx(357), top: sy(58),
              child: GestureDetector(
                onTap: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => Dialog(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Container(
                                width: 32, height: 32,
                                decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFFEBEE)),
                                child: const Icon(Icons.logout, size: 18, color: Color(0xFFEF5350)),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(child: Text('Keluar Akun',
                                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF132440)))),
                            ]),
                            const SizedBox(height: 12),
                            const Text(
                              'Apakah kamu yakin ingin keluar dari akun?',
                              style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Colors.black87),
                            ),
                            const SizedBox(height: 24),
                            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                              GestureDetector(
                                onTap: () => Navigator.pop(ctx, false),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(color: const Color(0xFF132440)),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Text('Batal', style: TextStyle(color: Color(0xFF132440),
                                      fontSize: 12, fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: () => Navigator.pop(ctx, true),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEF5350),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Text('Keluar', style: TextStyle(color: Colors.white, fontSize: 12,
                                      fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                                ),
                              ),
                            ]),
                          ],
                        ),
                      ),
                    ),
                  );
                  if (confirmed == true) {
                    await AuthService().logout();
                    if (!mounted) return;
                    Navigator.popUntil(context, (route) => route.isFirst);
                  }
                },
                child: Icon(Icons.logout_outlined,
                    size: sx(25), color: Colors.white),
              ),
            ),
            Positioned(
              left: sx(13), top: sy(111),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Icon(Icons.arrow_back_ios,
                    size: sx(24), color: const Color(0xFF132440)),
              ),
            ),
            Positioned(
              left: sx(40), top: sy(111),
              child: Text('Paket',
                  style: TextStyle(
                    color: const Color(0xFF132440),
                    fontSize: sx(16),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  )),
            ),

            // ── Package list ──
            Positioned(
              left: 0, right: 0,
              top: sy(143), bottom: sy(874 - 807),
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF016178)))
                  : SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: sy(40)),
                        child: Column(
                          children: List.generate(_packages.length, (i) {
                            final pkg = _packages[i];
                            return Padding(
                              padding: EdgeInsets.only(
                                  top: i == 0 ? sy(8) : sy(12)),
                              child: GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailPaketPage(
                                      packageId: pkg.id,
                                      title: pkg.title,
                                      deadline: pkg.deadlineFormatted,
                                      price: pkg.priceFormatted,
                                      features: pkg.features,
                                    ),
                                  ),
                                ),
                                child: _PaketCard(
                                  sx: sx, sy: sy,
                                  title: pkg.title,
                                  deadline: pkg.deadlineFormatted,
                                  price: pkg.priceFormatted,
                                  features: pkg.features,
                                  onBeli: () async {
                                    final authService = AuthService();
                                    final user = await authService.getCurrentUser();
                                    if (user != null && user.beasiswaDiampu.isNotEmpty) {
                                      if (!mounted) return;
                                      showDialog(
                                        context: context,
                                        builder: (ctx) => Dialog(
                                          backgroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                          child: Padding(
                                            padding: const EdgeInsets.all(20),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(children: [
                                                  Container(
                                                    width: 32, height: 32,
                                                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFFF3E0)),
                                                    child: const Icon(Icons.warning_amber_rounded, size: 18, color: Color(0xFFF57C00)),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  const Expanded(child: Text('Tidak Dapat Membeli',
                                                      style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF132440)))),
                                                ]),
                                                const SizedBox(height: 12),
                                                const Text(
                                                  'Kamu tidak dapat membeli paket beasiswa lain saat sedang aktif mengampu beasiswa. Silakan selesaikan program beasiswa saat ini terlebih dahulu.',
                                                  style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Colors.black87),
                                                ),
                                                const SizedBox(height: 24),
                                                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                                                  GestureDetector(
                                                    onTap: () => Navigator.pop(ctx),
                                                    child: Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFF016178),
                                                        borderRadius: BorderRadius.circular(16),
                                                      ),
                                                      child: const Text('Mengerti', style: TextStyle(color: Colors.white,
                                                          fontSize: 12, fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                                                    ),
                                                  ),
                                                ]),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    if (!mounted) return;
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DetailPaketPage(
                                          packageId: pkg.id,
                                          title: pkg.title,
                                          deadline: pkg.deadlineFormatted,
                                          price: pkg.priceFormatted,
                                          features: pkg.features,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
            ),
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
  final List<String> features;
  final VoidCallback? onBeli;

  const _PaketCard({
    required this.sx,
    required this.sy,
    required this.title,
    required this.deadline,
    required this.price,
    required this.features,
    this.onBeli,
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
              onTap: onBeli,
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
