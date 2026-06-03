import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import 'mentor_detail_peserta_page.dart';
import '../../core/services/mentor_service.dart';

/// Detail Tugas (Mentor) Page — Figma node 390:2189.
/// Shows task info + student submissions filtered by status:
///   Selesai / Belum Dikoreksi / Belum Selesai.
class MentorDetailTugasPage extends StatefulWidget {
  final String taskTitle;
  final String taskDate;
  final String taskId;

  const MentorDetailTugasPage({
    super.key,
    required this.taskTitle,
    required this.taskDate,
    this.taskId = '',
  });

  @override
  State<MentorDetailTugasPage> createState() => _MentorDetailTugasPageState();
}

class _MentorDetailTugasPageState extends State<MentorDetailTugasPage> {
  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);
  static const Color _darkTeal = Color(0xFF0B3D46);

  // Active filter: 0=Selesai, 1=Belum Dikoreksi, 2=Belum Selesai
  int _activeFilter = 0;

  // Data dari API
  List<Map<String, dynamic>> _allSubmissions = [];
  bool _isLoading = true;

  final _mentorService = MentorService();

  @override
  void initState() {
    super.initState();
    _fetchSubmissions();
  }

  Future<void> _fetchSubmissions() async {
    if (widget.taskId.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }
    final data = await _mentorService.getTaskSubmissions(widget.taskId);
    if (!mounted) return;
    setState(() {
      _allSubmissions = data;
      _isLoading = false;
    });
  }

  /// Filter submissions berdasarkan status aktif
  List<Map<String, dynamic>> get _filteredSubmissions {
    switch (_activeFilter) {
      case 0: // Selesai (graded)
        return _allSubmissions
            .where((s) => s['status'] == 'graded')
            .toList();
      case 1: // Belum Dikoreksi (submitted tapi belum graded)
        return _allSubmissions
            .where((s) => s['status'] == 'submitted')
            .toList();
      case 2: // Belum Selesai (pending)
        return _allSubmissions
            .where((s) => s['status'] == 'pending' || s['status'] == null)
            .toList();
      default:
        return _allSubmissions;
    }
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
            left: sx(325), top: sy(58),
            child: Icon(Icons.notifications_outlined,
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
                  // ═══ TASK INFO CARD ═══
                  _buildTaskInfoCard(sx, sy),
                  SizedBox(height: sy(16)),

                  // ═══ FILTER CHIPS ═══
                  _buildFilterChips(sx, sy),
                  SizedBox(height: sy(14)),

                  // ═══ STUDENT LIST ═══
                  _buildStudentList(sx, sy),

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

  // ─── Task Info Card ───────────────────────────────────
  Widget _buildTaskInfoCard(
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
          // Blue document icon
          Container(
            width: sx(32),
            height: sx(32),
            decoration: const BoxDecoration(
              color: Color(0xFFF0FCFF),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(Icons.assignment_outlined,
                  size: sx(18), color: _teal),
            ),
          ),
          SizedBox(width: sx(10)),
          // Title + date
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.taskTitle,
                style: TextStyle(
                  color: _teal,
                  fontSize: sx(12),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                widget.taskDate,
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

  // ─── Filter Chips ─────────────────────────────────────
  Widget _buildFilterChips(
      double Function(double) sx, double Function(double) sy) {
    final labels = ['Selesai', 'Belum Dikoreksi', 'Belum Selesai'];
    return Row(
      children: List.generate(labels.length, (i) {
        final isActive = _activeFilter == i;
        return Padding(
          padding: EdgeInsets.only(right: sx(8)),
          child: GestureDetector(
            onTap: () => setState(() => _activeFilter = i),
            child: Container(
              padding: EdgeInsets.symmetric(
                  horizontal: sx(12), vertical: sy(5)),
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

  // ─── Student List (based on active filter) ────────────
  Widget _buildStudentList(
      double Function(double) sx, double Function(double) sy) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF016178)),
      );
    }

    final students = _filteredSubmissions;

    if (students.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: sy(40)),
        child: Center(
          child: Text(
            'Tidak ada data',
            style: TextStyle(
              color: const Color(0xFF94A3B8),
              fontSize: sx(12),
              fontFamily: 'Poppins',
            ),
          ),
        ),
      );
    }

    return Column(
      children: students
          .map((s) => Padding(
                padding: EdgeInsets.only(bottom: sy(10)),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MentorDetailPesertaPage(
                          studentName: s['name']?.toString() ?? '',
                          university:  s['university']?.toString() ?? '-',
                          submissionId: s['id']?.toString() ?? '',
                          fileUrl: s['file_url']?.toString(),
                          existingFeedback: s['feedback']?.toString(),
                          existingScore: s['score'] as int?,
                          isCompleted: s['is_completed'] as bool? ?? false,
                        ),
                      ),
                    );
                  },
                  child: _buildStudentCard(
                    sx, sy,
                    s['name']?.toString() ?? '',
                    s['university']?.toString() ?? '',
                  ),
                ),
              ))
          .toList(),
    );
  }

  // ─── Student Card ─────────────────────────────────────
  Widget _buildStudentCard(
    double Function(double) sx,
    double Function(double) sy,
    String name,
    String university,
  ) {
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
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar photo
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

          // Name + university
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: _navy,
                    fontSize: sx(11),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  university,
                  style: TextStyle(
                    color: const Color(0xFF94A3B8),
                    fontSize: sx(9),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
