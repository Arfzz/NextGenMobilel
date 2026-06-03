import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/api_constants.dart';
import '../../core/services/payment_service.dart';
import '../payment/payment_page.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/services/auth_service.dart';

/// Detail page for a selected Paket — matches Figma node 479:1157.
/// Dynamically fetches package data from GET /student/packages/{id}.
class DetailPaketPage extends StatefulWidget {
  final String packageId;
  /// Fallback values used while API data is loading
  final String title;
  final String deadline;
  final String price;
  final List<String> features;

  const DetailPaketPage({
    super.key,
    this.packageId = '',
    required this.title,
    required this.deadline,
    required this.price,
    required this.features,
  });

  @override
  State<DetailPaketPage> createState() => _DetailPaketPageState();
}

class _DetailPaketPageState extends State<DetailPaketPage> {
  final _client = ApiClient();

  late String _title;
  late String _deadline;
  late String _price;
  late List<String> _features;
  List<String> _checkpoints   = [];
  List<String> _persyaratan  = [];
  String? _url;
  bool _isLoading    = false;
  bool _isBuying     = false;
  final _paymentService = PaymentService();

  @override
  void initState() {
    super.initState();
    // Pre-fill from passed-in constructor values
    _title    = widget.title;
    _deadline = widget.deadline;
    _price    = widget.price;
    _features = widget.features;
    if (widget.packageId.isNotEmpty) _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() => _isLoading = true);
    try {
      final String hostUrl = ApiConstants.baseUrl.replaceAll('/api/v1', '');
      final res = await _client.get('$hostUrl/api${ApiConstants.studentPackageDetail(widget.packageId)}');
      final data = res.data['data'] as Map<String, dynamic>;
      if (!mounted) return;

      // Format price helper
      String fmt(dynamic val) {
        if (val == null) return '';
        final n = (val as num).toInt();
        return 'Rp ${n.toString().replaceAllMapped(
              RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
              (m) => '${m[1]}.',
            )}';
      }

      // Format date helper
      String fmtDate(dynamic val) {
        if (val == null || val.toString().isEmpty) return '';
        try {
          final dt = DateTime.parse(val.toString());
          const months = ['', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
          return 'Ditutup ${dt.day.toString().padLeft(2, '0')} ${months[dt.month]} ${dt.year}';
        } catch (_) {
          return val.toString();
        }
      }

      setState(() {
        _title    = data['nama_beasiswa'] ?? data['title'] ?? _title;
        _deadline = fmtDate(data['deadline'] ?? data['deadline_date']);
        if (_deadline.isEmpty) _deadline = widget.deadline;
        
        _price    = fmt(data['harga'] ?? data['price']);
        if (_price.isEmpty) _price = _price; // fallback handled
        
        _features = List<String>.from(data['benefit'] ?? data['features'] ?? _features);
        _persyaratan = List<String>.from(data['persyaratan'] ?? []);
        _checkpoints = List<String>.from(data['fase_checkpoint'] ?? []);
        _url = data['url'];
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleBeli(BuildContext context) async {
    if (widget.packageId.isEmpty) return;
    setState(() => _isBuying = true);

    // Fetch user to check if they already have a scholarship
    final authService = AuthService();
    final user = await authService.getCurrentUser();
    
    if (user != null && user.beasiswaDiampu.isNotEmpty) {
      if (!mounted) return;
      setState(() => _isBuying = false);
      
      showDialog(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: EdgeInsets.all(20),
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

    final (order, errorMsg) = await _paymentService.createOrder(widget.packageId);

    if (!mounted) return;
    setState(() => _isBuying = false);

    if (order == null) {
      // Show a dialog for meaningful backend messages (e.g. 422 beasiswa guard)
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
                  const Expanded(child: Text('Pembelian Gagal',
                      style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF132440)))),
                ]),
                const SizedBox(height: 12),
                Text(
                  errorMsg ?? 'Gagal membuat transaksi. Silakan coba lagi.',
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Colors.black87),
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

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentPage(
          orderId:     order.orderId,
          redirectUrl: order.redirectUrl,
          packageName: order.packageName ?? _title,
          amount:      order.amount,
        ),
      ),
    );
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
              left: sx(325), top: sy(58),
              child: Icon(Icons.notifications_outlined,
                  size: sx(24), color: Colors.white),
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
                            (i + 1).toString(),
                            _checkpoints[i],
                            '', // Date empty since API doesn't provide dates for checkpoints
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
                        _isLoading ? '...' : _title,
                        style: TextStyle(
                          color: const Color(0xFF016178),
                          fontSize: sx(12),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: sy(2)),
                      Text(
                        _deadline,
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _isLoading ? '...' : _price,
                      style: TextStyle(
                        color: const Color(0xFF016178),
                        fontSize: sx(12),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: sy(12)),
            ..._features.map((feature) => Padding(
              padding: EdgeInsets.only(bottom: sy(6)),
              child: Row(
                children: [
                  Container(
                    width: sx(14), height: sx(14),
                    decoration: const ShapeDecoration(
                      color: Color(0xFF07DC00),
                      shape: OvalBorder(),
                    ),
                    child: Icon(Icons.check, size: sx(8.4), color: Colors.white),
                  ),
                  SizedBox(width: sx(10)),
                  Text(feature, style: TextStyle(
                    color: Colors.black, fontSize: sx(10),
                    fontFamily: 'Poppins', fontWeight: FontWeight.w400,
                  )),
                ],
              ),
            )),
            SizedBox(height: sy(4)),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: _isBuying ? null : () => _handleBeli(context),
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
                  child: _isBuying
                      ? SizedBox(
                          width: sx(16), height: sx(16),
                          child: const CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                      : Text(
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

  Widget _buildPersyaratanGrid(
      double Function(double) sx, double Function(double) sy) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _persyaratan
                  .map((item) => Padding(
                        padding: EdgeInsets.only(bottom: sy(8)),
                        child: _buildPersyaratanItem(sx, sy, item),
                      ))
                  .toList(),
            ),
          ),
          SizedBox(width: sx(16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _persyaratan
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
