import 'package:flutter/material.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/auth_service.dart';
import '../login/login_screen.dart';

/// Mentor Notifikasi page — Figma node 320:1165.
class MentorNotifikasiScreen extends StatefulWidget {
  const MentorNotifikasiScreen({super.key});

  @override
  State<MentorNotifikasiScreen> createState() => _MentorNotifikasiScreenState();
}

class _MentorNotifikasiScreenState extends State<MentorNotifikasiScreen>
    with SingleTickerProviderStateMixin {
  final _service = NotificationService();
  List<NotificationModel> _all = [];
  List<NotificationModel> _filtered = [];
  bool _isLoading = true;
  late TabController _tab;

  static const _tabs = ['Semua', 'Chat', 'Tugas', 'Checkpoint', 'Kelulusan', 'Testimoni'];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: _tabs.length, vsync: this);
    _tab.addListener(_applyFilter);
    _load();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final data = await _service.getNotifications();
    if (!mounted) return;
    setState(() {
      _all = data;
      _isLoading = false;
      _applyFilter();
    });
  }

  void _applyFilter() {
    final idx = _tab.index;
    setState(() {
      _filtered = switch (idx) {
        1 => _all.where((n) => n.type == 'new_chat').toList(),
        2 => _all.where((n) => ['task_submitted', 'new_mentoring'].contains(n.type)).toList(),
        3 => _all.where((n) => n.type == 'checkpoint_in').toList(),
        4 => _all.where((n) => n.type == 'graduation_in').toList(),
        5 => _all.where((n) => n.type == 'new_testimonial').toList(),
        _ => _all,
      };
    });
  }

  Future<void> _markAllRead() async {
    await _service.markAllRead();
    await _load();
  }

  int get _unreadCount => _all.where((n) => !n.isRead).length;

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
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
                  colors: [Color(0xFF132440), Color(0xFF016178)],
                ),
              ),
              child: Image.asset('assets/images/backgroundBaru.png',
                  fit: BoxFit.cover, alignment: Alignment.topCenter),
            ),
          ),

          // ── White rounded top ──
          Positioned(
            left: 0, right: 0, top: sy(92), bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF4F7FB),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(sx(24)),
                  topRight: Radius.circular(sx(24)),
                ),
              ),
            ),
          ),

          // ── Logo ──
          Positioned(
            left: sx(20), top: sy(55),
            child: Image.asset('assets/images/logoBaru.png',
                width: sx(84), height: sy(28.33), fit: BoxFit.contain),
          ),

          // ── Icons top right ──
          Positioned(
            left: sx(325), top: sy(58),
            child: const Icon(Icons.notifications_outlined, size: 24, color: Colors.white),
          ),
          Positioned(
            left: sx(325), top: sy(58),
            child: const Icon(Icons.settings_outlined, size: 24, color: Colors.white),
          ),
          Positioned(
            left: sx(357), top: sy(58),
            child: GestureDetector(
              onTap: () async {
                final confirmed = await _showLogoutDialog(context);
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
              child: const Icon(Icons.logout_outlined, size: 25, color: Colors.white),
            ),
          ),

          // ── Header row ──
          Positioned(
            left: sx(13), right: sx(13), top: sy(103),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.arrow_back_ios_new,
                        size: sx(20), color: const Color(0xFF132440)),
                  ),
                  SizedBox(width: sx(8)),
                  Text('Notifikasi',
                      style: TextStyle(
                        color: const Color(0xFF132440),
                        fontSize: sx(16),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      )),
                  if (_unreadCount > 0) ...[
                    SizedBox(width: sx(6)),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: sx(6), vertical: sy(1)),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF5350),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('$_unreadCount',
                          style: TextStyle(color: Colors.white,
                              fontSize: sx(9), fontFamily: 'Poppins',
                              fontWeight: FontWeight.w700)),
                    ),
                  ],
                ]),
                GestureDetector(
                  onTap: _markAllRead,
                  child: Text('Tandai semua dibaca',
                      style: TextStyle(
                        color: const Color(0xFF016178),
                        fontSize: sx(9),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                      )),
                ),
              ],
            ),
          ),

          // ── Tab bar ──
          Positioned(
            left: 0, right: 0, top: sy(133),
            child: Container(
              color: const Color(0xFFF4F7FB),
              child: TabBar(
                controller: _tab,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: const Color(0xFF016178),
                unselectedLabelColor: Colors.black38,
                indicatorColor: const Color(0xFF016178),
                indicatorWeight: 2,
                labelStyle: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: sx(11),
                    fontWeight: FontWeight.w600),
                unselectedLabelStyle: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: sx(11),
                    fontWeight: FontWeight.w400),
                tabs: _tabs.map((t) => Tab(text: t)).toList(),
              ),
            ),
          ),

          // ── Notification list ──
          Positioned(
            left: sx(16), right: sx(16),
            top: sy(180), bottom: 0,
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF016178)))
                : _filtered.isEmpty
                    ? _emptyState(sx)
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.only(bottom: sy(40), top: sy(4)),
                        itemCount: _filtered.length,
                        separatorBuilder: (_, __) => SizedBox(height: sy(8)),
                        itemBuilder: (context, i) {
                          final n = _filtered[i];
                          return GestureDetector(
                            onTap: () async {
                              if (!n.isRead) {
                                await _service.markRead(n.id);
                                await _load();
                              }
                            },
                            child: _buildCard(sx, sy, n),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(double Function(double) sx) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.notifications_none_rounded, size: sx(48), color: Colors.black12),
        SizedBox(height: sx(12)),
        Text('Tidak ada notifikasi',
            style: TextStyle(
              color: const Color(0xFF94A3B8),
              fontSize: sx(13),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
            )),
      ],
    ),
  );

  Widget _buildCard(double Function(double) sx, double Function(double) sy,
      NotificationModel n) {
    final style = n.typeStyle;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: n.isRead ? Colors.white : const Color(0xFFF0FCFF),
        borderRadius: BorderRadius.circular(sx(12)),
        border: n.isRead
            ? Border.all(color: Colors.black.withValues(alpha: 0.06))
            : Border.all(color: style.color.withValues(alpha: 0.35), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: n.isRead ? 0.04 : 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(10)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon circle
            Container(
              width: sx(38), height: sx(38),
              decoration: BoxDecoration(
                color: style.color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(style.icon, size: sx(19), color: style.color),
            ),
            SizedBox(width: sx(10)),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(n.title,
                            style: TextStyle(
                              color: const Color(0xFF132440),
                              fontSize: sx(11),
                              fontFamily: 'Poppins',
                              fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                      ),
                      if (!n.isRead)
                        Container(
                          width: sx(7), height: sx(7),
                          margin: EdgeInsets.only(left: sx(6), top: sy(2)),
                          decoration: BoxDecoration(
                            color: style.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  if (n.body.isNotEmpty) ...[
                    SizedBox(height: sy(3)),
                    Text(n.body,
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: sx(10),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                          height: 1.4,
                        ),
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis),
                  ],
                  SizedBox(height: sy(4)),
                  Text(n.formattedTime,
                      style: TextStyle(
                        color: Colors.black26,
                        fontSize: sx(8.5),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _showLogoutDialog(BuildContext ctx) => showDialog<bool>(
    context: ctx,
    builder: (c) => Dialog(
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
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                      fontSize: 14, color: Color(0xFF132440)))),
            ]),
            const SizedBox(height: 12),
            const Text('Apakah kamu yakin ingin keluar dari akun?',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Colors.black87)),
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              GestureDetector(
                onTap: () => Navigator.pop(c, false),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFF132440)),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text('Batal',
                      style: TextStyle(color: Color(0xFF132440), fontSize: 12,
                          fontFamily: 'Poppins', fontWeight: FontWeight.w500)),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => Navigator.pop(c, true),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF5350),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text('Keluar',
                      style: TextStyle(color: Colors.white, fontSize: 12,
                          fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                ),
              ),
            ]),
          ],
        ),
      ),
    ),
  );
}
