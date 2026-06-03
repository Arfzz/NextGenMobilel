import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../core/services/student_service.dart';
import '../../core/models/class_models.dart';
import '../../core/constants/api_constants.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailPenugasanPage extends StatefulWidget {
  final String taskId;
  final String title;
  final String deadline;

  const DetailPenugasanPage({
    super.key,
    this.taskId = '',
    required this.title,
    required this.deadline,
  });

  @override
  State<DetailPenugasanPage> createState() => _DetailPenugasanPageState();
}

class _DetailPenugasanPageState extends State<DetailPenugasanPage> {
  final _studentService = StudentService();
  TaskModel? _taskData;
  bool _isLoading = true;

  // Carousel index (used by AnimatedSwitcher, no PageController needed)
  int _carouselIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _load() async {
    if (widget.taskId.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }
    final data = await _studentService.getTaskDetail(widget.taskId);
    debugPrint('📦 TaskDetail loaded: id=${data?.id}, '
        'submission=${data?.submission?.status}, '
        'isCompleted=${data?.submission?.isCompleted}, '
        'history=${data?.submission?.revisionHistory.length}');
    if (!mounted) return;
    setState(() {
      _taskData = data;
      _isLoading = false;
    });
  }

  bool get _canSubmit {
    final sub = _taskData?.submission;
    if (sub == null) return true;           // never submitted
    if (sub.isCompleted) return false;       // marked done
    // If status is 'reviewed' student can resubmit
    return sub.status == 'reviewed' || !sub.isSubmitted;
  }

  bool get _hasSubmission => _taskData?.submission?.isSubmitted == true;

