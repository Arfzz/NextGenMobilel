import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../paket/paket_detail_screen.dart';
import '../paket/detail_paket_page.dart';
import '../mentor/mentor_chat_screen.dart';
import '../notifikasi/notifikasi_screen.dart';
import '../../core/services/student_service.dart';
import '../../core/models/home_models.dart';
import '../../core/models/package_model.dart';
import '../../core/constants/api_constants.dart';
import '../../core/storage/token_storage.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/notification_service.dart';
import '../login/login_screen.dart';

/// Home tab content — matches Figma node 166:794 (402×874 canvas).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _studentService = StudentService();
  final _notifService   = NotificationService();
  HomeDashboardModel? _data;
  List<ArticleModel> _articles = [];
  List<PackageModel> _packages = [];
  List<HomeMentorModel> _mentors = [];
  bool _isLoading = true;
  int _unreadNotif = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final futures = await Future.wait([
      _studentService.getHomeDashboard(),
      _studentService.getArticles(),
      _studentService.getPackages(),
      _studentService.getMentors(),
      _notifService.getNotifications(),
    ]);
    if (!mounted) return;
    setState(() {
      _data     = futures[0] as HomeDashboardModel?;
      _articles = futures[1] as List<ArticleModel>;
      _packages = futures[2] as List<PackageModel>;
      _mentors  = futures[3] as List<HomeMentorModel>;
      final notifs = futures[4] as List<NotificationModel>;
      _unreadNotif = notifs.where((n) => !n.isRead).length;
      _isLoading = false;
    });
  }

  Future<void> _handleLogout() async {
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
    if (confirmed != true || !mounted) return;
    await AuthService().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return RefreshIndicator(
      onRefresh: _load,
      color: const Color(0xFF016178),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: screenH,
          child: Stack(
            children: [
          // ── BACKGROUND — gradient header ──
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: sy(230),
            child: Image.asset(
              'assets/images/backgroundBaru.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),

          // ── BACKGROUND — white content area ──
          Positioned(
            left: 0,
            right: 0,
            top: sy(149),
            bottom: 0,
            child: Image.asset(
              'assets/images/kotakmainPage.png',
              fit: BoxFit.fill,
            ),
          ),

          // ── NEXTGEN logo (left:20, top:55) ──
          Positioned(
            left: sx(20),
            top: sy(55),
            child: Image.asset(
              'assets/images/logoBaru.png',
              width: sx(84),
              height: sy(28.33),
              fit: BoxFit.contain,
            ),
          ),

          // ── Action icons (top right, y:58) ──
          Positioned(
            left: sx(325),
            top: sy(58),
            child: GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const NotifikasiScreen()))
                  .then((_) => _load()),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(Icons.notifications_outlined, size: sx(24), color: Colors.white),
                  if (_unreadNotif > 0)
                    Positioned(
                      right: -2, top: -2,
                      child: Container(
                        width: sx(8), height: sx(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFFEF5350),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          Positioned(
            left: sx(357),
            top: sy(58),
            child: GestureDetector(
              onTap: _handleLogout,
              child: Icon(Icons.logout,
                  size: sx(25), color: Colors.white),
            ),
          ),

          // ── PROFILE CARD ──
          Positioned(
            left: sx(21),
            top: sy(96),
            child: _buildProfileCard(sx, sy),
          ),

          // ── PENUGASAN & MENTORING TERDEKAT ──
          Positioned(
            left: sx(20),
            top: sy(236),
            child: _buildNearbySection(sx, sy),
          ),

          // ── ARTIKEL TERKINI label ──
          Positioned(
            left: sx(20),
            top: sy(333),
            child: Text(
              'Artikel Terkini',
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.50),
                fontSize: sx(12),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          // ── Article cards (horizontal scroll with actual images) ──
          Positioned(
            left: 0,
            right: 0,
            top: sy(359),
            height: sy(138),
            child: _isLoading 
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF016178)))
                : _articles.isNotEmpty
                    ? ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: sx(20)),
                        itemCount: _articles.length,
                        separatorBuilder: (_, __) => SizedBox(width: sx(12)),
                        itemBuilder: (context, i) {
                          final art = _articles[i];
                          return GestureDetector(
                            onTap: () async {
                              if (art.url != null && art.url!.isNotEmpty) {
                                final uri = Uri.tryParse(art.url!);
                                if (uri != null) {
                                  try {
                                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                                  } catch (e) {
                                    debugPrint('Could not launch ${art.url}: $e');
                                    // Optionally show a snackbar here
                                  }
                                }
                              }
                            },
                            child: _buildArticleImageCard(sx, sy, art),
                          );
                        },
                      )
                    : Padding(
                        padding: EdgeInsets.symmetric(horizontal: sx(20)),
                        child: Text('Belum ada artikel', style: TextStyle(color: Colors.black.withValues(alpha: 0.50), fontSize: sx(12), fontFamily: 'Poppins')),
                      ),
          ),

          // ── PAKET label ──
          Positioned(
            left: sx(20),
            top: sy(521),
            child: GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PaketDetailScreen())),
              child: Text(
                'Paket',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(12),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // ── "Lihat Selengkapnya →" ──
          Positioned(
            left: sx(290),
            top: sy(525),
            child: GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PaketDetailScreen())),
              child: Row(
                children: [
                  Text(
                    'Lihat Selengkapnya',
                    style: TextStyle(
                      color: Colors.black.withValues(alpha: 0.50),
                      fontSize: sx(8),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: sx(2)),
                  Icon(Icons.arrow_forward_ios,
                      size: sx(8),
                      color: Colors.black.withValues(alpha: 0.50)),
                ],
              ),
            ),
          ),

          // ── Paket cards (horizontal scroll) ──
          Positioned(
            left: 0,
            right: 0,
            top: sy(547),
            height: sy(51),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF016178)))
                : _packages.isNotEmpty
                    ? ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: sx(20)),
                        itemCount: _packages.length,
                        separatorBuilder: (_, __) => SizedBox(width: sx(8)),
                        itemBuilder: (context, i) {
                          final pkg = _packages[i];
                          
                          return GestureDetector(
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => DetailPaketPage(
                                  packageId: pkg.id,
                                  title: pkg.title,
                                  deadline: pkg.deadlineFormatted,
                                  price: pkg.priceFormatted,
                                  features: pkg.features,
                                ))),
                            child: _buildPaketCard(sx, sy, pkg.title, pkg.deadlineFormatted),
                          );
                        },
                      )
                    : Padding(
                        padding: EdgeInsets.symmetric(horizontal: sx(20)),
                        child: Text('Belum ada paket', style: TextStyle(color: Colors.black.withValues(alpha: 0.50), fontSize: sx(12), fontFamily: 'Poppins')),
                      ),
          ),

          // ── MENTOR NEXTGEN label ──
          Positioned(
            left: sx(20),
            top: sy(622),
            child: GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const MentorChatScreen())),
              child: Text(
                'Mentor NextGen',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(12),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // ── Mentor cards (horizontal scroll) ──
          Positioned(
            left: 0,
            right: 0,
            top: sy(648),
            height: sy(131),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF016178)))
                : _mentors.isNotEmpty
                    ? ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: sx(20)),
                        itemCount: _mentors.length,
                        separatorBuilder: (_, __) => SizedBox(width: sx(12)),
                        itemBuilder: (context, i) {
                          final m = _mentors[i];
                          return GestureDetector(
                            onTap: () => _showMentorDetail(m),
                            child: _buildMentorCard(sx, sy,
                                m.name,
                                m.university ?? 'Mentor',
                                m.ratingScore.round(),
                                m.profilePicture,
                            )
                          );
                        },
                      )
                    : ListView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: sx(20)),
                        children: [
                          GestureDetector(
                            onTap: () {},
                            child: _buildMentorCard(sx, sy, 'Bambang', 'Universitas Indonesia', 5, null),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    ),
    ),
    );
  }

  // ─── Profile Card (362×124) ──────────────────────────
  Widget _buildProfileCard(
      double Function(double) sx, double Function(double) sy) {
    if (_isLoading) {
      return Container(
        width: sx(362), height: sy(124),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(sx(16)),
        ),
        child: const Center(child: CircularProgressIndicator(color: Color(0xFF016178))),
      );
    }
    
    final progressPct = _data?.globalProgress ?? 0;
    
    // API v2 includes user object in /student/home response
    final name = _data?.user?.name ?? 'Pengguna';
    final awardeeList = _data?.user?.awardee ?? [];
    final awardeeText = awardeeList.isNotEmpty ? awardeeList.join(', ') : (_data?.user?.university ?? '');
    final String? profilePicUrl = _data?.user?.profilePicture;
    final String fullProfilePicUrl = profilePicUrl ?? '';
    
    final taskCompleted = _data?.taskCompleted ?? 0;
    final taskTotal = _data?.taskTotal ?? 0;
    final taskProgress = taskTotal > 0 ? (taskCompleted / taskTotal).clamp(0.0, 1.0) : 0.0;
    final fasePercentage = _data?.fasePercentage ?? 0;
    final daysLeft = _data?.daysLeft ?? 0;

    return SizedBox(
      width: sx(362),
      height: sy(124),
      child: Stack(
        children: [
          // Card background
          Container(
            width: sx(362),
            height: sy(124),
            decoration: ShapeDecoration(
              gradient: const LinearGradient(
                begin: Alignment(0.50, -0.00),
                end: Alignment(0.50, 1.00),
                colors: [Colors.white, Color(0xFFF0FCFF)],
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(sx(16)),
              ),
              shadows: const [
                BoxShadow(
                  color: Color(0x26000000),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
          // Profile avatar with actual image
          Positioned(
            left: sx(16),
            top: sy(16),
            child: Container(
              width: sx(48),
              height: sx(48),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: fullProfilePicUrl.isNotEmpty
                  ? Image.network(
                      fullProfilePicUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Image.asset('assets/images/avatar_profile.png', fit: BoxFit.cover),
                    )
                  : Image.asset(
                      'assets/images/avatar_profile.png',
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          // Name
          Positioned(
            left: sx(72),
            top: sy(23),
            child: Text(
              name,
              style: TextStyle(
                color: Colors.black,
                fontSize: sx(12),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // Awardee / University
          Positioned(
            left: sx(72),
            top: sy(41),
            child: SizedBox(
              width: sx(160),
              child: Text(
                awardeeText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(10),
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),
          // Progress column
          Positioned(
            left: sx(242),
            top: sy(16),
            child: SizedBox(
              width: sx(52),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    Text('Progress',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.black.withValues(alpha: 0.50),
                            fontSize: sx(8),
                            fontFamily: 'Poppins')),
                    Text('$fasePercentage%',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: sx(16),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500)),
                    Text('fase dilewati',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.black.withValues(alpha: 0.50),
                            fontSize: sx(8),
                            fontFamily: 'Poppins')),
                  ],
                ),
              ),
            ),
          ),
          // Ditutup column
          Positioned(
            left: sx(306),
            top: sy(16),
            child: SizedBox(
              width: sx(40),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    Text('Ditutup',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.black.withValues(alpha: 0.50),
                            fontSize: sx(8),
                            fontFamily: 'Poppins')),
                    Text('${daysLeft.abs()}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: sx(16),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500)),
                    Text('hari lagi',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.black.withValues(alpha: 0.50),
                            fontSize: sx(8),
                            fontFamily: 'Poppins')),
                  ],
                ),
              ),
            ),
          ),
          // Progress Penugasan label
          Positioned(
            left: sx(16),
            top: sy(73),
            child: Text('Progress Penugasan',
                style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.50),
                    fontSize: sx(8),
                    fontFamily: 'Poppins')),
          ),
          // taskCompleted/taskTotal
          Positioned(
            left: sx(203),
            top: sy(73),
            child: Text('$taskCompleted/$taskTotal',
                style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.50),
                    fontSize: sx(8),
                    fontFamily: 'Poppins')),
          ),
          // Progress bar bg
          Positioned(
            left: sx(16),
            top: sy(89),
            child: Container(
              width: sx(205),
              height: sy(9),
              decoration: ShapeDecoration(
                color: const Color(0xFF132440),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(sx(8))),
              ),
            ),
          ),
          // Progress bar fill
          Positioned(
            left: sx(16),
            top: sy(89),
            child: Container(
              width: sx(205) * taskProgress,
              height: sy(9),
                decoration: ShapeDecoration(
                  color: const Color(0xFFF2BC45),
                  shape: RoundedRectangleBorder(
                    borderRadius: taskProgress >= 1.0 
                      ? BorderRadius.circular(sx(8))
                      : BorderRadius.only(
                          topLeft: Radius.circular(sx(8)),
                          bottomLeft: Radius.circular(sx(8)),
                        ),
                  ),
                ),
              ),
          ),
          // Legend
          Positioned(
            left: sx(16),
            top: sy(104),
            child: Row(
              children: [
                Container(
                  width: sx(6), height: sx(6),
                  decoration: ShapeDecoration(
                    color: const Color(0xFFF2BC45),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(1)),
                  ),
                ),
                SizedBox(width: sx(3)),
                Text('Selesai',
                    style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.50),
                        fontSize: sx(6), fontFamily: 'Poppins')),
                SizedBox(width: sx(8)),
                Container(
                  width: sx(6), height: sx(6),
                  decoration: ShapeDecoration(
                    color: const Color(0xFF132440),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(1)),
                  ),
                ),
                SizedBox(width: sx(3)),
                Text('Belum selesai',
                    style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.50),
                        fontSize: sx(6), fontFamily: 'Poppins')),
              ],
            ),
          ),
          // Beasiswa dibuka
          Positioned(
            left: sx(262),
            top: sy(71),
            child: SizedBox(
              width: sx(68),
              child: Column(
                children: [
                  Text('Beasiswa dibuka',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.black.withValues(alpha: 0.50),
                          fontSize: sx(8), fontFamily: 'Poppins')),
                  Text(_isLoading ? '-' : _packages.length.toString(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: sx(16),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Nearby Section ──────────────────────────────────
  Widget _buildNearbySection(
      double Function(double) sx, double Function(double) sy) {
    if (_isLoading) return const SizedBox();

    final activities = _data?.upcomingActivities ?? [];
    if (activities.isEmpty) {
       return SizedBox(
         width: sx(362),
         height: sy(51),
         child: Center(
           child: Text('Tidak ada aktivitas terdekat',
               style: TextStyle(color: Colors.black.withValues(alpha: 0.50), fontSize: sx(12), fontFamily: 'Poppins')),
         ),
       );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: activities.map((act) {
          final isTask = act.type == 'task';
          return Padding(
            padding: EdgeInsets.only(right: sx(15)),
            child: _buildNearbyCard(
              sx, sy, 
              isTask ? 'Penugasan Terdekat' : 'Mentoring Terdekat', 
              act.title,
              act.formattedDate, 
              isTask ? Icons.description_outlined : Icons.groups_outlined,
              isTask ? const Color(0xFFF0FCFF) : const Color(0xFFFFF8E6), 
              isTask ? const Color(0xFF016178) : const Color(0xFFF2BC45), 
              sx(173)
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNearbyCard(
      double Function(double) sx, double Function(double) sy,
      String label, String title, String date, IconData icon,
      Color iconBg, Color iconFg, double width) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: sx(10), fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500)),
          SizedBox(height: sy(7)),
          Container(
            width: sx(173),
            height: sy(51),
            padding: EdgeInsets.symmetric(horizontal: sx(10)),
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(sx(8))),
              shadows: const [
                BoxShadow(color: Color(0x26000000),
                    blurRadius: 4, offset: Offset(0, 2)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: sx(27), height: sx(27),
                  decoration: ShapeDecoration(
                      color: iconBg, shape: const OvalBorder()),
                  child: Icon(icon, size: sx(14), color: iconFg),
                ),
                SizedBox(width: sx(8)),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              color: const Color(0xFF016178),
                              fontSize: sx(10), fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis),
                      SizedBox(height: sx(2)),
                      Text(date,
                          style: TextStyle(
                              color: Colors.black.withValues(alpha: 0.25),
                              fontSize: sx(8), fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Article Image Card (245×138) ─────────────────────
  Widget _buildArticleImageCard(double Function(double) sx,
      double Function(double) sy, ArticleModel article) {
    
    String imagePath = article.imageUrl.isNotEmpty ? article.imageUrl : 'assets/images/artikel1.png';
    Widget imageWidget;
    if (imagePath.startsWith('http')) {
      imageWidget = Image.network(imagePath, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/images/artikel1.png', fit: BoxFit.cover));
    } else if (imagePath.startsWith('/storage')) {
      final hostUrl = ApiConstants.baseUrl.replaceAll('/api/v1', '');
      imageWidget = Image.network('$hostUrl$imagePath', fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/images/artikel1.png', fit: BoxFit.cover));
    } else {
      imageWidget = Image.asset(imagePath, fit: BoxFit.cover);
    }

    return Container(
      width: sx(245),
      height: sy(138),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(sx(8)),
        boxShadow: const [
          BoxShadow(color: Color(0x3F000000),
              blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          imageWidget,
          // Gradient overlay for text readability
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: sy(60),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withValues(alpha: 0.8), Colors.transparent],
                ),
              ),
            ),
          ),
          // Title text
          Positioned(
            left: sx(12),
            right: sx(12),
            bottom: sy(12),
            child: Text(
              article.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: sx(12),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Paket Card (160×51) ───────────────────────────
  Widget _buildPaketCard(double Function(double) sx,
      double Function(double) sy, String title, String date) {
    return Container(
      width: sx(160),
      height: sy(51),
      padding: EdgeInsets.symmetric(horizontal: sx(10)),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(sx(8))),
        shadows: const [
          BoxShadow(color: Color(0x26000000),
              blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: sx(27), height: sx(27),
            decoration: const ShapeDecoration(
                color: Color(0xFFF0FCFF), shape: OvalBorder()),
            child: Icon(Icons.school_outlined,
                size: sx(14), color: const Color(0xFF016178)),
          ),
          SizedBox(width: sx(8)),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: const Color(0xFF016178),
                        fontSize: sx(10), fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis),
                SizedBox(height: sx(2)),
                Text(date,
                    style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.25),
                        fontSize: sx(8), fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Mentor Card (131×131) ─────────────────────────
  Widget _buildMentorCard(double Function(double) sx,
      double Function(double) sy, String name, String university, int stars, String? profilePicUrl) {
    
    final String fullProfilePicUrl = profilePicUrl != null && !profilePicUrl.startsWith('http')
        ? '${ApiConstants.baseUrl.replaceAll('/api/v1', '')}/storage/$profilePicUrl'
        : profilePicUrl ?? '';
        
    return Container(
      width: sx(131),
      height: sy(131),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(sx(8))),
        shadows: const [
          BoxShadow(color: Color(0x3F000000),
              blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Avatar with actual image
          Container(
            width: sx(54), height: sx(54),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            child: fullProfilePicUrl.isNotEmpty
                ? Image.network(
                    fullProfilePicUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Image.asset('assets/images/avatar_profile.png', fit: BoxFit.cover),
                  )
                : Image.asset(
                    'assets/images/avatar_profile.png',
                    fit: BoxFit.cover,
                  ),
          ),
          SizedBox(height: sy(6)),
          Text(name,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.black,
                  fontSize: sx(10), fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500)),
          SizedBox(height: sy(2)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: sx(4)),
            child: Text(university,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.50),
                    fontSize: sx(8), fontFamily: 'Poppins')),
          ),
          SizedBox(height: sy(3)),
          // Star rating
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (i) => Icon(
                i < stars ? Icons.star : Icons.star_border,
                size: sx(9),
                color: const Color(0xFFF2BC45),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Mentor Detail Modal ───────────────────────────────
  void _showMentorDetail(HomeMentorModel mentor) {
    showDialog(
      context: context,
      builder: (_) {
        final String profilePicUrl = mentor.profilePicture != null && !mentor.profilePicture!.startsWith('http')
            ? '${ApiConstants.baseUrl.replaceAll('/api/v1', '')}/storage/${mentor.profilePicture}'
            : mentor.profilePicture ?? '';

        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 80, height: 80,
                      decoration: const ShapeDecoration(color: Color(0xFFEFAD05), shape: OvalBorder()),
                    ),
                    Container(
                      width: 74, height: 74,
                      decoration: const BoxDecoration(shape: BoxShape.circle),
                      clipBehavior: Clip.antiAlias,
                      child: profilePicUrl.isNotEmpty
                          ? Image.network(
                              profilePicUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Image.asset('assets/images/avatar_profile.png', fit: BoxFit.cover),
                            )
                          : Image.asset('assets/images/avatar_profile.png', fit: BoxFit.cover),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  mentor.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Color(0xFF132440), fontSize: 18, fontFamily: 'Poppins', fontWeight: FontWeight.w700),
                ),
                Text(
                  mentor.university ?? '-',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.black.withValues(alpha: 0.50), fontSize: 12, fontFamily: 'Poppins'),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                _buildMentorDetailRow('Awardee', mentor.awardee.isNotEmpty ? mentor.awardee.join(', ') : '-'),
                const SizedBox(height: 8),
                _buildMentorDetailRow('Beasiswa Diampu', mentor.beasiswaDiampu.isNotEmpty ? mentor.beasiswaDiampu.join(', ') : '-'),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF016178),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Tutup', style: TextStyle(fontFamily: 'Poppins', color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMentorDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.black.withValues(alpha: 0.50),
            fontSize: 10,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 12,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
} 
