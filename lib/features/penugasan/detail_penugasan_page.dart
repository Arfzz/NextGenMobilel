import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';

class DetailPenugasanPage extends StatefulWidget {
  final String title;
  final String deadline;

  const DetailPenugasanPage({
    super.key,
    required this.title,
    required this.deadline,
  });

  @override
  State<DetailPenugasanPage> createState() => _DetailPenugasanPageState();
}

class _DetailPenugasanPageState extends State<DetailPenugasanPage> {
  bool isSubmitted = false;

  void _showSubmitDialog() {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(sx(16)),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(sx(20)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dialog Header
                  Row(
                    children: [
                      Container(
                        width: sx(32),
                        height: sx(32),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFF4F9FB),
                        ),
                        child: Icon(Icons.assignment_outlined,
                            size: sx(18), color: const Color(0xFF01A0C7)),
                      ),
                      SizedBox(width: sx(12)),
                      Text(
                        'Tambah Penugasan',
                        style: TextStyle(
                          color: const Color(0xFF016178),
                          fontSize: sx(14),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: sy(20)),

                  // Field Judul
                  _buildLabel(sx, 'Judul'),
                  SizedBox(height: sy(8)),
                  _buildTextField(sx, sy, 'Masukkan Judul'),
                  SizedBox(height: sy(16)),

                  // Field Deskripsi
                  _buildLabel(sx, 'Deskripsi'),
                  SizedBox(height: sy(8)),
                  _buildTextField(sx, sy, 'Masukkan Deskripsi...', maxLines: 4),
                  SizedBox(height: sy(16)),

                  // Field Deadline
                  _buildLabel(sx, 'Deadline'),
                  SizedBox(height: sy(8)),
                  _buildTextField(sx, sy, '07/04/2026',
                      suffixIcon: Icons.calendar_today_outlined),
                  SizedBox(height: sy(16)),

                  // Field File
                  _buildLabel(sx, 'File (opsional)'),
                  SizedBox(height: sy(8)),
                  _buildTextField(sx, sy, 'jpeg/jpg/png/pdf/docx, Max 10 MB',
                      suffixIcon: Icons.folder_open_outlined),
                  SizedBox(height: sy(24)),

                  // Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: sx(20), vertical: sy(8)),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                                color: const Color(0xFF132440), width: 1),
                            borderRadius: BorderRadius.circular(sx(16)),
                          ),
                          child: Text(
                            'Batal',
                            style: TextStyle(
                              color: const Color(0xFF132440),
                              fontSize: sx(12),
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: sx(12)),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context); // Close dialog
                          setState(() {
                            isSubmitted = true;
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: sx(20), vertical: sy(8)),
                          decoration: BoxDecoration(
                            color: const Color(0xFF016178),
                            borderRadius: BorderRadius.circular(sx(16)),
                          ),
                          child: Text(
                            'Simpan',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: sx(12),
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLabel(double Function(double) sx, String text) {
    return Text(
      text,
      style: TextStyle(
        color: Colors.black,
        fontSize: sx(12),
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildTextField(
      double Function(double) sx, double Function(double) sy, String hint,
      {int maxLines = 1, IconData? suffixIcon}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFF132440).withValues(alpha: 0.8), width: 1),
        borderRadius: BorderRadius.circular(sx(8)),
      ),
      child: TextField(
        maxLines: maxLines,
        style: TextStyle(
          fontSize: sx(12),
          fontFamily: 'Poppins',
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: const Color(0xFF01A0C7).withValues(alpha: 0.5),
            fontSize: sx(12),
            fontFamily: 'Poppins',
          ),
          border: InputBorder.none,
          contentPadding:
              EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(12)),
          suffixIcon: suffixIcon != null
              ? Icon(suffixIcon, size: sx(18), color: Colors.black)
              : null,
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
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // ── Gradient header bar (h:99) ──
            Positioned(
              left: 0,
              right: 0,
              top: 0,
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
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox(),
                ),
              ),
            ),

            // ── NEXTGEN logo (left:20, top:58) ──
            Positioned(
              left: sx(20),
              top: sy(58),
              child: Image.asset(
                'assets/images/logoBaru.png',
                width: sx(84),
                height: sy(28.33),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Text(
                  'NEXTGEN',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: sx(18),
                  ),
                ),
              ),
            ),

            // Header icons
            Positioned(
              left: sx(293),
              top: sy(58),
              child: Icon(Icons.notifications_outlined,
                  size: sx(24), color: Colors.white),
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
              child: Icon(Icons.logout_outlined,
                  size: sx(25), color: Colors.white),
            ),

            // ── Scrollable content area ──
            Positioned(
              left: 0,
              right: 0,
              top: sy(99),
              bottom: sy(0), // No bottom nav bar area if we use AppBottomNavBar below
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.only(bottom: sy(120)), // Space for navbar
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: sy(12)),

                      // ── Back + "Kelas" ──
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
                              'Kelas',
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

                      // Title Box
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: sx(20)),
                        child: Container(
                          padding: EdgeInsets.all(sx(12)),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                                color: const Color(0xFFE5E5E5), width: 1),
                            borderRadius: BorderRadius.circular(sx(8)),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0C000000),
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: sx(32),
                                height: sx(32),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFFF4F9FB),
                                ),
                                child: Icon(Icons.assignment_outlined,
                                    size: sx(18),
                                    color: const Color(0xFF01A0C7)),
                              ),
                              SizedBox(width: sx(12)),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.title,
                                      style: TextStyle(
                                        color: const Color(0xFF016178),
                                        fontSize: sx(12),
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      widget.deadline,
                                      style: TextStyle(
                                        color: Colors.black.withValues(alpha: 0.35),
                                        fontSize: sx(10),
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: sy(24)),

                      // Deskripsi Tugas
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: sx(20)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Deskripsi Tugas',
                              style: TextStyle(
                                color: Colors.black.withValues(alpha: 0.6),
                                fontSize: sx(12),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: sy(8)),
                            Text(
                              'Buat esai diri Anda sendiri sebanyak maksimal 5 halaman dengan detail. Tidak boleh menggunakan tools bantuan lainnya seperti ChatGPT dan sejenisnya. Coba buat sendiri!',
                              style: TextStyle(
                                color: const Color(0xFF132440),
                                fontSize: sx(12),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w400,
                                height: 1.5,
                              ),
                            ),
                            SizedBox(height: sy(16)),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: sx(16), vertical: sy(12)),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                    color: const Color(0xFFE5E5E5), width: 1),
                                borderRadius: BorderRadius.circular(sx(8)),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x0C000000),
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  )
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: sx(28),
                                    height: sx(28),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFFF4F9FB),
                                    ),
                                    child: Icon(Icons.description_outlined,
                                        size: sx(16),
                                        color: const Color(0xFF01A0C7)),
                                  ),
                                  SizedBox(width: sx(12)),
                                  Expanded(
                                    child: Text(
                                      'contohEsaiDiri.pdf',
                                      style: TextStyle(
                                        color: const Color(0xFF016178),
                                        fontSize: sx(12),
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Icon(Icons.download_rounded,
                                      size: sx(20),
                                      color: Colors.black.withValues(alpha: 0.5)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: sy(24)),

                      // Tambah Jawaban Button OR Submitted Container
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: sx(20)),
                        child: !isSubmitted
                            ? GestureDetector(
                                onTap: _showSubmitDialog,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: sx(24), vertical: sy(10)),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF016178),
                                    borderRadius: BorderRadius.circular(sx(16)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Tambah Jawaban',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: sx(12),
                                          fontFamily: 'Poppins',
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : Container(
                                padding: EdgeInsets.all(sx(16)),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                      color: const Color(0xFFE5E5E5), width: 1),
                                  borderRadius: BorderRadius.circular(sx(8)),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x0C000000),
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    )
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    _buildResultRow(
                                        sx, sy, 'File', 'Tugas berkas administrasi.pdf'),
                                    Divider(height: sy(16), color: const Color(0xFFE5E5E5)),
                                    _buildResultRow(sx, sy, 'Teks', '-'),
                                    Divider(height: sy(16), color: const Color(0xFFE5E5E5)),
                                    _buildResultRow(sx, sy, 'Waktu',
                                        '12/07/2025, 12:34 WIB (Tepat Waktu)'),
                                    Divider(height: sy(16), color: const Color(0xFFE5E5E5)),
                                    _buildResultRow(
                                        sx, sy, 'Status', 'Belum dikoreksi'),
                                  ],
                                ),
                              ),
                      ),

                      SizedBox(height: sy(24)),
                    ],
                  ),
                ),
              ),
            ),

            // ── NAVBAR ──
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

  Widget _buildResultRow(
      double Function(double) sx, double Function(double) sy, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: sx(80),
          child: Text(
            label,
            style: TextStyle(
              color: const Color(0xFF016178),
              fontSize: sx(12),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(width: sx(12)),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: const Color(0xFF132440),
              fontSize: sx(12),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
