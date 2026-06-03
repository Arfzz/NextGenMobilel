import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:math' as math;
import '../../widgets/app_bottom_nav_bar.dart';
import '../../core/services/mentor_service.dart';
import '../../core/constants/api_constants.dart';

/// Peserta Detail Page — Figma node 390:1895.
/// Shows student progress + fase checkpoint submissions with download.
class PesertaDetailPage extends StatefulWidget {
  final String name;
  final String paket;
  final int progress;
  final String studentId;

  const PesertaDetailPage({
    super.key,
    required this.name,
    required this.paket,
    required this.progress,
    this.studentId = '',
  });

  @override
  State<PesertaDetailPage> createState() => _PesertaDetailPageState();
}

class _PesertaDetailPageState extends State<PesertaDetailPage> {
  final _mentorService = MentorService();
  Map<String, dynamic>? _progressData;
  List<Map<String, dynamic>> _checkpoints = [];
  bool _isLoading = true;

  static const Color _navy  = Color(0xFF132440);
  static const Color _teal  = Color(0xFF016178);
  static const Color _gold  = Color(0xFFF2BC45);
  static const Color _green = Color(0xFF4CAF50);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.studentId.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    final results = await Future.wait([
      _mentorService.getStudentProgress(widget.studentId),
      _mentorService.getStudentCheckpoints(widget.studentId),
    ]);

