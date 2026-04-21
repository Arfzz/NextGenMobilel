import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import 'mentor_detail_tugas_page.dart';
import 'mentor_list_peserta_page.dart';

/// Isi Kelas (Class Detail) Page — Figma node 344:1174.
/// Shows class info, today's assignments/mentoring, and
/// a tabbed list filtered by Penugasan / Mentoring / Dokumen.
class MentorIsiKelasPage extends StatefulWidget {
  final String kelasName;

  const MentorIsiKelasPage({super.key, required this.kelasName});

  @override
  State<MentorIsiKelasPage> createState() => _MentorIsiKelasPageState();
}

class _MentorIsiKelasPageState extends State<MentorIsiKelasPage> {
  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);
  static const Color _darkTeal = Color(0xFF0B3D46);

  // Active filter index: 0=Penugasan, 1=Mentoring, 2=Dokumen
  int _activeFilter = 0;

  void _navigateToDetail(String title, String date) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MentorDetailTugasPage(
          taskTitle: title,
          taskDate: date,
        ),
      ),
    );
  }

  // ── Sample data ────────────────────────────────────
  static const List<Map<String, String>> _penugasanItems = [
    {'title': 'Berkas Administrasi', 'date': '13 November 2026'},
    {'title': 'Pengetahuan Ekonomi Syariah', 'date': '20 November 2026'},
    {'title': 'Berkas Administrasi', 'date': '13 November 2026'},
    {'title': 'Pengetahuan Ekonomi Syariah', 'date': '20 November 2026'},
  ];

  static const List<Map<String, String>> _mentoringItems = [
    {'title': 'Mentoring #1', 'date': '07 November 2026'},
    {'title': 'Mentoring #2', 'date': '20 November 2026'},
    {'title': 'Mentoring #3', 'date': '13 November 2026'},
  ];

  static const List<Map<String, String>> _dokumenItems = [
    {'title': 'Contoh Esai Eksyar 2024', 'date': 'Diunggah pada 13 Nov 2026'},
    {
      'title': 'Berkas BSI Scholarship Inspirasi...',
      'date': 'Diunggah pada 20 Nov 2026'
    },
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
                  // ═══ CLASS INFO CARD ═══
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MentorListPesertaPage(
                            kelasName: widget.kelasName,
                          ),
                        ),
                      );
                    },
                    child: _buildClassInfoCard(sx, sy),
                  ),
                  SizedBox(height: sy(16)),

                  // ═══ PENUGASAN HARI INI ═══
                  _sectionLabel(sx, 'Penugasan Hari Ini'),
                  SizedBox(height: sy(8)),
                  GestureDetector(
                    onTap: () => _navigateToDetail('Berkas Administrasi', '13 November 2026'),
                    child: _buildTodayCard(
                      sx, sy,
                      'Berkas Administrasi',
                      '13 November 2026',
                      Icons.assignment_outlined,
                      const Color(0xFF0284C7),
                      const Color(0xFFE0F2FE),
                    ),
                  ),
                  SizedBox(height: sy(16)),

                  // ═══ MENTORING HARI INI ═══
                  _sectionLabel(sx, 'Mentoring Hari Ini'),
                  SizedBox(height: sy(8)),
                  GestureDetector(
                    onTap: () => _navigateToDetail('Mentoring #2', '10 November 2026'),
                    child: _buildTodayCard(
                      sx, sy,
                      'Mentoring #2',
                      '10 November 2026',
                      Icons.people_outline_rounded,
                      const Color(0xFFD97706),
                      const Color(0xFFFEF3C7),
                    ),
                  ),
                  SizedBox(height: sy(20)),

                  // ═══ FILTER CHIPS ═══
                  _buildFilterChips(sx, sy),
                  SizedBox(height: sy(14)),

                  // ═══ FILTERED LIST ═══
                  _buildFilteredList(sx, sy),

                  SizedBox(height: sy(80)),
                ],
              ),
            ),
          ),

          // ── + FAB ──
          Positioned(
            right: sx(20),
            bottom: sy(874 - 770),
            child: Container(
              width: sx(48),
              height: sx(48),
              decoration: const BoxDecoration(
                color: _darkTeal,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Icon(Icons.add, size: sx(28), color: Colors.white),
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

  // ─── Class Info Card ──────────────────────────────────
  Widget _buildClassInfoCard(
      double Function(double) sx, double Function(double) sy) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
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
          // Icon
          Container(
            width: sx(32),
            height: sx(32),
            decoration: const BoxDecoration(
              color: Color(0xFFF0FCFF),
              shape: BoxShape.circle,
            ),
            child: Center(
              child:
                  Icon(Icons.school_outlined, size: sx(18), color: _teal),
            ),
          ),
          SizedBox(width: sx(10)),
          // Name + peserta count
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.kelasName,
                style: TextStyle(
                  color: _navy,
                  fontSize: sx(12),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '10 Peserta',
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

  // ─── Section Label ────────────────────────────────────
  Widget _sectionLabel(double Function(double) sx, String text) {
    return Text(
      text,
      style: TextStyle(
        color: _navy,
        fontSize: sx(12),
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w600,
      ),
    );
  }

  // ─── Today's Card (Penugasan/Mentoring Hari Ini) ──────
  Widget _buildTodayCard(
    double Function(double) sx,
    double Function(double) sy,
    String title,
    String date,
    IconData icon,
    Color iconColor,
    Color iconBg,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: sx(28),
            height: sx(28),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(sx(6)),
            ),
            child: Center(
              child: Icon(icon, size: sx(16), color: iconColor),
            ),
          ),
          SizedBox(width: sx(8)),
          // Title + date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: _teal,
                    fontSize: sx(10),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  date,
                  style: TextStyle(
                    color: const Color(0xFF94A3B8),
                    fontSize: sx(8),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          // Edit button
          _actionButton(sx, Icons.edit_outlined, const Color(0xFFD97706),
              const Color(0xFFFEF9C3)),
          SizedBox(width: sx(6)),
          // Delete button
          _actionButton(sx, Icons.delete_outline, const Color(0xFFEF4444),
              const Color(0xFFFEE2E2)),
        ],
      ),
    );
  }

  // ─── Action Button (Edit/Delete) ──────────────────────
  Widget _actionButton(
      double Function(double) sx, IconData icon, Color color, Color bg) {
    return Container(
      width: sx(26),
      height: sx(26),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(sx(6)),
      ),
      child: Center(
        child: Icon(icon, size: sx(14), color: color),
      ),
    );
  }

  // ─── Filter Chips ─────────────────────────────────────
  Widget _buildFilterChips(
      double Function(double) sx, double Function(double) sy) {
    final labels = ['Penugasan', 'Mentoring', 'Dokumen'];
    return Row(
      children: List.generate(labels.length, (i) {
        final isActive = _activeFilter == i;
        return Padding(
          padding: EdgeInsets.only(right: sx(8)),
          child: GestureDetector(
            onTap: () => setState(() => _activeFilter = i),
            child: Container(
              padding: EdgeInsets.symmetric(
                  horizontal: sx(14), vertical: sy(5)),
              decoration: BoxDecoration(
                color: isActive ? _darkTeal : Colors.transparent,
                borderRadius: BorderRadius.circular(sx(20)),
                border: Border.all(
                  color: isActive ? _darkTeal : _teal,
                  width: 1,
                ),
              ),
              child: Text(
                labels[i],
                style: TextStyle(
                  color: isActive ? Colors.white : _teal,
                  fontSize: sx(10),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  // ─── Filtered List ────────────────────────────────────
  Widget _buildFilteredList(
      double Function(double) sx, double Function(double) sy) {
    late List<Map<String, String>> items;
    late IconData icon;
    late Color iconColor;
    late Color iconBg;

    switch (_activeFilter) {
      case 0: // Penugasan
        items = _penugasanItems;
        icon = Icons.assignment_outlined;
        iconColor = const Color(0xFF0284C7);
        iconBg = const Color(0xFFE0F2FE);
        break;
      case 1: // Mentoring
        items = _mentoringItems;
        icon = Icons.people_outline_rounded;
        iconColor = const Color(0xFFD97706);
        iconBg = const Color(0xFFFEF3C7);
        break;
      case 2: // Dokumen
        items = _dokumenItems;
        icon = Icons.description_outlined;
        iconColor = const Color(0xFF16A34A);
        iconBg = const Color(0xFFDCFCE7);
        break;
    }

    return Column(
      children: items
          .map((item) => Padding(
                padding: EdgeInsets.only(bottom: sy(8)),
                child: GestureDetector(
                  onTap: () => _navigateToDetail(item['title']!, item['date']!),
                  child: _buildListCard(
                    sx, sy,
                    item['title']!,
                    item['date']!,
                    icon,
                    iconColor,
                    iconBg,
                  ),
                ),
              ))
          .toList(),
    );
  }

  // ─── List Card ────────────────────────────────────────
  Widget _buildListCard(
    double Function(double) sx,
    double Function(double) sy,
    String title,
    String date,
    IconData icon,
    Color iconColor,
    Color iconBg,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: sx(28),
            height: sx(28),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(sx(6)),
            ),
            child: Center(
              child: Icon(icon, size: sx(16), color: iconColor),
            ),
          ),
          SizedBox(width: sx(8)),
          // Title + date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: _teal,
                    fontSize: sx(10),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  date,
                  style: TextStyle(
                    color: const Color(0xFF94A3B8),
                    fontSize: sx(8),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          // Edit
          _actionButton(sx, Icons.edit_outlined, const Color(0xFFD97706),
              const Color(0xFFFEF9C3)),
          SizedBox(width: sx(6)),
          // Delete
          _actionButton(sx, Icons.delete_outline, const Color(0xFFEF4444),
              const Color(0xFFFEE2E2)),
        ],
      ),
    );
  }
}
