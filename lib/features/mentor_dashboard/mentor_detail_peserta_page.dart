import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../core/services/mentor_service.dart';
import '../../core/constants/api_constants.dart';

/// Detail Peserta (Mentor) Page.
/// Mentor can send ulasan (review) without marking done, or tap "Tandai Selesai".
class MentorDetailPesertaPage extends StatefulWidget {
  final String studentName;
  final String university;
  final String submissionId;
  final String? fileUrl;
  final String? existingFeedback;
  final int? existingScore;
  final bool isCompleted;

  const MentorDetailPesertaPage({
    super.key,
    required this.studentName,
    required this.university,
    this.submissionId = '',
    this.fileUrl,
    this.existingFeedback,
    this.existingScore,
    this.isCompleted = false,
  });

  @override
  State<MentorDetailPesertaPage> createState() => _MentorDetailPesertaPageState();
}

class _MentorDetailPesertaPageState extends State<MentorDetailPesertaPage> {
  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);

  late final TextEditingController _ulasanController;
  final _mentorService = MentorService();
  bool _isSendingReview = false;
  bool _isMarkingDone  = false;
  late bool _isCompleted;

  @override
  void initState() {
    super.initState();
    _ulasanController = TextEditingController(text: widget.existingFeedback ?? '');
    _isCompleted = widget.isCompleted;
  }

  @override
  void dispose() {
    _ulasanController.dispose();
    super.dispose();
  }

  Future<void> _openFile() async {
    final url = widget.fileUrl;
    if (url == null || url.isEmpty) return;
    final path     = ApiConstants.extractStoragePath(url);
    final serveUrl = ApiConstants.fileServeUrl(path);
    debugPrint('Opening submission file: $serveUrl');
    final uri = Uri.parse(serveUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _sendReview() async {
    if (widget.submissionId.isEmpty) return;
    final feedback = _ulasanController.text.trim();
    if (feedback.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan ulasan terlebih dahulu')));
      return;
    }
    setState(() => _isSendingReview = true);
    final ok = await _mentorService.reviewSubmission(widget.submissionId, feedback);
    if (!mounted) return;
    setState(() => _isSendingReview = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Ulasan berhasil dikirim!' : 'Gagal mengirim ulasan'),
      backgroundColor: ok ? const Color(0xFF4CAF50) : Colors.red,
    ));
    if (ok) Navigator.pop(context);
  }

  Future<void> _markComplete() async {
    if (widget.submissionId.isEmpty) return;
    final confirmed = await showDialog<bool>(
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
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFE0F2FE)),
                  child: const Icon(Icons.check_circle_outline, size: 18, color: Color(0xFF01A0C7)),
                ),
                const SizedBox(width: 12),
                const Expanded(child: Text('Tandai Selesai',
                    style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF016178)))),
              ]),
              const SizedBox(height: 12),
              const Text(
                'Tugas ini akan ditandai selesai.\nStudent tidak dapat mengirim ulang setelah ini.',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Colors.black87),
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
                      color: const Color(0xFF016178),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text('Selesai', style: TextStyle(color: Colors.white, fontSize: 12,
                        fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true) return;
    setState(() => _isMarkingDone = true);
    final ok = await _mentorService.completeSubmission(widget.submissionId);
    if (!mounted) return;
    setState(() { _isMarkingDone = false; if (ok) _isCompleted = true; });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Tugas ditandai selesai!' : 'Gagal menandai selesai'),
      backgroundColor: ok ? const Color(0xFF4CAF50) : Colors.red,
    ));
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      body: Stack(children: [
        // ── Gradient header ──
        Positioned(
          left: 0, right: 0, top: 0, height: sy(99),
          child: Container(
            decoration: const BoxDecoration(gradient: LinearGradient(
              begin: Alignment(-0.00, 0.37), end: Alignment(1.00, 0.63),
              colors: [_navy, _teal],
            )),
            child: Image.asset('assets/images/backgroundBaru.png',
                fit: BoxFit.cover, alignment: Alignment.topCenter),
          ),
        ),
        Positioned(left: 0, right: 0, top: sy(99), bottom: 0,
            child: Container(color: const Color(0xFFFDFDFD))),
        Positioned(left: sx(20), top: sy(55),
            child: Image.asset('assets/images/logoBaru.png', width: sx(84), height: sy(28.33), fit: BoxFit.contain)),
        Positioned(left: sx(325), top: sy(58), child: Icon(Icons.notifications_outlined, size: sx(24), color: Colors.white)),
        Positioned(left: sx(357), top: sy(58), child: Icon(Icons.logout_outlined, size: sx(25), color: Colors.white)),

        // ── Back ──
        Positioned(
          left: sx(13), top: sy(111),
          child: Row(children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Icon(Icons.arrow_back_ios_new, size: sx(20), color: _navy),
            ),
            SizedBox(width: sx(4)),
            Text('Kelas', style: TextStyle(color: _navy, fontSize: sx(16),
                fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
          ]),
        ),

        // ── Scrollable content ──
        Positioned(
          left: sx(20), right: sx(20),
          top: sy(148), bottom: sy(874 - 807),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Student card
              _buildStudentInfoCard(sx, sy),
              SizedBox(height: sy(18)),

              // Completed indicator
              if (_isCompleted) ...[
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(8)),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(sx(8)),
                    border: Border.all(color: const Color(0xFF86EFAC)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.check_circle_outline, color: Color(0xFF16A34A), size: 16),
                    const SizedBox(width: 8),
                    Text('Sudah selesai — student tidak dapat mengirim ulang',
                        style: TextStyle(color: const Color(0xFF16A34A), fontSize: sx(10),
                            fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
                  ]),
                ),
                SizedBox(height: sy(12)),
              ],

              // File card
              Text('File diunggah', style: TextStyle(color: const Color(0xFF94A3B8),
                  fontSize: sx(11), fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
              SizedBox(height: sy(8)),
              _buildFileCard(sx, sy),
              SizedBox(height: sy(18)),

              // Ulasan
              Text('Ulasan untuk Student', style: TextStyle(color: const Color(0xFF94A3B8),
                  fontSize: sx(11), fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
              SizedBox(height: sy(8)),
              _buildUlasanField(sx, sy),
              SizedBox(height: sy(14)),

              // ── Buttons row ──
              Row(children: [
                // Send review button
                Expanded(
                  child: GestureDetector(
                    onTap: _isSendingReview ? null : _sendReview,
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: sy(10)),
                      decoration: BoxDecoration(
                        color: _isSendingReview ? _teal.withValues(alpha: 0.4) : _teal,
                        borderRadius: BorderRadius.circular(sx(10)),
                      ),
                      child: Center(child: _isSendingReview
                          ? SizedBox(width: sx(16), height: sx(16),
                              child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text('Kirim Ulasan', style: TextStyle(color: Colors.white, fontSize: sx(12),
                              fontFamily: 'Poppins', fontWeight: FontWeight.w600))),
                    ),
                  ),
                ),

                // "Tandai Selesai" toggle — only if not already done
                if (!_isCompleted) ...[
                  SizedBox(width: sx(10)),
                  GestureDetector(
                    onTap: _isMarkingDone ? null : _markComplete,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: sx(14), vertical: sy(10)),
                      decoration: BoxDecoration(
                        color: _isMarkingDone
                            ? const Color(0xFF16A34A).withValues(alpha: 0.4)
                            : const Color(0xFF16A34A),
                        borderRadius: BorderRadius.circular(sx(10)),
                      ),
                      child: _isMarkingDone
                          ? SizedBox(width: sx(16), height: sx(16),
                              child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.check_circle_outline, color: Colors.white, size: sx(16)),
                              SizedBox(width: sx(4)),
                              Text('Selesai', style: TextStyle(color: Colors.white, fontSize: sx(12),
                                  fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                            ]),
                    ),
                  ),
                ],
              ]),

              SizedBox(height: sy(80)),
            ]),
          ),
        ),

        // Navbar
        AppBottomNavBar(
          activeItem: NavItem.assignment,
          onItemTap: (item) { if (item != NavItem.assignment) Navigator.pop(context); },
        ),
      ]),
    );
  }

  Widget _buildStudentInfoCard(double Function(double) sx, double Function(double) sy) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(12)),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(sx(10)),
        boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Row(children: [
        Container(
          width: sx(40), height: sx(40),
          decoration: const BoxDecoration(shape: BoxShape.circle,
              image: DecorationImage(image: AssetImage('assets/images/avatar_profile.png'), fit: BoxFit.cover)),
        ),
        SizedBox(width: sx(10)),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.studentName, style: TextStyle(color: _navy, fontSize: sx(12),
              fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
          Text(widget.university, style: TextStyle(color: const Color(0xFF94A3B8),
              fontSize: sx(9), fontFamily: 'Poppins')),
        ]),
      ]),
    );
  }

  Widget _buildFileCard(double Function(double) sx, double Function(double) sy) {
    final hasFile = widget.fileUrl != null && widget.fileUrl!.isNotEmpty;
    return GestureDetector(
      onTap: hasFile ? _openFile : null,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(sx(8)),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(children: [
          Container(
            width: sx(28), height: sx(28),
            decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(sx(6))),
            child: Center(child: Icon(Icons.description_outlined, size: sx(16), color: const Color(0xFF0284C7))),
          ),
          SizedBox(width: sx(8)),
          Expanded(child: Text(
            hasFile ? widget.fileUrl!.split('/').last : 'Belum ada file',
            style: TextStyle(color: hasFile ? _teal : const Color(0xFF94A3B8),
                fontSize: sx(10), fontFamily: 'Poppins', fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          )),
          SizedBox(width: sx(8)),
          Icon(hasFile ? Icons.download_outlined : Icons.info_outline,
              size: sx(20), color: const Color(0xFF94A3B8)),
        ]),
      ),
    );
  }

  Widget _buildUlasanField(double Function(double) sx, double Function(double) sy) {
    return Container(
      width: double.infinity,
      height: sy(120),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(sx(8)),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        controller: _ulasanController,
        maxLines: null, expands: true,
        textAlignVertical: TextAlignVertical.top,
        style: TextStyle(color: _navy, fontSize: sx(10), fontFamily: 'Poppins'),
        decoration: InputDecoration(
          hintText: 'Masukkan ulasan / feedback untuk student...',
          hintStyle: TextStyle(color: Colors.black.withValues(alpha: 0.25),
              fontSize: sx(10), fontFamily: 'Poppins'),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
        ),
      ),
    );
  }
}