  Future<void> _openFile(String? fileUrl) async {
    if (fileUrl == null || fileUrl.isEmpty) return;
    final path = ApiConstants.extractStoragePath(fileUrl);
    final url  = ApiConstants.fileServeUrl(path);
    final uri  = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  // ── Submit modal (file picker only) ──────────────────────
  void _showSubmitDialog() {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    PlatformFile? selectedFile;
    bool isUploading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(sx(16))),
          child: Padding(
            padding: EdgeInsets.all(sx(20)),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Header
              Row(children: [
                Container(
                  width: sx(32), height: sx(32),
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF4F9FB)),
                  child: Icon(Icons.upload_file_outlined, size: sx(18), color: const Color(0xFF01A0C7)),
                ),
                SizedBox(width: sx(12)),
                Expanded(child: Text(
                  _taskData?.submission?.isSubmitted == true ? 'Revisi Tugas' : 'Kumpulkan Tugas',
                  style: TextStyle(color: const Color(0xFF016178), fontSize: sx(14),
                      fontFamily: 'Poppins', fontWeight: FontWeight.w600),
                )),
              ]),
              SizedBox(height: sy(4)),
              Text(widget.title,
                  style: TextStyle(color: Colors.black54, fontSize: sx(10), fontFamily: 'Poppins'),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              SizedBox(height: sy(20)),

              // File picker
              Text('File Jawaban (PDF/DOC/DOCX)',
                  style: TextStyle(color: Colors.black87, fontSize: sx(11),
                      fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
              SizedBox(height: sy(6)),
              GestureDetector(
                onTap: () async {
                  final result = await FilePicker.platform.pickFiles(
                    type: FileType.custom,
                    allowedExtensions: ['pdf', 'doc', 'docx'],
                    withData: kIsWeb,
                  );
                  if (result != null && result.files.isNotEmpty) {
                    setDlgState(() => selectedFile = result.files.first);
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(12)),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFF132440).withValues(alpha: 0.8)),
                    borderRadius: BorderRadius.circular(sx(8)),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Expanded(child: Text(
                      selectedFile?.name ?? 'Pilih file...',
                      style: TextStyle(
                        color: selectedFile != null ? Colors.black87
                            : const Color(0xFF01A0C7).withValues(alpha: 0.5),
                        fontSize: sx(12), fontFamily: 'Poppins'),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    )),
                    Icon(Icons.folder_open_outlined, size: sx(18), color: Colors.black54),
                  ]),
                ),
              ),
              SizedBox(height: sy(24)),

              // Buttons
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                GestureDetector(
                  onTap: () => Navigator.pop(ctx),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: sx(20), vertical: sy(8)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFF132440)),
                      borderRadius: BorderRadius.circular(sx(16)),
                    ),
                    child: Text('Batal', style: TextStyle(color: const Color(0xFF132440),
                        fontSize: sx(12), fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
                  ),
                ),
                SizedBox(width: sx(12)),
                GestureDetector(
                  onTap: isUploading || selectedFile == null ? null : () async {
                    setDlgState(() => isUploading = true);
                    final ok = await _studentService.submitTask(
                      widget.taskId,
                      bytes: selectedFile!.bytes,
                      filename: selectedFile!.name,
                      filePath: selectedFile!.bytes == null ? selectedFile!.path : null,
                    );
                    if (!mounted) return;
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(ok ? 'Tugas berhasil dikumpulkan!' : 'Gagal mengumpulkan tugas'),
                      backgroundColor: ok ? const Color(0xFF4CAF50) : Colors.red,
                    ));
                    if (ok) _load();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: sx(20), vertical: sy(8)),
                    decoration: BoxDecoration(
                      color: isUploading || selectedFile == null
                          ? const Color(0xFF016178).withValues(alpha: 0.4)
                          : const Color(0xFF016178),
                      borderRadius: BorderRadius.circular(sx(16)),
                    ),
                    child: isUploading
                        ? SizedBox(width: sx(14), height: sx(14),
                            child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text('Kirim', style: TextStyle(color: Colors.white, fontSize: sx(12),
                            fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                  ),
                ),
              ]),
            ]),
          ),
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
          begin: Alignment(-0.00, 0.37), end: Alignment(1.00, 0.63),
          colors: [Color(0xFF132440), Color(0xFF016178)],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(children: [
          // Gradient header
          Positioned(
            left: 0, right: 0, top: 0, height: sy(99),
            child: Container(
              decoration: const BoxDecoration(gradient: LinearGradient(
                begin: Alignment(-0.00, 0.37), end: Alignment(1.00, 0.63),
                colors: [Color(0xFF132440), Color(0xFF016178)],
              )),
              child: Image.asset('assets/images/backgroundBaru.png',
                  fit: BoxFit.cover, alignment: Alignment.topCenter,
                  errorBuilder: (_, __, ___) => const SizedBox()),
            ),
          ),
          Positioned(left: sx(20), top: sy(58),
              child: Image.asset('assets/images/logoBaru.png', width: sx(84), height: sy(28.33),
                  fit: BoxFit.contain, errorBuilder: (_, __, ___) => Text('NEXTGEN',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: sx(18))))),
          Positioned(left: sx(325), top: sy(58), child: Icon(Icons.notifications_outlined, size: sx(24), color: Colors.white)),
          Positioned(left: sx(357), top: sy(58), child: Icon(Icons.logout_outlined, size: sx(25), color: Colors.white)),

          // Scrollable content
          Positioned(
            left: 0, right: 0, top: sy(99), bottom: 0,
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF016178)))
                : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: EdgeInsets.only(bottom: sy(120)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        SizedBox(height: sy(12)),

                        // Back button
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: sx(13)),
                          child: Row(children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Icon(Icons.arrow_back_ios, size: sx(24), color: const Color(0xFF132440)),
                            ),
                            SizedBox(width: sx(5)),
                            Text('Kelas', style: TextStyle(color: const Color(0xFF132440), fontSize: sx(16),
                                fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                          ]),
                        ),

                        SizedBox(height: sy(20)),

                        // Task title card
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: sx(20)),
                          child: Container(
                            padding: EdgeInsets.all(sx(12)),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: const Color(0xFFE5E5E5)),
                              borderRadius: BorderRadius.circular(sx(8)),
                              boxShadow: const [BoxShadow(color: Color(0x0C000000), blurRadius: 4, offset: Offset(0, 2))],
                            ),
                            child: Row(children: [
                              Container(
                                width: sx(32), height: sx(32),
                                decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF4F9FB)),
                                child: Icon(Icons.assignment_outlined, size: sx(18), color: const Color(0xFF01A0C7)),
                              ),
                              SizedBox(width: sx(12)),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(widget.title, style: TextStyle(color: const Color(0xFF016178), fontSize: sx(12),
                                    fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                                Text(widget.deadline, style: TextStyle(
                                    color: Colors.black.withValues(alpha: 0.35), fontSize: sx(10),
                                    fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
                              ])),
                            ]),
                          ),
                        ),

                        SizedBox(height: sy(24)),

                        // Deskripsi + Attachment
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: sx(20)),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Deskripsi Tugas', style: TextStyle(
                                color: Colors.black.withValues(alpha: 0.6), fontSize: sx(12),
                                fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
                            SizedBox(height: sy(8)),
                            Text(_taskData?.description ?? 'Memuat deskripsi...',
                                style: TextStyle(color: const Color(0xFF132440), fontSize: sx(12),
                                    fontFamily: 'Poppins', height: 1.5)),
                            SizedBox(height: sy(16)),

                            // Task file attachment from mentor
                            GestureDetector(
                              onTap: _taskData?.fileUrl != null && _taskData!.fileUrl!.isNotEmpty
                                  ? () => _openFile(_taskData!.fileUrl)
                                  : null,
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: sx(16), vertical: sy(12)),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: const Color(0xFFE5E5E5)),
                                  borderRadius: BorderRadius.circular(sx(8)),
                                  boxShadow: const [BoxShadow(color: Color(0x0C000000), blurRadius: 4, offset: Offset(0, 2))],
                                ),
                                child: Row(children: [
                                  Container(
                                    width: sx(28), height: sx(28),
                                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF4F9FB)),
                                    child: Icon(Icons.description_outlined, size: sx(16), color: const Color(0xFF01A0C7)),
                                  ),
                                  SizedBox(width: sx(12)),
                                  Expanded(child: Text(
                                    _taskData?.fileUrl != null && _taskData!.fileUrl!.isNotEmpty
                                        ? _taskData!.fileUrl!.split('/').last
                                        : 'Tidak ada file pendukung',
                                    style: TextStyle(
                                      color: _taskData?.fileUrl != null && _taskData!.fileUrl!.isNotEmpty
                                          ? const Color(0xFF016178) : Colors.grey,
                                      fontSize: sx(12), fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                                    ),
                                  )),
                                  if (_taskData?.fileUrl != null && _taskData!.fileUrl!.isNotEmpty)
                                    Icon(Icons.download_rounded, size: sx(20), color: Colors.black.withValues(alpha: 0.5)),
                                ]),
                              ),
                            ),
                          ]),
                        ),

                        SizedBox(height: sy(24)),

                        // ── Submission section ──
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: sx(20)),
                          child: _buildSubmissionSection(sx, sy),
                        ),

                        SizedBox(height: sy(24)),
                      ]),
                    ),
                  ),
          ),

          // Navbar
          AppBottomNavBar(
            activeItem: NavItem.assignment,
            onItemTap: (item) {
              if (item == NavItem.home) Navigator.popUntil(context, (r) => r.isFirst);
            },
          ),
        ]),
      ),
    );
  }

  // ── Submission section: button | carousel | textbox ──────
  Widget _buildSubmissionSection(
      double Function(double) sx, double Function(double) sy) {
    final sub = _taskData?.submission;

    if (sub == null || !sub.isSubmitted) {
      // Never submitted
      return GestureDetector(
        onTap: _showSubmitDialog,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: sx(24), vertical: sy(10)),
          decoration: BoxDecoration(
            color: const Color(0xFF016178),
            borderRadius: BorderRadius.circular(sx(16)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.upload_file, size: sx(16), color: Colors.white),
            SizedBox(width: sx(8)),
            Text('Tambah Jawaban', style: TextStyle(color: Colors.white, fontSize: sx(12),
                fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
          ]),
        ),
      );
    }

    final entries = sub.allEntries; // newest first (current + history)
    final isMultiple = entries.length > 1;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // ── Status banner ──
      _buildStatusBanner(sx, sy, sub),
      SizedBox(height: sy(12)),

      // ── Figma-style textbox (or carousel if multiple) ──
      if (isMultiple) ...[
        _buildCarousel(sx, sy, entries, sub.isCompleted),
      ] else ...[
        _buildTextbox(sx, sy, entries.first, sub.isCompleted, isLatest: true),
      ],

      SizedBox(height: sy(14)),

      // ── Revisi button (if not completed & reviewed) ──
      if (_canSubmit)
        GestureDetector(
          onTap: _showSubmitDialog,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: sx(20), vertical: sy(8)),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFF016178)),
              borderRadius: BorderRadius.circular(sx(16)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.replay_outlined, size: sx(16), color: const Color(0xFF016178)),
              SizedBox(width: sx(6)),
              Text('Revisi & Kirim Ulang', style: TextStyle(color: const Color(0xFF016178),
                  fontSize: sx(12), fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
    ]);
  }

  Widget _buildStatusBanner(double Function(double) sx, double Function(double) sy, SubmissionModel sub) {
    Color bg, fg;
    String label;

    if (sub.isCompleted) {
      bg = const Color(0xFFDCFCE7); fg = const Color(0xFF16A34A); label = '✓ Selesai';
    } else if (sub.status == 'reviewed') {
      bg = const Color(0xFFFEF3C7); fg = const Color(0xFFD97706); label = '⟳ Perlu Revisi';
    } else {
      bg = const Color(0xFFE0F2FE); fg = const Color(0xFF0284C7); label = '⏳ Menunggu Koreksi';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(7)),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(sx(8))),
      child: Text(label, style: TextStyle(color: fg, fontSize: sx(11),
          fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
    );
  }

  // ── Carousel for multiple submissions ────────────────────
  // Uses AnimatedSwitcher instead of PageView so no fixed height needed —
  // the textbox sizes itself naturally to 4 rows.
  Widget _buildCarousel(double Function(double) sx, double Function(double) sy,
      List<RevisionEntry> entries, bool isCompleted) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // ── Navigation header ──
      Row(children: [
        Text(
          'Pengumpulan (${_carouselIndex + 1}/${entries.length})',
          style: TextStyle(
              color: const Color(0xFF94A3B8),
              fontSize: sx(10),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500),
        ),
        const Spacer(),
        if (_carouselIndex > 0)
          GestureDetector(
            onTap: () => setState(() => _carouselIndex--),
            child: Icon(Icons.chevron_left,
                size: sx(22), color: const Color(0xFF016178)),
          ),
        SizedBox(width: sx(4)),
        if (_carouselIndex < entries.length - 1)
          GestureDetector(
            onTap: () => setState(() => _carouselIndex++),
            child: Icon(Icons.chevron_right,
                size: sx(22), color: const Color(0xFF016178)),
          ),
      ]),
      SizedBox(height: sy(6)),
      // ── Animated textbox — wraps content height naturally ──
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, anim) =>
            FadeTransition(opacity: anim, child: child),
        child: KeyedSubtree(
          key: ValueKey(_carouselIndex),
          child: _buildTextbox(
              sx, sy, entries[_carouselIndex], isCompleted,
              isLatest: _carouselIndex == 0),
        ),
      ),
    ]);
  }

  // ── Figma textbox: File | Teks | Waktu | Status ──────────
  Widget _buildTextbox(double Function(double) sx, double Function(double) sy,
      RevisionEntry entry, bool isCompleted, {required bool isLatest}) {

    final filename = entry.fileUrl?.split('/').last ?? '-';
    final feedback  = entry.feedback?.isNotEmpty == true ? entry.feedback! : '-';
    final timeStr   = entry.submittedAt != null ? _formatDate(entry.submittedAt!) : '-';

    String statusLabel;
    Color statusColor;
    if (!isLatest) {
      statusLabel = 'Revisi Sebelumnya'; statusColor = Colors.grey;
    } else if (isCompleted) {
      statusLabel = 'Selesai'; statusColor = const Color(0xFF16A34A);
    } else if (entry.feedback != null && entry.feedback!.isNotEmpty) {
      statusLabel = 'Perlu Revisi'; statusColor = const Color(0xFFD97706);
    } else {
      statusLabel = 'Belum dikoreksi'; statusColor = const Color(0xFF0284C7);
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(8)),
        border: Border.all(color: const Color(0xFFE5E5E5)),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(children: [
        // Row 1: File
        _figmaRow(sx, sy, 'File',
          GestureDetector(
            onTap: () => _openFile(entry.fileUrl),
            child: Text(filename, style: TextStyle(
              color: const Color(0xFF016178), fontSize: sx(12),
              fontFamily: 'Poppins', fontWeight: FontWeight.w500,
              decoration: TextDecoration.underline,
            ), overflow: TextOverflow.ellipsis),
          ),
          showTopBorder: false,
        ),
        // Row 2: Teks (feedback/ulasan from mentor)
        _figmaRow(sx, sy, 'Teks',
          Text(feedback, style: TextStyle(color: const Color(0xFF132440), fontSize: sx(12),
              fontFamily: 'Poppins'), overflow: TextOverflow.ellipsis, maxLines: 2),
        ),
        // Row 3: Waktu
        _figmaRow(sx, sy, 'Waktu',
          Text(timeStr, style: TextStyle(color: const Color(0xFF132440), fontSize: sx(12),
              fontFamily: 'Poppins')),
        ),
        // Row 4: Status
        _figmaRow(sx, sy, 'Status',
          Text(statusLabel, style: TextStyle(color: statusColor, fontSize: sx(12),
              fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
        ),
      ]),
    );
  }

  // ── Figma table row: label | divider | value ─────────────
  Widget _figmaRow(double Function(double) sx, double Function(double) sy,
      String label, Widget valueWidget, {bool showTopBorder = true}) {
    return Container(
      decoration: BoxDecoration(
        border: showTopBorder
            ? const Border(top: BorderSide(color: Color(0xFFE5E5E5)))
            : null,
      ),
      child: IntrinsicHeight(
        child: Row(children: [
          // Label column
          Container(
            width: sx(62),
            padding: EdgeInsets.symmetric(horizontal: sx(10), vertical: sy(10)),
            decoration: const BoxDecoration(
              border: Border(right: BorderSide(color: Color(0xFFE5E5E5))),
            ),
            child: Text(label, style: TextStyle(
              color: const Color(0xFF016178), fontSize: sx(12),
              fontFamily: 'Poppins', fontWeight: FontWeight.w600,
            )),
          ),
          // Value column
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
              child: valueWidget,
            ),
          ),
        ]),
      ),
    );
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
          'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '${dt.day}/${dt.month.toString().padLeft(2,'0')}/${dt.year}, $h:$m WIB';
    } catch (_) { return raw; }
  }
}
