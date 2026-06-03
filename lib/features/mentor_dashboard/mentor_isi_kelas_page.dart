import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:file_picker/file_picker.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import 'mentor_detail_tugas_page.dart';
import 'mentor_list_peserta_page.dart';
import '../../core/models/class_models.dart';
import '../../core/services/mentor_service.dart';

/// Isi Kelas (Class Detail) Page — Figma node 344:1174.
/// Shows class info, today's assignments/mentoring, and
/// a tabbed list filtered by Penugasan / Mentoring / Dokumen.
class MentorIsiKelasPage extends StatefulWidget {
  final String kelasName;
  final String classId;

  const MentorIsiKelasPage({
    super.key,
    required this.kelasName,
    this.classId = '',
  });

  @override
  State<MentorIsiKelasPage> createState() => _MentorIsiKelasPageState();
}

class _MentorIsiKelasPageState extends State<MentorIsiKelasPage> {
  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);
  static const Color _darkTeal = Color(0xFF0B3D46);

  int _activeFilter = 0;

  final _mentorService = MentorService();
  List<TaskModel> _penugasanItems             = [];
  List<MentoringSessionModel> _mentoringItems = [];
  List<DocumentModel> _dokumenItems           = [];
  bool _isLoading = true;
  int _pesertaCount = 0;

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  Future<void> _loadContent() async {
    if (widget.classId.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }
    final data = await _mentorService.getClassContent(widget.classId);
    // Fetch actual student count matching this class's beasiswa
    final studentList = await _mentorService.getClassStudents(widget.classId);
    if (!mounted) return;
    setState(() {
      _pesertaCount = studentList.length;
      _penugasanItems = (data?['tasks'] as List? ?? [])
          .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
          .toList();
      _mentoringItems = (data?['mentoring_sessions'] as List? ?? [])
          .map((e) => MentoringSessionModel.fromJson(e as Map<String, dynamic>))
          .toList();
      _dokumenItems = (data?['documents'] as List? ?? [])
          .map((e) => DocumentModel.fromJson(e as Map<String, dynamic>))
          .toList();
      _isLoading = false;
    });
  }

  void _navigateToDetail(String title, String date, {String taskId = ''}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MentorDetailTugasPage(
          taskTitle: title,
          taskDate: date,
          taskId: taskId,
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
                  // ═══ CLASS INFO CARD ═══
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MentorListPesertaPage(
                            kelasName: widget.kelasName,
                            classId: widget.classId,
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
                  if (_penugasanItems.isNotEmpty)
                    GestureDetector(
                      onTap: () => _navigateToDetail(
                        _penugasanItems.first.title,
                        _penugasanItems.first.formattedDeadline,
                        taskId: _penugasanItems.first.id,
                      ),
                      child: _buildTodayCard(
                        sx, sy,
                        _penugasanItems.first.title,
                        _penugasanItems.first.formattedDeadline,
                        Icons.assignment_outlined,
                        const Color(0xFF0284C7),
                        const Color(0xFFE0F2FE),
                      ),
                    )
                  else
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: sy(8)),
                      child: Text('Belum ada penugasan hari ini.', style: TextStyle(color: const Color(0xFF94A3B8), fontSize: sx(12), fontFamily: 'Poppins')),
                    ),
                  SizedBox(height: sy(16)),

                  // ═══ MENTORING HARI INI ═══
                  _sectionLabel(sx, 'Mentoring Hari Ini'),
                  SizedBox(height: sy(8)),
                  if (_mentoringItems.isNotEmpty)
                    GestureDetector(
                      onTap: () => _navigateToDetail(
                        _mentoringItems.first.title,
                        _mentoringItems.first.formattedDate,
                      ),
                      child: _buildTodayCard(
                        sx, sy,
                        _mentoringItems.first.title,
                        _mentoringItems.first.formattedDate,
                        Icons.people_outline_rounded,
                        const Color(0xFFD97706),
                        const Color(0xFFFEF3C7),
                      ),
                    )
                  else
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: sy(8)),
                      child: Text('Belum ada jadwal mentoring hari ini.', style: TextStyle(color: const Color(0xFF94A3B8), fontSize: sx(12), fontFamily: 'Poppins')),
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
            child: GestureDetector(
              onTap: () => _showCreateModal(sx, sy),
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
                '$_pesertaCount Peserta',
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

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF016178)),
      );
    }

    // Build generic item list from typed models
    List<({String id, String title, String date})> items = [];
    IconData icon;
    Color iconColor;
    Color iconBg;

    switch (_activeFilter) {
      case 0: // Penugasan
        items = _penugasanItems
            .map((t) => (id: t.id, title: t.title, date: t.formattedDeadline))
            .toList();
        icon      = Icons.assignment_outlined;
        iconColor = const Color(0xFF0284C7);
        iconBg    = const Color(0xFFE0F2FE);
        break;
      case 1: // Mentoring
        items = _mentoringItems
            .map((m) => (id: m.id, title: m.title, date: m.formattedDate))
            .toList();
        icon      = Icons.people_outline_rounded;
        iconColor = const Color(0xFFD97706);
        iconBg    = const Color(0xFFFEF3C7);
        break;
      case 2: // Dokumen
        items = _dokumenItems
            .map((d) => (id: d.id, title: d.title, date: d.formattedUploadDate))
            .toList();
        icon      = Icons.description_outlined;
        iconColor = const Color(0xFF16A34A);
        iconBg    = const Color(0xFFDCFCE7);
        break;
      default:
        icon = Icons.assignment_outlined;
        iconColor = const Color(0xFF0284C7);
        iconBg    = const Color(0xFFE0F2FE);
    }

    if (items.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: sy(12)),
        child: Center(
          child: Text(
            'Belum ada data',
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
      children: [
        if (_activeFilter == 0)
          // Tasks: pass description for edit pre-fill
          ..._penugasanItems.map((task) => Padding(
                padding: EdgeInsets.only(bottom: sy(8)),
                child: GestureDetector(
                  onTap: () => _navigateToDetail(task.title, task.formattedDeadline, taskId: task.id),
                  child: _buildListCard(
                    sx, sy, task.title, task.formattedDeadline, icon, iconColor, iconBg,
                    onEdit: () => _showEditModal(sx, sy, task.id, task.title, task.deadlineDate, desc: task.description),
                    onDelete: () => _confirmDelete(task.id, task.title),
                  ),
                ),
              ))
        else if (_activeFilter == 1)
          // Mentoring: pass link for edit pre-fill
          ..._mentoringItems.map((m) => Padding(
                padding: EdgeInsets.only(bottom: sy(8)),
                child: GestureDetector(
                  onTap: () => _navigateToDetail(m.title, m.formattedDate),
                  child: _buildListCard(
                    sx, sy, m.title, m.formattedDate, icon, iconColor, iconBg,
                    onEdit: () => _showEditModal(sx, sy, m.id, m.title, m.sessionDate, link: m.link ?? ''),
                    onDelete: () => _confirmDelete(m.id, m.title),
                  ),
                ),
              ))
        else
          // Documents: title & date only
          ..._dokumenItems.map((d) => Padding(
                padding: EdgeInsets.only(bottom: sy(8)),
                child: GestureDetector(
                  onTap: () {},
                  child: _buildListCard(
                    sx, sy, d.title, d.formattedUploadDate, icon, iconColor, iconBg,
                    onEdit: () => _showEditModal(sx, sy, d.id, d.title, ''),
                    onDelete: () => _confirmDelete(d.id, d.title),
                  ),
                ),
              )),
      ],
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
    Color iconBg, {
    VoidCallback? onEdit,
    VoidCallback? onDelete,
  }) {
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
          GestureDetector(
            onTap: onEdit,
            child: _actionButton(sx, Icons.edit_outlined, const Color(0xFFD97706),
                const Color(0xFFFEF9C3)),
          ),
          SizedBox(width: sx(6)),
          // Delete
          GestureDetector(
            onTap: onDelete,
            child: _actionButton(sx, Icons.delete_outline,
                const Color(0xFFEF4444), const Color(0xFFFEE2E2)),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  // CRUD MODAL METHODS
  // ═══════════════════════════════════════════════════════

  void _showCreateModal(double Function(double) sx, double Function(double) sy) {
    switch (_activeFilter) {
      case 0: _showTaskModal(sx, sy); break;
      case 1: _showMentoringModal(sx, sy); break;
      case 2: _showDocumentModal(sx, sy); break;
    }
  }

  void _showEditModal(double Function(double) sx, double Function(double) sy,
      String id, String title, String date, {String desc = '', String link = ''}) {
    switch (_activeFilter) {
      case 0: _showTaskModal(sx, sy, editId: id, editTitle: title, editDate: date, editDesc: desc); break;
      case 1: _showMentoringModal(sx, sy, editId: id, editTitle: title, editDate: date, editLink: link); break;
      case 2: _showDocumentEditModal(sx, sy, id, title); break;
    }
  }

  Future<void> _confirmDelete(String id, String title) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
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
                  child: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFEF5350)),
                ),
                const SizedBox(width: 12),
                const Expanded(child: Text('Hapus Data',
                    style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF016178)))),
              ]),
              const SizedBox(height: 12),
              Text(
                'Yakin ingin menghapus "$title"?',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Colors.black87),
              ),
              const SizedBox(height: 24),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context, false),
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
                  onTap: () => Navigator.pop(context, true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF5350),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text('Hapus', style: TextStyle(color: Colors.white, fontSize: 12,
                        fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
    if (ok != true) return;
    bool success;
    switch (_activeFilter) {
      case 0: success = await _mentorService.deleteTask(id); break;
      case 1: success = await _mentorService.deleteMentoring(id); break;
      case 2: success = await _mentorService.deleteDocument(id); break;
      default: success = false;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'Berhasil dihapus' : 'Gagal menghapus')),
    );
    if (success) _loadContent();
  }

  void _showTaskModal(double Function(double) sx, double Function(double) sy,
      {String? editId, String? editTitle, String? editDesc, String? editDate}) {
    final titleCtrl = TextEditingController(text: editTitle ?? '');
    final descCtrl  = TextEditingController(text: editDesc ?? '');
    final dateCtrl  = TextEditingController(text: editDate ?? '');
    final isEdit = editId != null;
    PlatformFile? pickedFile;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDlgState) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(sx(16))),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(sx(20)),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(isEdit ? 'Edit Penugasan' : 'Tambah Penugasan',
                    style: TextStyle(color: _teal, fontSize: sx(14), fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                SizedBox(height: sy(12)),
                _modalField(sx, sy, titleCtrl, 'Judul Tugas'),
                SizedBox(height: sy(8)),
                _modalField(sx, sy, descCtrl, 'Deskripsi'),
                SizedBox(height: sy(8)),
                _datePickerField(ctx, sx, sy, dateCtrl, 'Deadline (YYYY-MM-DD)'),
                SizedBox(height: sy(8)),
                // ── File attachment (optional) ──
                Text('File Pendukung (opsional)',
                    style: TextStyle(color: _navy, fontSize: sx(10), fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
                SizedBox(height: sy(4)),
                GestureDetector(
                  onTap: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
                      withData: kIsWeb,
                    );
                    if (result != null && result.files.isNotEmpty) {
                      setDlgState(() => pickedFile = result.files.first);
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(sx(8)),
                    ),
                    child: Row(children: [
                      Icon(Icons.attach_file, size: sx(16), color: _teal),
                      SizedBox(width: sx(8)),
                      Expanded(child: Text(
                        pickedFile?.name ?? 'Pilih file pendukung...',
                        style: TextStyle(
                          color: pickedFile != null ? _navy : const Color(0xFF94A3B8),
                          fontSize: sx(11), fontFamily: 'Poppins'),
                        overflow: TextOverflow.ellipsis)),
                    ]),
                  ),
                ),
                SizedBox(height: sy(16)),
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  TextButton(onPressed: () => Navigator.pop(ctx),
                      child: Text('Batal', style: TextStyle(color: const Color(0xFF94A3B8), fontSize: sx(12), fontFamily: 'Poppins'))),
                  SizedBox(width: sx(8)),
                  GestureDetector(
                    onTap: () async {
                      Navigator.pop(ctx);
                      final ok = isEdit
                          ? await _mentorService.updateTask(editId, {
                              'title': titleCtrl.text,
                              'description': descCtrl.text,
                              'deadline_date': dateCtrl.text,
                            })
                          : await _mentorService.createTask(
                              widget.classId,
                              title: titleCtrl.text,
                              description: descCtrl.text,
                              deadlineDate: dateCtrl.text,
                              attachmentFile: pickedFile,
                            );
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Berhasil!' : 'Gagal')));
                      if (ok) _loadContent();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: sx(16), vertical: sy(8)),
                      decoration: BoxDecoration(color: _darkTeal, borderRadius: BorderRadius.circular(sx(8))),
                      child: Text(isEdit ? 'Simpan' : 'Tambah',
                          style: TextStyle(color: Colors.white, fontSize: sx(12), fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                    ),
                  ),
                ]),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  void _showMentoringModal(double Function(double) sx, double Function(double) sy,
      {String? editId, String? editTitle, String? editDate, String? editLink}) {
    final titleCtrl = TextEditingController(text: editTitle ?? '');
    final dateCtrl  = TextEditingController(text: editDate ?? '');
    final linkCtrl  = TextEditingController(text: editLink ?? '');
    final isEdit = editId != null;
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(sx(16))),
        child: Padding(
          padding: EdgeInsets.all(sx(20)),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(isEdit ? 'Edit Mentoring' : 'Tambah Mentoring',
                style: TextStyle(color: _teal, fontSize: sx(14), fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
            SizedBox(height: sy(12)),
            _modalField(sx, sy, titleCtrl, 'Judul Sesi'),
            SizedBox(height: sy(8)),
            _datePickerField(context, sx, sy, dateCtrl, 'Tanggal (YYYY-MM-DD)'),
            SizedBox(height: sy(8)),
            _modalField(sx, sy, linkCtrl, 'Link Meeting (opsional)'),
            SizedBox(height: sy(16)),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(onPressed: () => Navigator.pop(context),
                  child: Text('Batal', style: TextStyle(color: const Color(0xFF94A3B8), fontSize: sx(12), fontFamily: 'Poppins'))),
              SizedBox(width: sx(8)),
              GestureDetector(
                onTap: () async {
                  Navigator.pop(context);
                  final data = {'title': titleCtrl.text, 'session_date': dateCtrl.text, 'link': linkCtrl.text};
                  final ok = isEdit
                      ? await _mentorService.updateMentoring(editId, data)
                      : await _mentorService.createMentoring(widget.classId, data);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Berhasil!' : 'Gagal')));
                  if (ok) _loadContent();
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: sx(16), vertical: sy(8)),
                  decoration: BoxDecoration(color: _darkTeal, borderRadius: BorderRadius.circular(sx(8))),
                  child: Text(isEdit ? 'Simpan' : 'Tambah',
                      style: TextStyle(color: Colors.white, fontSize: sx(12), fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  void _showDocumentModal(double Function(double) sx, double Function(double) sy) {
    final titleCtrl = TextEditingController();
    PlatformFile? pickedFile;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(sx(16))),
          child: Padding(
            padding: EdgeInsets.all(sx(20)),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Upload Dokumen',
                  style: TextStyle(color: _teal, fontSize: sx(14), fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
              SizedBox(height: sy(12)),
              _modalField(sx, sy, titleCtrl, 'Judul Dokumen'),
              SizedBox(height: sy(8)),
              GestureDetector(
                onTap: () async {
                  final result = await FilePicker.platform.pickFiles();
                  if (result != null && result.files.isNotEmpty) {
                    setDialogState(() => pickedFile = result.files.first);
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(sx(8)),
                  ),
                  child: Row(children: [
                    Icon(Icons.attach_file, size: sx(16), color: _teal),
                    SizedBox(width: sx(8)),
                    Expanded(child: Text(pickedFile?.name ?? 'Pilih file...',
                        style: TextStyle(
                          color: pickedFile != null ? _navy : const Color(0xFF94A3B8),
                          fontSize: sx(11), fontFamily: 'Poppins'),
                        overflow: TextOverflow.ellipsis)),
                  ]),
                ),
              ),
              SizedBox(height: sy(16)),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                TextButton(onPressed: () => Navigator.pop(ctx),
                    child: Text('Batal', style: TextStyle(color: const Color(0xFF94A3B8), fontSize: sx(12), fontFamily: 'Poppins'))),
                SizedBox(width: sx(8)),
                GestureDetector(
                  onTap: () async {
                    if (pickedFile == null || titleCtrl.text.isEmpty) return;
                    Navigator.pop(ctx);
                    final ok = await _mentorService.uploadDocument(
                      widget.classId, titleCtrl.text,
                      bytes: pickedFile!.bytes, filename: pickedFile!.name, filePath: kIsWeb ? null : pickedFile!.path,
                    );
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(ok ? 'Dokumen berhasil diupload' : 'Gagal upload')));
                    if (ok) _loadContent();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: sx(16), vertical: sy(8)),
                    decoration: BoxDecoration(color: _darkTeal, borderRadius: BorderRadius.circular(sx(8))),
                    child: Text('Upload',
                        style: TextStyle(color: Colors.white, fontSize: sx(12), fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _modalField(double Function(double) sx, double Function(double) sy,
      TextEditingController ctrl, String hint) {
    return TextField(
      controller: ctrl,
      style: TextStyle(color: _navy, fontSize: sx(11), fontFamily: 'Poppins'),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: const Color(0xFF94A3B8), fontSize: sx(11), fontFamily: 'Poppins'),
        contentPadding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(sx(8)),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(sx(8)),
          borderSide: const BorderSide(color: Color(0xFF016178), width: 1.5),
        ),
      ),
    );
  }

  Widget _datePickerField(BuildContext ctx, double Function(double) sx, double Function(double) sy,
      TextEditingController ctrl, String hint) {
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: ctx,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: Color(0xFF016178),
                  onPrimary: Colors.white,
                  onSurface: Color(0xFF132440),
                ),
              ),
              child: child!,
            );
          },
        );
        if (date != null) {
          ctrl.text = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
        }
      },
      child: AbsorbPointer(
        child: _modalField(sx, sy, ctrl, hint),
      ),
    );
  }

  /// Edit dokumen — hanya mengubah judul (file tidak perlu di-upload ulang).
  void _showDocumentEditModal(double Function(double) sx, double Function(double) sy,
      String docId, String currentTitle) {
    final titleCtrl = TextEditingController(text: currentTitle);
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(sx(16))),
        child: Padding(
          padding: EdgeInsets.all(sx(20)),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Edit Judul Dokumen',
                style: TextStyle(color: _teal, fontSize: sx(14), fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
            SizedBox(height: sy(12)),
            _modalField(sx, sy, titleCtrl, 'Judul Dokumen'),
            SizedBox(height: sy(16)),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(onPressed: () => Navigator.pop(context),
                  child: Text('Batal', style: TextStyle(color: const Color(0xFF94A3B8), fontSize: sx(12), fontFamily: 'Poppins'))),
              SizedBox(width: sx(8)),
              GestureDetector(
                onTap: () async {
                  if (titleCtrl.text.trim().isEmpty) return;
                  Navigator.pop(context);
                  final ok = await _mentorService.updateDocument(docId, titleCtrl.text.trim());
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(ok ? 'Judul dokumen diperbarui' : 'Gagal memperbarui')));
                  if (ok) _loadContent();
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: sx(16), vertical: sy(8)),
                  decoration: BoxDecoration(color: _darkTeal, borderRadius: BorderRadius.circular(sx(8))),
                  child: Text('Simpan',
                      style: TextStyle(color: Colors.white, fontSize: sx(12), fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
