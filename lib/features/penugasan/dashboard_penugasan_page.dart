import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import 'detail_penugasan_page.dart';
import '../../core/services/student_service.dart';
import '../../core/models/class_models.dart';
import '../../core/constants/api_constants.dart';
import '../../core/services/auth_service.dart';
import '../login/login_screen.dart';

/// Assignment Dashboard — matches Figma node 187:2202.
class DashboardPenugasanPage extends StatefulWidget {
  const DashboardPenugasanPage({super.key});

  @override
  State<DashboardPenugasanPage> createState() =>
      _DashboardPenugasanPageState();
}
class _DashboardPenugasanPageState extends State<DashboardPenugasanPage> {
  final _studentService = StudentService();
  ClassDashboardModel? _data;
  bool _isLoading = true;

  // Filter state: null = semua, false = belum selesai, true = selesai
  bool? _selectedFilter; // null = all, false = belum selesai, true = selesai

  // Checkpoint submission state
  final Map<String, bool> _submittingCheckpoints = {}; // title -> isSubmitting
  final Map<String, String> _submittedCheckpoints = {}; // title -> file_url

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await _studentService.getClassDashboard();
    // Also load existing checkpoint submissions
    final subs = await _studentService.getMyCheckpointSubmissions();
    if (!mounted) return;
    setState(() {
      _data = data;
      _isLoading = false;
      // Pre-populate already submitted checkpoints
      for (final s in subs) {
        final title = s['checkpoint_title']?.toString() ?? '';
        final url   = s['file_url']?.toString() ?? '';
        if (title.isNotEmpty) _submittedCheckpoints[title] = url;
      }
    });
  }

  /// Show modal to pick & submit a file for a checkpoint.
  Future<void> _showCheckpointSubmitModal(String checkpointTitle) async {
    final screenW = MediaQuery.of(context).size.width;
    double sx(double v) => v / 402 * screenW;

    PlatformFile? selectedPlatformFile;
    String? selectedFileName;
    bool isSubmitting = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(sx(16))),
          child: Padding(
            padding: EdgeInsets.all(sx(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(children: [
                  Container(
                    width: sx(32), height: sx(32),
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF4F9FB)),
                    child: Icon(Icons.upload_file_outlined, size: sx(18), color: const Color(0xFF01A0C7)),
                  ),
                  SizedBox(width: sx(12)),
                  Expanded(child: Text(
                    'Upload Bukti Checkpoint',
                    style: TextStyle(color: const Color(0xFF016178), fontSize: sx(14),
                        fontFamily: 'Poppins', fontWeight: FontWeight.w600),
                  )),
                ]),
                SizedBox(height: sx(4)),
                Text(checkpointTitle,
                    style: TextStyle(color: Colors.black54, fontSize: sx(10), fontFamily: 'Poppins'),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                SizedBox(height: sx(20)),

                // File picker
                Text('File Jawaban (PDF/DOC/PNG/JPG)',
                    style: TextStyle(color: Colors.black87, fontSize: sx(11),
                        fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
                SizedBox(height: sx(6)),
                GestureDetector(
                  onTap: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
                      withData: kIsWeb,
                    );
                    if (result != null && result.files.isNotEmpty) {
                      setDlgState(() {
                        selectedPlatformFile = result.files.single;
                        selectedFileName     = result.files.single.name;
                      });
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sx(12)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFF132440).withValues(alpha: 0.8)),
                      borderRadius: BorderRadius.circular(sx(8)),
                    ),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Expanded(child: Text(
                        selectedFileName ?? 'Pilih file...',
                        style: TextStyle(
                          color: selectedFileName != null ? Colors.black87
                              : const Color(0xFF01A0C7).withValues(alpha: 0.5),
                          fontSize: sx(12), fontFamily: 'Poppins'),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      )),
                      Icon(Icons.folder_open_outlined, size: sx(18), color: Colors.black54),
                    ]),
                  ),
                ),
                SizedBox(height: sx(24)),

                // Buttons
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: sx(20), vertical: sx(8)),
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
                    onTap: isSubmitting || selectedPlatformFile == null ? null : () async {
                      setDlgState(() => isSubmitting = true);
                      final ok = await _studentService.submitCheckpoint(
                        checkpointTitle: checkpointTitle,
                        platformFile: selectedPlatformFile!,
                      );
                      if (!mounted) return;
                      Navigator.pop(ctx);
                      if (ok) {
                        setState(() => _submittedCheckpoints[checkpointTitle] = 'submitted');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Bukti checkpoint berhasil dikirim!'),
                            backgroundColor: Color(0xFF4CAF50),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Gagal mengirim. Coba lagi.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: sx(20), vertical: sx(8)),
                      decoration: BoxDecoration(
                        color: isSubmitting || selectedPlatformFile == null
                            ? const Color(0xFF016178).withValues(alpha: 0.4)
                            : const Color(0xFF016178),
                        borderRadius: BorderRadius.circular(sx(16)),
                      ),
                      child: isSubmitting
                          ? SizedBox(width: sx(14), height: sx(14),
                              child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text('Kirim Bukti', style: TextStyle(color: Colors.white, fontSize: sx(12),
                              fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Graduation Banner Widgets ─────────────────────────────────────────────

  Widget _graduationBanner(double Function(double) sx, double Function(double) sy) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(13)),
      child: GestureDetector(
        onTap: () => _showGraduationModal(sx, sy),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(sx(16)),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF132440), Color(0xFF016178)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(sx(14)),
            boxShadow: const [BoxShadow(color: Color(0x28016178), blurRadius: 10, offset: Offset(0, 4))],
          ),
          child: Row(
            children: [
              Container(
                width: sx(44), height: sx(44),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.emoji_events_outlined, color: Colors.white, size: 24),
              ),
              SizedBox(width: sx(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Selamat! Semua Fase Selesai 🎉',
                        style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                            fontSize: sx(13), color: Colors.white)),
                    SizedBox(height: sy(2)),
                    Text('Upload bukti kelulusan & beri testimoni untuk mentormu',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: sx(10),
                            color: Colors.white.withValues(alpha: 0.8))),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: sx(16), color: Colors.white.withValues(alpha: 0.8)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _graduationPendingBanner(double Function(double) sx, double Function(double) sy) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(13)),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(sx(14)),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          border: Border.all(color: const Color(0xFFFFC107), width: 1.5),
          borderRadius: BorderRadius.circular(sx(12)),
        ),
        child: Row(children: [
          const Icon(Icons.hourglass_top_rounded, color: Color(0xFFF59E0B), size: 22),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Bukti Dikirim – Menunggu Verifikasi',
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                    fontSize: sx(12), color: const Color(0xFF92400E))),
            Text('Mentor sedang memverifikasi kelulusanmu',
                style: TextStyle(fontFamily: 'Poppins', fontSize: sx(10), color: const Color(0xFFB45309))),
          ])),
        ]),
      ),
    );
  }

  Widget _graduationResultBanner(double Function(double) sx, double Function(double) sy) {
    final isLulus = _data?.graduationStatus == 'lulus';
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(13)),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(sx(14)),
        decoration: BoxDecoration(
          color: isLulus ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
          border: Border.all(
              color: isLulus ? const Color(0xFF4CAF50) : const Color(0xFFEF5350), width: 1.5),
          borderRadius: BorderRadius.circular(sx(12)),
        ),
        child: Row(children: [
          Icon(isLulus ? Icons.check_circle_rounded : Icons.cancel_rounded,
              color: isLulus ? const Color(0xFF4CAF50) : const Color(0xFFEF5350), size: 22),
          const SizedBox(width: 10),
          Text(isLulus ? '✅ Selamat! Anda Telah Lulus' : '❌ Status: Tidak Lulus',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                  fontSize: sx(12),
                  color: isLulus ? const Color(0xFF2E7D32) : const Color(0xFFC62828))),
        ]),
      ),
    );
  }

  // ── Graduation Modal ────────────────────────────────────────────────────────
  Future<void> _showGraduationModal(
      double Function(double) sx, double Function(double) sy) async {
    PlatformFile? selectedFile;
    String? selectedFileName;
    int selectedRating = 5;
    final contentCtrl = TextEditingController();
    bool isSubmitting = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottom = MediaQuery.of(ctx).viewInsets.bottom;
          return Container(
            padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottom),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(2)),
                  )),
                  const SizedBox(height: 20),
                  const Text('🎓 Upload Bukti & Testimoni',
                    style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                        fontSize: 16, color: Color(0xFF132440))),
                  const SizedBox(height: 4),
                  const Text('Lengkapi data kelulusan dan berikan penilaian untuk mentormu',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: Colors.black45)),
                  const SizedBox(height: 20),

                  // File picker — bukti kelulusan
                  const Text('Bukti Kelulusan',
                    style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                        fontSize: 12, color: Color(0xFF132440))),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () async {
                      final result = await FilePicker.platform.pickFiles(
                        type: FileType.custom,
                        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
                        withData: kIsWeb,
                      );
                      if (result != null && result.files.isNotEmpty) {
                        setSheetState(() {
                          selectedFile = result.files.single;
                          selectedFileName = result.files.single.name;
                        });
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: selectedFile != null
                                ? const Color(0xFF016178)
                                : Colors.black26,
                            width: 1.5),
                        borderRadius: BorderRadius.circular(10),
                        color: selectedFile != null
                            ? const Color(0xFFE0F4F7)
                            : const Color(0xFFF9F9F9),
                      ),
                      child: Row(children: [
                        Icon(selectedFile != null ? Icons.check_circle_outline : Icons.attach_file,
                            color: selectedFile != null ? const Color(0xFF016178) : Colors.black38,
                            size: 20),
                        const SizedBox(width: 10),
                        Expanded(child: Text(
                          selectedFileName ?? 'Pilih file (PDF, JPG, PNG)',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 12,
                              color: selectedFile != null ? const Color(0xFF132440) : Colors.grey),
                          overflow: TextOverflow.ellipsis,
                        )),
                      ]),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Star Rating
                  const Text('Rating Mentor',
                    style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                        fontSize: 12, color: Color(0xFF132440))),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) => GestureDetector(
                      onTap: () => setSheetState(() => selectedRating = i + 1),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          i < selectedRating ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: 36,
                          color: i < selectedRating
                              ? const Color(0xFFFFC107)
                              : Colors.black26,
                        ),
                      ),
                    )),
                  ),

                  const SizedBox(height: 20),

                  // Testimonial text
                  const Text('Testimoni',
                    style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                        fontSize: 12, color: Color(0xFF132440))),
                  const SizedBox(height: 8),
                  TextField(
                    controller: contentCtrl,
                    maxLines: 4,
                    maxLength: 1000,
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'Bagikan pengalamanmu mengikuti program beasiswa ini...',
                      hintStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 11, color: Colors.black38),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFF016178), width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.all(14),
                    ),
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (isSubmitting || selectedFile == null || contentCtrl.text.trim().length < 10)
                          ? null
                          : () async {
                              setSheetState(() => isSubmitting = true);
                              final mentorId = _data?.mentorId ?? '';
                              if (mentorId.isEmpty) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Mentor tidak ditemukan.'), backgroundColor: Colors.red));
                                return;
                              }
                              final ok = await _studentService.submitGraduation(
                                proofFile: selectedFile!,
                                rating: selectedRating,
                                content: contentCtrl.text.trim(),
                                mentorId: mentorId,
                              );
                              if (!mounted) return;
                              Navigator.pop(ctx);
                              if (ok) {
                                setState(() {
                                  if (_data != null) {
                                    _data = ClassDashboardModel(
                                      progressPercentage: _data!.progressPercentage,
                                      fasePassed: _data!.fasePassed,
                                      packageTitle: _data!.packageTitle,
                                      packageDeadline: _data!.packageDeadline,
                                      checkpoints: _data!.checkpoints,
                                      tasksTotal: _data!.tasksTotal,
                                      tasksCompleted: _data!.tasksCompleted,
                                      tasks: _data!.tasks,
                                      mentoringSessions: _data!.mentoringSessions,
                                      documents: _data!.documents,
                                      allCheckpointsCompleted: _data!.allCheckpointsCompleted,
                                      mentorId: _data!.mentorId,
                                      graduationStatus: 'pending',
                                    );
                                  }
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Bukti kelulusan & testimoni berhasil dikirim! 🎉'),
                                    backgroundColor: Color(0xFF4CAF50),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Gagal mengirim. Coba lagi.'), backgroundColor: Colors.red));
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF016178),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isSubmitting
                          ? const SizedBox(height: 18, width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Kirim Bukti & Testimoni',
                              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFEAF2FF),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF016178)),
        ),
      );
    }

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
              left: 0, right: 0, top: 0,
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
                ),
              ),
            ),

            // ── NEXTGEN logo (left:20, top:58) ──
            Positioned(
              left: sx(20), top: sy(58),
              child: Image.asset(
                'assets/images/logoBaru.png',
                width: sx(84),
                height: sy(28.33),
                fit: BoxFit.contain,
              ),
            ),

            // Header icons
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
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  }
                },
                child: Icon(Icons.logout_outlined,
                    size: sx(25), color: Colors.white),
              ),
            ),

            // ── Scrollable content area (below header) ──
            Positioned(
              left: 0, right: 0,
              top: sy(99),
              bottom: sy(874 - 807), // leave room for navbar
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.only(bottom: sy(20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: sy(12)),

                      // ── \"Dashboard\" title ──
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: sx(13)),
                        child: Text(
                          'Dashboard',
                          style: TextStyle(
                            color: const Color(0xFF132440),
                            fontSize: sx(16),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      SizedBox(height: sy(20)),

                      // ═══ PAKET TERPILIH ═══
                      _sectionLabel(sx, 'Paket terpilih'),
                      SizedBox(height: sy(6)),
                      _paketCard(sx, sy),

                      SizedBox(height: sy(18)),

                      // ═══ FASE CHECKPOINT ═══
                      _sectionLabel(sx, 'Fase Checkpoint'),
                      SizedBox(height: sy(6)),
                      if (_data != null && _data!.checkpoints.isNotEmpty)
                        ...List.generate(_data!.checkpoints.length, (i) {
                          final cp = _data!.checkpoints[i];
                          final alreadySubmitted = _submittedCheckpoints.containsKey(cp.title);
                          return Padding(
                            padding: EdgeInsets.only(bottom: sy(8)),
                            child: GestureDetector(
                              onTap: () => _showCheckpointSubmitModal(cp.title),
                              child: _checkpointRow(
                                sx, sy,
                                cp.orderIndex,
                                cp.title,
                                cp.formattedDate,
                                alreadySubmitted || cp.isCompleted,
                                isSubmitted: alreadySubmitted,
                              ),
                            ),
                          );
                        })
                      else if (_isLoading)
                        const Center(child: CircularProgressIndicator(color: Color(0xFF016178), strokeWidth: 2))
                      else
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: sx(20)),
                          child: Text('Belum ada fase checkpoint',
                              style: TextStyle(
                                color: const Color(0xFF94A3B8),
                                fontSize: sx(11),
                                fontFamily: 'Poppins',
                              )),
                        ),

                      SizedBox(height: sy(18)),

                      // ═══ KELULUSAN (hanya jika semua checkpoint selesai) ═══
                      if (_data?.allCheckpointsCompleted == true &&
                          _data?.graduationStatus == null)
                        _graduationBanner(sx, sy),
                      if (_data?.graduationStatus == 'pending')
                        _graduationPendingBanner(sx, sy),
                      if (_data?.graduationStatus == 'lulus' ||
                          _data?.graduationStatus == 'gagal')
                        _graduationResultBanner(sx, sy),

                      SizedBox(height: sy(18)),

                      // ═══ PENUGASAN ═══
                      _sectionLabel(sx, 'Penugasan'),
                      SizedBox(height: sy(6)),
                      _progressBar(sx, sy),
                      SizedBox(height: sy(10)),
                      _filterChips(sx, sy),
                      SizedBox(height: sy(10)),
                      if (_data != null && _data!.tasks.isNotEmpty) ...[
                        // Apply filter
                        ...() {
                          final filtered = _data!.tasks.where((task) {
                            if (_selectedFilter == null) return true;
                            final isCompleted = task.submission?.isCompleted == true;
                            return _selectedFilter! ? isCompleted : !isCompleted;
                          }).toList();
                          return List.generate(filtered.length, (i) {
                            final task = filtered[i];
                            return Padding(
                              padding: EdgeInsets.only(bottom: sy(8)),
                              child: _taskRow(sx, sy, task.title,
                                  task.formattedDeadline, () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailPenugasanPage(
                                      taskId: task.id,
                                      title: task.title,
                                      deadline: task.formattedDeadline,
                                    ),
                                  ),
                                ).then((_) => _load()); // refresh after return
                              }),
                            );
                          });
                        }(),
                      ],
                      if (_data == null || _data!.tasks.isEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: sx(20)),
                          child: Text('Belum ada penugasan',
                              style: TextStyle(
                                color: const Color(0xFF94A3B8),
                                fontSize: sx(11),
                                fontFamily: 'Poppins',
                              )),
                        ),

                      SizedBox(height: sy(18)),

                      // ═══ MENTORING ═══
                      _sectionLabel(sx, 'Mentoring'),
                      SizedBox(height: sy(10)),
                      if (_data != null && _data!.mentoringSessions.isNotEmpty)
                        ...List.generate(_data!.mentoringSessions.length, (i) {
                          final s = _data!.mentoringSessions[i];
                          return Padding(
                            padding: EdgeInsets.only(bottom: sy(8)),
                            child: _mentoringRow(
                              sx, sy, s.title, s.formattedDate, s.link,
                              onTap: () => _showMentoringDetail(sx, sy, s.title, s.formattedDate, s.link),
                            ),
                          );
                        })
                      else
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: sx(20)),
                          child: Text('Belum ada sesi mentoring',
                              style: TextStyle(
                                color: const Color(0xFF94A3B8),
                                fontSize: sx(11),
                                fontFamily: 'Poppins',
                              )),
                        ),

                      SizedBox(height: sy(18)),

                      // ═══ AKSES DOKUMEN ═══
                      _sectionLabel(sx, 'Akses Dokumen'),
                      SizedBox(height: sy(6)),
                      if (_data != null && _data!.documents.isNotEmpty)
                        ...List.generate(_data!.documents.length, (i) {
                          final doc = _data!.documents[i];
                          return Padding(
                            padding: EdgeInsets.only(bottom: sy(8)),
                            child: _documentRow(
                                sx, sy, doc.title, doc.formattedUploadDate, doc.fileUrl),
                          );
                        })
                      else
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: sx(20)),
                          child: Text('Belum ada dokumen',
                              style: TextStyle(
                                color: const Color(0xFF94A3B8),
                                fontSize: sx(11),
                                fontFamily: 'Poppins',
                              )),
                        ),

                      SizedBox(height: sy(30)),
                    ],
                  ),
                ),
              ),
            ),

            // ── NAVBAR — standard with FAB, assignment active ──
            AppBottomNavBar(
              activeItem: NavItem.assignment,
              onItemTap: (_) {}, // Navigation handled by HomeScreen
            ),
          ],
        ),
      ),
    );
  }

  // ─────────── Section Label ───────────
  Widget _sectionLabel(double Function(double) sx, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.black.withValues(alpha: 0.50),
          fontSize: sx(12),
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // ─────────── Paket Terpilih Card ───────────
  Widget _paketCard(double Function(double) sx, double Function(double) sy) {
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
                color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            SizedBox(width: sx(12)),
            // Graduate cap icon in circle
            Container(
              width: sx(27),
              height: sx(27),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF132440), Color(0xFF016178)],
                ),
              ),
              child: Icon(Icons.school_outlined,
                  size: sx(16), color: Colors.white),
            ),
            SizedBox(width: sx(8)),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _data?.packageTitle ?? 'Belum ada paket',
                    style: TextStyle(
                      color: const Color(0xFF016178),
                      fontSize: sx(10),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    _data?.packageDeadline ?? '',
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
          ],
        ),
      ),
    );
  }

  // ─────────── Checkpoint Row ───────────
  Widget _checkpointRow(
    double Function(double) sx,
    double Function(double) sy,
    int number,
    String title,
    String date,          // empty string = no date to show
    bool isCompleted, {
    bool isSubmitted = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: Container(
        width: sx(362),
        // Adaptive height: taller when date shown
        height: date.isNotEmpty ? sy(50) : sy(42),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(sx(8)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            SizedBox(width: sx(12)),
            // Numbered circle
            Container(
              width: sx(22),
              height: sx(22),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF132440), Color(0xFF016178)],
                ),
              ),
              child: Center(
                child: Text(
                  '$number',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: sx(10),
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
                    title,
                    style: TextStyle(
                      color: const Color(0xFF016178),
                      fontSize: sx(10),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (date.isNotEmpty)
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
            // Right side: submitted badge OR upload CTA
            if (isSubmitted) ...[
              Icon(Icons.check_circle, size: sx(18), color: const Color(0xFF4CAF50)),
              SizedBox(width: sx(4)),
              Text(
                'Terkirim',
                style: TextStyle(
                  color: const Color(0xFF4CAF50),
                  fontSize: sx(7),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ] else if (isCompleted) ...[
              Icon(Icons.check_circle, size: sx(18), color: const Color(0xFF4CAF50)),
            ] else ...[
              Icon(Icons.upload_file_outlined, size: sx(18), color: const Color(0xFF016178)),
              SizedBox(width: sx(2)),
              Text(
                'Upload',
                style: TextStyle(
                  color: const Color(0xFF016178),
                  fontSize: sx(7),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            SizedBox(width: sx(12)),
          ],
        ),
      ),
    );
  }

  // ─────────── Progress Bar ───────────
  Widget _progressBar(
      double Function(double) sx, double Function(double) sy) {
    final completed = _data?.tasksCompleted ?? 0;
    final total = _data?.tasksTotal ?? 1;
    final safeTotal = total > 0 ? total : 1;
    final progress = (completed / safeTotal).clamp(0.0, 1.0);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: Column(
        children: [
          // Label row: "Progress Penugasan" + "6/10"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress Penugasan',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(8),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                '$completed/$total',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(8),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          SizedBox(height: sy(4)),
          // Progress bar
          SizedBox(
            width: sx(361),
            height: sy(9),
            child: Stack(
              children: [
                // Dark background
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF132440),
                    borderRadius: BorderRadius.circular(sx(8)),
                  ),
                ),
                // Yellow fill
                FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2BC45),
                      borderRadius: progress >= 1.0 
                          ? BorderRadius.circular(sx(8))
                          : BorderRadius.only(
                              topLeft: Radius.circular(sx(8)),
                              bottomLeft: Radius.circular(sx(8)),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: sy(6)),
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: sx(10),
                height: sx(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2BC45),
                  borderRadius: BorderRadius.circular(sx(3)),
                ),
              ),
              SizedBox(width: sx(5)),
              Text(
                'Selesai',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(8),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(width: sx(15)),
              Container(
                width: sx(10),
                height: sx(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF132440),
                  borderRadius: BorderRadius.circular(sx(3)),
                ),
              ),
              SizedBox(width: sx(5)),
              Text(
                'Belum selesai',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(8),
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

  // ─────────── Filter Chips ───────────
  Widget _filterChips(
      double Function(double) sx, double Function(double) sy) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: Row(
        children: [
          // Chip — "Belum Selesai"
          GestureDetector(
            onTap: () => setState(() {
              _selectedFilter = _selectedFilter == false ? null : false;
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(horizontal: sx(16), vertical: sy(4)),
              decoration: BoxDecoration(
                color: _selectedFilter == false
                    ? const Color(0xFF016178)
                    : Colors.white,
                border: Border.all(color: const Color(0xFF016178), width: 1.5),
                borderRadius: BorderRadius.circular(sx(16)),
              ),
              child: Text(
                'Belum Selesai',
                style: TextStyle(
                  color: _selectedFilter == false
                      ? Colors.white
                      : const Color(0xFF016178),
                  fontSize: sx(8),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(width: sx(8)),
          // Chip — "Selesai"
          GestureDetector(
            onTap: () => setState(() {
              _selectedFilter = _selectedFilter == true ? null : true;
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(horizontal: sx(16), vertical: sy(4)),
              decoration: BoxDecoration(
                color: _selectedFilter == true
                    ? const Color(0xFF016178)
                    : Colors.white,
                border: Border.all(color: const Color(0xFF016178), width: 1.5),
                borderRadius: BorderRadius.circular(sx(16)),
              ),
              child: Text(
                'Selesai',
                style: TextStyle(
                  color: _selectedFilter == true
                      ? Colors.white
                      : const Color(0xFF016178),
                  fontSize: sx(8),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────── Task Row (Penugasan) ───────────
 Widget _taskRow(
  double Function(double) sx,
  double Function(double) sy,
  String title,
  String date,
  VoidCallback onTap,
) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: sx(20)),
    child: GestureDetector(
      onTap: onTap,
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
              child: Icon(
                Icons.assignment_outlined,
                size: sx(17),
                color: Colors.white,
              ),
            ),
            SizedBox(width: sx(8)),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Color(0xFF016178),
                      fontSize: sx(10),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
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
    ),
  );
}

  // ─────────── Mentoring Row ───────────
  Widget _mentoringRow(
    double Function(double) sx,
    double Function(double) sy,
    String title,
    String date,
    String? link, {
    VoidCallback? onTap,
  }) {
    final hasLink = link != null && link.isNotEmpty;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: sx(362),
          padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(sx(8)),
            boxShadow: const [
              BoxShadow(color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
          child: Row(
            children: [
              Container(
                width: sx(27),
                height: sx(27),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFF132440), Color(0xFF016178)],
                  ),
                ),
                child: Icon(Icons.people_outline_rounded, size: sx(16), color: Colors.white),
              ),
              SizedBox(width: sx(8)),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                      style: TextStyle(color: const Color(0xFF016178), fontSize: sx(10),
                          fontFamily: 'Poppins', fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis),
                    Text(date,
                      style: TextStyle(color: Colors.black.withValues(alpha: 0.25),
                          fontSize: sx(8), fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              if (hasLink)
                Icon(Icons.link_rounded, size: sx(18), color: const Color(0xFF016178)),
              SizedBox(width: sx(4)),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────── Mentoring Detail Popup ───────────
  void _showMentoringDetail(
    double Function(double) sx,
    double Function(double) sy,
    String title,
    String date,
    String? link,
  ) {
    showDialog(
      context: context,
      builder: (ctx) {
        final screenW = MediaQuery.of(ctx).size.width;
        double dsx(double v) => v / 402 * screenW;
        final hasLink = link != null && link.isNotEmpty;
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(dsx(16))),
          child: Padding(
            padding: EdgeInsets.all(dsx(24)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(children: [
                  Container(
                    width: dsx(36), height: dsx(36),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [Color(0xFF132440), Color(0xFF016178)]),
                    ),
                    child: Icon(Icons.people_outline_rounded, size: dsx(18), color: Colors.white),
                  ),
                  SizedBox(width: dsx(12)),
                  Expanded(
                    child: Text('Detail Mentoring',
                      style: TextStyle(color: const Color(0xFF132440), fontSize: dsx(14),
                          fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(ctx).pop(),
                    child: Icon(Icons.close, size: dsx(20), color: Colors.black45),
                  ),
                ]),
                SizedBox(height: dsx(16)),
                // Divider
                Container(height: 1, color: const Color(0xFFE2E8F0)),
                SizedBox(height: dsx(16)),
                // Title
                Text('Judul Sesi',
                  style: TextStyle(color: Colors.black45, fontSize: dsx(10),
                      fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
                SizedBox(height: dsx(4)),
                Text(title,
                  style: TextStyle(color: const Color(0xFF016178), fontSize: dsx(13),
                      fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
                SizedBox(height: dsx(14)),
                // Date
                Text('Tanggal',
                  style: TextStyle(color: Colors.black45, fontSize: dsx(10),
                      fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
                SizedBox(height: dsx(4)),
                Row(children: [
                  Icon(Icons.calendar_today_outlined, size: dsx(14), color: const Color(0xFF016178)),
                  SizedBox(width: dsx(6)),
                  Text(date.isNotEmpty ? date : '-',
                    style: TextStyle(color: const Color(0xFF132440), fontSize: dsx(12),
                        fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                ]),
                SizedBox(height: dsx(14)),
                // Link
                Text('Link Mentoring',
                  style: TextStyle(color: Colors.black45, fontSize: dsx(10),
                      fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
                SizedBox(height: dsx(4)),
                if (hasLink)
                  GestureDetector(
                    onTap: () async {
                      var finalLink = link;
                      if (!finalLink.startsWith('http://') && !finalLink.startsWith('https://')) {
                        finalLink = 'https://$finalLink';
                      }
                      final uri = Uri.tryParse(finalLink);
                      final isValid = uri != null &&
                          uri.host != 'localhost' &&
                          uri.host != '127.0.0.1';
                      if (!isValid) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Link mentoring tidak valid atau belum diisi'),
                            backgroundColor: Colors.orange,
                            duration: Duration(seconds: 2),
                          ),
                        );
                        return;
                      }
                      Navigator.of(ctx).pop();
                      await launchUrl(uri!, mode: LaunchMode.platformDefault);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: dsx(12), vertical: dsx(10)),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.circular(dsx(8)),
                      ),
                      child: Row(children: [
                        Icon(Icons.link_rounded, size: dsx(16), color: const Color(0xFF016178)),
                        SizedBox(width: dsx(8)),
                        Expanded(
                          child: Text(link!,
                            style: TextStyle(color: const Color(0xFF016178), fontSize: dsx(11),
                                fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline),
                            overflow: TextOverflow.ellipsis),
                        ),
                      ]),
                    ),
                  )
                else
                  Text('Belum ada link tersedia',
                    style: TextStyle(color: Colors.black38, fontSize: dsx(12),
                        fontFamily: 'Poppins')),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─────────── Document Row (Akses Dokumen) ───────────
  Widget _documentRow(double Function(double) sx, double Function(double) sy,
      String title, String date, String fileUrl) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: GestureDetector(
        onTap: () async {
          String url = fileUrl;
          if (url.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('URL dokumen tidak tersedia')));
            return;
          }
          // If URL contains /storage/ (any host), extract relative path
          // and route through Laravel file serve endpoint to avoid localhost 404
          if (url.contains('/storage/')) {
            final relativePath = ApiConstants.extractStoragePath(url);
            url = ApiConstants.fileServeUrl(relativePath);
          } else if (!url.startsWith('http')) {
            url = ApiConstants.fileServeUrl(url);
          }
          final uri = Uri.tryParse(url);
          if (uri != null) {
            await launchUrl(uri, mode: LaunchMode.platformDefault);
          }
        },
        child: Container(
          width: sx(362),
          height: sy(51),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(sx(8)),
            boxShadow: const [
              BoxShadow(color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 2))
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
                child: Icon(Icons.description_outlined, size: sx(16), color: Colors.white),
              ),
              SizedBox(width: sx(8)),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                      style: TextStyle(color: const Color(0xFF016178), fontSize: sx(10),
                          fontFamily: 'Poppins', fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis),
                    Text(date,
                      style: TextStyle(color: Colors.black.withValues(alpha: 0.25),
                          fontSize: sx(8), fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              Icon(Icons.open_in_new_rounded, size: sx(20), color: const Color(0xFF016178)),
              SizedBox(width: sx(12)),
            ],
          ),
        ),
      ),
    );
  }
}
