import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';

/// Detail Peserta (Mentor) Page — Figma node 390:2735.
/// Shows student info, uploaded file, and a review/feedback section.
/// Accessed by tapping a student card on the Detail Tugas page.
class MentorDetailPesertaPage extends StatefulWidget {
  final String studentName;
  final String university;

  const MentorDetailPesertaPage({
    super.key,
    required this.studentName,
    required this.university,
  });

  @override
  State<MentorDetailPesertaPage> createState() =>
      _MentorDetailPesertaPageState();
}

class _MentorDetailPesertaPageState extends State<MentorDetailPesertaPage> {
  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);

  final TextEditingController _ulasanController = TextEditingController();

  @override
  void dispose() {
    _ulasanController.dispose();
    super.dispose();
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
                  // ═══ STUDENT INFO CARD ═══
                  _buildStudentInfoCard(sx, sy),
                  SizedBox(height: sy(18)),

                  // ═══ FILE DIUNGGAH ═══
                  Text(
                    'File diunggah',
                    style: TextStyle(
                      color: const Color(0xFF94A3B8),
                      fontSize: sx(11),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: sy(8)),
                  _buildFileCard(sx, sy),
                  SizedBox(height: sy(18)),

                  // ═══ ULASAN ═══
                  Text(
                    'Ulasan',
                    style: TextStyle(
                      color: const Color(0xFF94A3B8),
                      fontSize: sx(11),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: sy(8)),
                  _buildUlasanField(sx, sy),
                  SizedBox(height: sy(12)),

                  // ═══ SIMPAN BUTTON ═══
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {
                        // Show snackbar on save
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Ulasan berhasil disimpan!'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: sx(24),
                          vertical: sy(8),
                        ),
                        decoration: BoxDecoration(
                          color: _teal,
                          borderRadius: BorderRadius.circular(sx(20)),
                        ),
                        child: Text(
                          'Simpan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: sx(11),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),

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

  // ─── Student Info Card ────────────────────────────────
  Widget _buildStudentInfoCard(
      double Function(double) sx, double Function(double) sy) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(12)),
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
          // Avatar
          Container(
            width: sx(40),
            height: sx(40),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: AssetImage('assets/images/avatar_profile.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: sx(10)),
          // Name + University
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.studentName,
                style: TextStyle(
                  color: _navy,
                  fontSize: sx(12),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                widget.university,
                style: TextStyle(
                  color: const Color(0xFF94A3B8),
                  fontSize: sx(9),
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

  // ─── File Card ────────────────────────────────────────
  Widget _buildFileCard(
      double Function(double) sx, double Function(double) sy) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(8)),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // File icon
          Container(
            width: sx(28),
            height: sx(28),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(sx(6)),
            ),
            child: Center(
              child: Icon(Icons.description_outlined,
                  size: sx(16), color: const Color(0xFF0284C7)),
            ),
          ),
          SizedBox(width: sx(8)),
          // File name
          Expanded(
            child: Text(
              'Tugas Berkas Administrasi.pdf',
              style: TextStyle(
                color: _teal,
                fontSize: sx(10),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: sx(8)),
          // Download icon
          Icon(Icons.download_outlined,
              size: sx(20), color: const Color(0xFF94A3B8)),
        ],
      ),
    );
  }

  // ─── Ulasan Field ─────────────────────────────────────
  Widget _buildUlasanField(
      double Function(double) sx, double Function(double) sy) {
    return Container(
      width: double.infinity,
      height: sy(120),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(8)),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: TextField(
        controller: _ulasanController,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        style: TextStyle(
          color: _navy,
          fontSize: sx(10),
          fontFamily: 'Poppins',
        ),
        decoration: InputDecoration(
          hintText: 'Masukkan ulasan Anda...',
          hintStyle: TextStyle(
            color: Colors.black.withValues(alpha: 0.25),
            fontSize: sx(10),
            fontFamily: 'Poppins',
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: sx(12),
            vertical: sy(10),
          ),
        ),
      ),
    );
  }
}