    if (!mounted) return;
    setState(() {
      _progressData = results[0] as Map<String, dynamic>?;
      _checkpoints  = (results[1] as List? ?? []).cast<Map<String, dynamic>>();
      _isLoading    = false;
    });
  }

  /// Show modal with checkpoint submission file download option.
  void _showCheckpointModal(Map<String, dynamic> checkpoint) {
    final title      = checkpoint['checkpoint_title']?.toString() ?? '';
    final hasSub     = checkpoint['has_submission'] as bool? ?? false;
    final fileUrl    = checkpoint['file_url']?.toString() ?? '';
    final submittedAt= checkpoint['submitted_at']?.toString() ?? '';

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
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF4F9FB)),
                  child: const Icon(Icons.description_outlined, size: 18, color: Color(0xFF01A0C7)),
                ),
                const SizedBox(width: 12),
                const Expanded(child: Text('Bukti Checkpoint',
                    style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF132440)))),
              ]),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: Color(0xFF016178),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),

              if (hasSub && fileUrl.isNotEmpty) ...[
                // Submitted info
                if (submittedAt.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Dikirim pada: ${_formatDate(submittedAt)}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),

                // Download button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _downloadFile(fileUrl),
                    icon: const Icon(Icons.download_outlined, size: 16),
                    label: const Text(
                      'Download Bukti',
                      style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF016178),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ] else ...[
                // No submission yet
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange.shade700, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Student belum mengupload bukti untuk checkpoint ini.',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: Colors.orange.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                GestureDetector(
                  onTap: () => Navigator.pop(ctx),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFF132440)),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text('Tutup', style: TextStyle(color: Color(0xFF132440),
                        fontSize: 12, fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _downloadFile(String fileUrl) async {
    if (fileUrl.isEmpty) return;

    // Extract the relative storage path from any URL format:
    //   http://localhost/storage/checkpoint_submissions/uuid.pdf
    //   http://localhost:8000/storage/checkpoint_submissions/uuid.pdf
    //   checkpoint_submissions/uuid.pdf  (already relative)
    final storagePath = ApiConstants.extractStoragePath(fileUrl);

    // Use the API file-serve endpoint — PHP serves the file directly,
    // no symlink needed (fixes Windows artisan serve limitation).
    final serveUrl = ApiConstants.fileServeUrl(storagePath);

    debugPrint('_downloadFile → $serveUrl');

    final uri = Uri.parse(serveUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('Cannot launch: $serveUrl');
    }
  }

  Future<void> _setGraduationStatus(String status) async {
    final confirm = await showDialog<bool>(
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
                  decoration: BoxDecoration(shape: BoxShape.circle, color: status == 'lulus' ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE)),
                  child: Icon(status == 'lulus' ? Icons.emoji_events_rounded : Icons.cancel_rounded,
                      size: 18, color: status == 'lulus' ? const Color(0xFF4CAF50) : const Color(0xFFEF5350)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(status == 'lulus' ? 'Nyatakan Lulus' : 'Nyatakan Tidak Lulus',
                    style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF016178)))),
              ]),
              const SizedBox(height: 12),
              Text(
                status == 'lulus'
                    ? 'Apakah Anda yakin ingin menyatakan ${widget.name} LULUS? Beasiswa student akan dihapus dan student akan mendapat notifikasi.'
                    : 'Apakah Anda yakin ingin menyatakan ${widget.name} TIDAK LULUS? Student akan mendapat notifikasi.',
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
                      color: status == 'lulus' ? const Color(0xFF4CAF50) : const Color(0xFFEF5350),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(status == 'lulus' ? 'Ya, Lulus' : 'Ya, Tidak Lulus', style: const TextStyle(color: Colors.white, fontSize: 12,
                        fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );

    if (confirm != true) return;

    final ok = await _mentorService.setStudentGraduationStatus(
      studentId: widget.studentId,
      status: status,
    );

    if (!mounted) return;
    if (ok) {
      setState(() {
        // Update local state
        final profile = _progressData?['student_profile'] as Map<String, dynamic>?;
        if (profile != null) profile['graduation_status'] = status;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(status == 'lulus'
            ? '✅ Student dinyatakan Lulus!'
            : '❌ Student dinyatakan Tidak Lulus.'),
        backgroundColor: status == 'lulus' ? const Color(0xFF4CAF50) : const Color(0xFFEF5350),
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengubah status. Coba lagi.'), backgroundColor: Colors.red));
    }
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      return '${dt.day} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    final progressPct = _progressData != null
        ? (_progressData!['progress_percentage'] as int? ?? widget.progress)
        : widget.progress;

    final tasks = _progressData != null
        ? (_progressData!['tasks'] as List? ?? [])
            .map((e) => e as Map<String, dynamic>)
            .toList()
        : <Map<String, dynamic>>[];

    final completedTasks = tasks
        .where((t) => t['submission_status'] == 'graded' || t['submission_status'] == 'submitted')
        .length;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-0.00, 0.37),
          end: Alignment(1.00, 0.63),
          colors: [_navy, _teal],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            // ── Gradient header ──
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
              child: Container(color: Colors.white),
            ),

            // ── NEXTGEN logo ──
            Positioned(
              left: sx(20), top: sy(55),
              child: Image.asset(
                'assets/images/logoBaru.png',
                width: sx(84), height: sy(28.33),
                fit: BoxFit.contain,
              ),
            ),

            // ── Header icons ──
            Positioned(
              left: sx(325), top: sy(58),
              child: Icon(Icons.notifications_outlined, size: sx(24), color: Colors.white),
            ),

            Positioned(
              left: sx(357), top: sy(58),
              child: Icon(Icons.logout_outlined, size: sx(25), color: Colors.white),
            ),

            // ── Scrollable content ──
            Positioned(
              left: 0, right: 0,
              top: sy(99),
              bottom: sy(874 - 807),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: _teal))
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: sx(20)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: sy(12)),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Icon(Icons.arrow_back_ios, size: sx(20), color: _navy),
                            ),
                            SizedBox(height: sy(12)),

                            // Profile card
                            _buildProfileCard(
                              sx, sy, widget.name, widget.paket, progressPct,
                              _progressData?['student_profile']?['profile_picture']?.toString()
                            ),
                            SizedBox(height: sy(20)),

                            // ── Fase Checkpoint (from API) ──────────────
                            if (_checkpoints.isNotEmpty) ...[
                              Text(
                                'Fase Checkpoint',
                                style: TextStyle(
                                  color: Colors.black.withValues(alpha: 0.50),
                                  fontSize: sx(12),
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: sy(8)),
                              ..._checkpoints.asMap().entries.map((entry) {
                                final cp     = entry.value;
                                final hasSub = cp['has_submission'] as bool? ?? false;
                                final title  = cp['checkpoint_title']?.toString() ?? '';
                                return Padding(
                                  padding: EdgeInsets.only(bottom: sy(8)),
                                  child: GestureDetector(
                                    onTap: () => _showCheckpointModal(cp),
                                    child: _buildCheckpointRow(
                                      sx, sy,
                                      cp['order_index'] as int? ?? (entry.key + 1),
                                      title,
                                      hasSub ? 'File tersedia' : 'Belum ada bukti',
                                      hasSub,
                                    ),
                                  ),
                                );
                              }),
                              SizedBox(height: sy(12)),
                            ],

                            // ── Bukti Kelulusan (jika ada) ─────────────────
                            Builder(builder: (_) {
                              final profile = _progressData?['student_profile']
                                  as Map<String, dynamic>?;
                              final proofUrl = profile?['graduation_proof_url']?.toString();
                              final gradStatus = profile?['graduation_status']?.toString();

                              if (proofUrl == null || proofUrl.isEmpty) {
                                return const SizedBox.shrink();
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Bukti Kelulusan',
                                    style: TextStyle(color: Colors.black.withValues(alpha: 0.50),
                                        fontSize: sx(12), fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w500)),
                                  SizedBox(height: sy(8)),

                                  // Status badge
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(sx(12)),
                                    decoration: BoxDecoration(
                                      color: gradStatus == 'lulus'
                                          ? const Color(0xFFE8F5E9)
                                          : gradStatus == 'gagal'
                                              ? const Color(0xFFFFEBEE)
                                              : const Color(0xFFFFF8E1),
                                      border: Border.all(
                                        color: gradStatus == 'lulus'
                                            ? const Color(0xFF4CAF50)
                                            : gradStatus == 'gagal'
                                                ? const Color(0xFFEF5350)
                                                : const Color(0xFFFFC107),
                                        width: 1.5,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(children: [
                                      Icon(
                                        gradStatus == 'lulus'
                                            ? Icons.check_circle_rounded
                                            : gradStatus == 'gagal'
                                                ? Icons.cancel_rounded
                                                : Icons.hourglass_top_rounded,
                                        size: 18,
                                        color: gradStatus == 'lulus'
                                            ? const Color(0xFF4CAF50)
                                            : gradStatus == 'gagal'
                                                ? const Color(0xFFEF5350)
                                                : const Color(0xFFF59E0B),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        gradStatus == 'lulus'
                                            ? 'Status: Lulus'
                                            : gradStatus == 'gagal'
                                                ? 'Status: Tidak Lulus'
                                                : 'Menunggu Verifikasi',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontWeight: FontWeight.w600,
                                          fontSize: sx(11),
                                          color: gradStatus == 'lulus'
                                              ? const Color(0xFF2E7D32)
                                              : gradStatus == 'gagal'
                                                  ? const Color(0xFFC62828)
                                                  : const Color(0xFF92400E),
                                        ),
                                      ),
                                    ]),
                                  ),

                                  SizedBox(height: sy(8)),

                                  // View proof button
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: () => _downloadFile(proofUrl),
                                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                                      label: const Text('Lihat Bukti Kelulusan',
                                          style: TextStyle(fontFamily: 'Poppins',
                                              fontWeight: FontWeight.w600, fontSize: 12)),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: _teal,
                                        side: const BorderSide(color: _teal, width: 1.5),
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10)),
                                      ),
                                    ),
                                  ),

                                  SizedBox(height: sy(8)),

                                  // Set Graduation Status (only if pending)
                                  if (gradStatus == 'pending' || gradStatus == null) ...[
                                    Row(children: [
                                      Expanded(child: ElevatedButton.icon(
                                        onPressed: () => _setGraduationStatus('lulus'),
                                        icon: const Icon(Icons.check_circle_outline, size: 16),
                                        label: const Text('Nyatakan Lulus',
                                            style: TextStyle(fontFamily: 'Poppins',
                                                fontWeight: FontWeight.w600, fontSize: 12)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF4CAF50),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10)),
                                        ),
                                      )),
                                      SizedBox(width: sx(8)),
                                      Expanded(child: ElevatedButton.icon(
                                        onPressed: () => _setGraduationStatus('gagal'),
                                        icon: const Icon(Icons.cancel_outlined, size: 16),
                                        label: const Text('Tidak Lulus',
                                            style: TextStyle(fontFamily: 'Poppins',
                                                fontWeight: FontWeight.w600, fontSize: 12)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFFEF5350),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10)),
                                        ),
                                      )),
                                    ]),
                                    SizedBox(height: sy(12)),
                                  ],
                                ],
                              );
                            }),

                            // Progress bar
                            _buildProgressBar(sx, sy, completedTasks, tasks.length),
                            SizedBox(height: sy(40)),
                          ],
                        ),
                      ),
                    ),
            ),

            // ── Bottom navbar ──
            AppBottomNavBar(
              activeItem: NavItem.home,
              onItemTap: (item) {
                if (item == NavItem.home) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ─── Profile Card ──────────────────────────────────────
  Widget _buildProfileCard(
    double Function(double) sx,
    double Function(double) sy,
    String nameText,
    String paketText,
    int progressPct,
    String? profilePictureUrl,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(sx(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(12)),
        boxShadow: const [
          BoxShadow(color: Color(0x26000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: sx(52), height: sx(52),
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
          SizedBox(width: sx(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nameText,
                    style: TextStyle(color: _navy, fontSize: sx(13),
                        fontFamily: 'Poppins', fontWeight: FontWeight.w700),
                    overflow: TextOverflow.ellipsis),
                SizedBox(height: sy(2)),
                Text(paketText,
                    style: TextStyle(color: Colors.black.withValues(alpha: 0.40),
                        fontSize: sx(10), fontFamily: 'Poppins'),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          SizedBox(width: sx(8)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DonutChart(progress: progressPct / 100, size: sx(15), color: _teal),
              SizedBox(width: sx(4)),
              Text('$progressPct%',
                  style: TextStyle(color: Colors.black.withValues(alpha: 0.50),
                      fontSize: sx(16), fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Checkpoint Row ────────────────────────────────────
  Widget _buildCheckpointRow(
    double Function(double) sx,
    double Function(double) sy,
    int number,
    String title,
    String subtitle,
    bool isCompleted,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(8)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(8)),
        boxShadow: const [
          BoxShadow(color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          // Numbered circle
          Container(
            width: sx(22), height: sx(22),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [_navy, _teal]),
            ),
            child: Center(
              child: Text('$number',
                  style: TextStyle(color: Colors.white, fontSize: sx(10),
                      fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
            ),
          ),
          SizedBox(width: sx(9)),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(color: _teal, fontSize: sx(10),
                        fontFamily: 'Poppins', fontWeight: FontWeight.w600),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                if (subtitle.isNotEmpty)
                  Text(subtitle,
                      style: TextStyle(color: Colors.black.withValues(alpha: 0.40),
                          fontSize: sx(8), fontFamily: 'Poppins')),
              ],
            ),
          ),
          // Status icon
          if (isCompleted)
            Icon(Icons.check_circle, size: sx(18), color: _green)
          else
            Icon(Icons.radio_button_unchecked, size: sx(18), color: const Color(0xFFB0BEC5)),
          SizedBox(width: sx(4)),
          // Arrow hint for clickable rows
          Icon(Icons.chevron_right, size: sx(16), color: Colors.grey[400]),
        ],
      ),
    );
  }

  // ─── Progress Bar ───────────────────────────────────────
  Widget _buildProgressBar(
    double Function(double) sx,
    double Function(double) sy,
    int completed,
    int total,
  ) {
    final safeTotal  = total > 0 ? total : 1;
    final fraction   = (completed / safeTotal).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Progress Penugasan',
                style: TextStyle(color: Colors.black.withValues(alpha: 0.50),
                    fontSize: sx(8), fontFamily: 'Poppins')),
            Text('$completed/$total',
                style: TextStyle(color: Colors.black.withValues(alpha: 0.50),
                    fontSize: sx(8), fontFamily: 'Poppins')),
          ],
        ),
        SizedBox(height: sy(4)),
        SizedBox(
          width: double.infinity, height: sy(9),
          child: Stack(
            children: [
              Container(decoration: BoxDecoration(
                color: _navy, borderRadius: BorderRadius.circular(sx(8)))),
              FractionallySizedBox(
                widthFactor: fraction,
                child: Container(decoration: BoxDecoration(
                  color: _gold,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(sx(8)),
                    bottomLeft: Radius.circular(sx(8)),
                  ),
                )),
              ),
            ],
          ),
        ),
        SizedBox(height: sy(6)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: sx(10), height: sx(10),
                decoration: BoxDecoration(color: _gold, borderRadius: BorderRadius.circular(sx(3)))),
            SizedBox(width: sx(5)),
            Text('Selesai', style: TextStyle(color: Colors.black.withValues(alpha: 0.50),
                fontSize: sx(8), fontFamily: 'Poppins')),
            SizedBox(width: sx(15)),
            Container(width: sx(10), height: sx(10),
                decoration: BoxDecoration(color: _navy, borderRadius: BorderRadius.circular(sx(3)))),
            SizedBox(width: sx(5)),
            Text('Belum selesai', style: TextStyle(color: Colors.black.withValues(alpha: 0.50),
                fontSize: sx(8), fontFamily: 'Poppins')),
          ],
        ),
      ],
    );
  }
}

// ─── Donut Chart ──────────────────────────────────────────
class _DonutChart extends StatelessWidget {
  final double progress;
  final double size;
  final Color color;

  const _DonutChart({required this.progress, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size, height: size,
      child: CustomPaint(painter: _DonutPainter(progress: progress, color: color)),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final double progress;
  final Color color;
  const _DonutPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final strokeW = size.width * 0.22;
    final center  = Offset(size.width / 2, size.height / 2);
    final radius  = (size.width - strokeW) / 2;
    canvas.drawCircle(center, radius,
        Paint()..color = const Color(0xFFE8E8E8)..style = PaintingStyle.stroke..strokeWidth = strokeW);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, 2 * math.pi * progress, false,
      Paint()..color = color..style = PaintingStyle.stroke
          ..strokeWidth = strokeW..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.progress != progress || old.color != color;
}
