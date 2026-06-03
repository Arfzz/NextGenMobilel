import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../widgets/app_bottom_nav_bar.dart';
import 'peserta_detail_page.dart';
import '../../core/services/mentor_service.dart';

/// List Peserta Page — shows all students in a specific kelas.
/// Navigated to from MentorIsiKelasPage when mentor taps the class info card.
class MentorListPesertaPage extends StatefulWidget {
  final String kelasName;
  final String classId;

  const MentorListPesertaPage({
    super.key,
    required this.kelasName,
    this.classId = '',
  });

  @override
  State<MentorListPesertaPage> createState() => _MentorListPesertaPageState();
}

class _MentorListPesertaPageState extends State<MentorListPesertaPage> {
  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);

  final _mentorService = MentorService();
  List<Map<String, dynamic>> _pesertaList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.classId.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }
    final list = await _mentorService.getClassStudents(widget.classId);
    if (!mounted) return;
    setState(() {
      _pesertaList = list;
      _isLoading = false;
    });
  }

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
          // ── Gradient header ──
          Positioned(
            left: 0, right: 0, top: 0, height: sy(99),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.00, 0.37),
                  end: Alignment(1.00, 0.63),
                  colors: [_navy, _teal],
                ),
              ),
              child: Image.asset('assets/images/backgroundBaru.png',
                  fit: BoxFit.cover, alignment: Alignment.topCenter),
            ),
          ),

          // ── White area ──
          Positioned(
            left: 0, right: 0, top: sy(99), bottom: 0,
            child: Container(color: const Color(0xFFFDFDFD)),
          ),

          // ── Logo ──
          Positioned(
            left: sx(20), top: sy(55),
            child: Image.asset('assets/images/logoBaru.png',
                width: sx(84), height: sy(28.33), fit: BoxFit.contain),
          ),

          // ── Header icons ──
          Positioned(
            left: sx(325), top: sy(58),
            child: Icon(Icons.notifications_outlined,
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
                Text('Peserta',
                    style: TextStyle(
                      color: _navy,
                      fontSize: sx(16),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    )),
              ],
            ),
          ),

          // ── Peserta list ──
          Positioned(
            left: sx(20), right: sx(20),
            top: sy(151), bottom: sy(874 - 807),
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF016178)))
                : _pesertaList.isEmpty
                    ? Center(
                        child: Text('Belum ada peserta',
                            style: TextStyle(
                              color: const Color(0xFF94A3B8),
                              fontSize: sx(12),
                              fontFamily: 'Poppins',
                            )))
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.only(bottom: sy(30)),
                        itemCount: _pesertaList.length,
                        separatorBuilder: (_, __) => SizedBox(height: sy(10)),
                        itemBuilder: (context, index) {
                          final p = _pesertaList[index];
                          final name = p['name']?.toString() ?? '';
                          final univ = p['university']?.toString() ?? '';
                          final progress = p['progress'] as int? ?? 0;
                          final studentId = p['student_id']?.toString() ?? '';
                          return GestureDetector(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PesertaDetailPage(
                                    name: name,
                                    paket: widget.kelasName,
                                    progress: progress,
                                    studentId: studentId,
                                  ),
                                ),
                              );
                              if (mounted) _load();
                            },
                            child: _buildPesertaCard(
                                sx, sy, name, univ, progress, p['profile_picture']?.toString()),
                          );
                        },
                      ),
          ),

          // ── Bottom navbar ──
          AppBottomNavBar(
            activeItem: NavItem.assignment,
            onItemTap: (item) {
              if (item != NavItem.assignment) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPesertaCard(
    double Function(double) sx,
    double Function(double) sy,
    String name,
    String university,
    int progress,
    String? profilePictureUrl,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(8)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 1)),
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
              color: Color(0xFFEAF2FF),
            ),
            clipBehavior: Clip.antiAlias,
            child: (profilePictureUrl != null && profilePictureUrl.isNotEmpty)
                ? Image.network(
                    profilePictureUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Image.asset('assets/images/avatar_profile.png', fit: BoxFit.cover),
                  )
                : Image.asset('assets/images/avatar_profile.png', fit: BoxFit.cover),
          ),
          SizedBox(width: sx(10)),

          // Name + university
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: TextStyle(
                      color: _navy,
                      fontSize: sx(11),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis),
                Text(university,
                    style: TextStyle(
                      color: Colors.black.withValues(alpha: 0.45),
                      fontSize: sx(9),
                      fontFamily: 'Poppins',
                    ),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),

          SizedBox(width: sx(8)),

          // Progress arc
          SizedBox(
            width: sx(36),
            height: sx(36),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _ArcPainter(progress / 100, _teal),
                ),
                Center(
                  child: Text('$progress%',
                      style: TextStyle(
                        color: _navy,
                        fontSize: sx(8),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      )),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double fraction;
  final Color color;
  const _ArcPainter(this.fraction, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final fg = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final rect = Rect.fromLTWH(3, 3, size.width - 6, size.height - 6);
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi, false, bg);
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * fraction, false, fg);
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.fraction != fraction;
}
