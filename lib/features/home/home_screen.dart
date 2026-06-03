import 'package:flutter/material.dart';
import 'home_page.dart';
import '../chat/student_chat_list_page.dart';
import '../kalender/kalender_page.dart';
import '../profile/profile_page.dart';
import '../penugasan/dashboard_penugasan_page.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../core/services/student_service.dart';

/// Main scaffold with bottom navigation bar and center FAB.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  NavItem _activeItem = NavItem.home;
  final _studentService = StudentService();

  static const _navToIndex = {
    NavItem.home:       0,
    NavItem.assignment: 1,
    NavItem.calendar:   2,
    NavItem.profile:    3,
  };

  final List<Widget> _pages = const [
    HomePage(),
    DashboardPenugasanPage(),
    KalenderPage(),
    ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    // Check graduation popup after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkGraduationPopup());
  }

  Future<void> _checkGraduationPopup() async {
    final data = await _studentService.getGraduationNotificationStatus();
    if (!mounted) return;
    final needsPopup = data?['needs_popup'] as bool? ?? false;
    if (!needsPopup) return;

    final status = data?['graduation_status']?.toString();
    final beasiswa = data?['graduated_beasiswa']?.toString() ?? '';

    await _showGraduationPopup(status, beasiswa);
    await _studentService.markGraduationNotified();
  }

  Future<void> _showGraduationPopup(String? status, String beasiswa) async {
    final isLulus = status == 'lulus';
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon / Emoji
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: isLulus
                        ? [const Color(0xFF4CAF50), const Color(0xFF81C784)]
                        : [const Color(0xFFEF5350), const Color(0xFFEF9A9A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Icon(
                  isLulus ? Icons.emoji_events_rounded : Icons.sentiment_dissatisfied_rounded,
                  size: 44,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                isLulus ? '🎉 Selamat, Kamu Lulus!' : '😔 Mohon Maaf',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                  color: Color(0xFF132440),
                ),
              ),
              const SizedBox(height: 12),

              // Body text
              Text(
                isLulus
                    ? beasiswa.isNotEmpty
                        ? 'Kamu telah berhasil menyelesaikan dan LULUS dari program beasiswa $beasiswa. Selamat atas pencapaian luar biasa ini! 🌟'
                        : 'Kamu telah berhasil menyelesaikan program beasiswa. Selamat atas pencapaian luar biasa ini! 🌟'
                    : 'Kamu belum dinyatakan lulus pada program beasiswa${beasiswa.isNotEmpty ? " $beasiswa" : ""}. Jangan menyerah! Tetap semangat dan terus belajar. 💪',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              // Close button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isLulus ? const Color(0xFF4CAF50) : const Color(0xFF016178),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    isLulus ? 'Terima Kasih! 🎊' : 'Oke, Mengerti',
                    style: const TextStyle(
                        fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleNavTap(NavItem item) {
    if (item == NavItem.chat) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const StudentChatListPage()),
      );
      return;
    }
    setState(() => _activeItem = item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          IndexedStack(
            index: _navToIndex[_activeItem] ?? 0,
            children: _pages,
          ),
          AppBottomNavBar(
            activeItem: _activeItem,
            onItemTap: _handleNavTap,
          ),
        ],
      ),
    );
  }
}
