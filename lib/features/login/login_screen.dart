import 'package:flutter/material.dart';
import '../home/home_screen.dart';
import '../mentor_dashboard/mentor_dashboard_screen.dart';

/// Figma canvas: 402 x 874
/// Login screen — revised design: gradient background, new colors.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final screenW = mq.size.width;
    final screenH = mq.size.height;

    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        child: SizedBox(
          width: screenW,
          height: screenH,
          child: Stack(
            children: [
              // ═══════════════════════════════════════════
              // LAYER 1 — Gradient background (full screen)
              // ═══════════════════════════════════════════
              Positioned.fill(
                child: Image.asset(
                  'assets/images/backgroundBaru.png',
                  fit: BoxFit.cover,
                ),
              ),

              // ═══════════════════════════════════════════
              // LAYER 2 — White bottom area (bg_bawah_login.png)
              // ═══════════════════════════════════════════
              Positioned(
                left: 0,
                bottom: 0,
                child: Image.asset(
                  'assets/images/bg_bawah_login.png',
                  width: sx(402),
                  height: sy(655),
                  fit: BoxFit.fill,
                ),
              ),

              // ═══════════════════════════════════════════
              // LAYER 3 — Content
              // ═══════════════════════════════════════════

              // ── Back arrow (Figma: left:20, top:84) ──
              Positioned(
                left: sx(20),
                top: sy(84),
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: sx(28),
                  ),
                ),
              ),

              // ── Logo (Figma: centered, top:76, 164×55) ──
              Positioned(
                left: 0,
                right: 0,
                top: sy(76),
                child: Center(
                  child: Image.asset(
                    'assets/images/logoBaru.png',
                    width: sx(164),
                    height: sy(55),
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              // ── "Masuk" heading (Figma: centered, top:350) ──
              Positioned(
                left: 0,
                right: 0,
                top: sy(350),
                child: Text(
                  'Masuk',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF016178),
                    fontSize: sx(24),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // ── Subtitle (Figma: centered, top:384) ──
              Positioned(
                left: 0,
                right: 0,
                top: sy(384),
                child: Text(
                  'Lorem ipsumdolor sit amet',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF016178),
                    fontSize: sx(12),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),

              // ── Username field (Figma: left:20, top:437) ──
              Positioned(
                left: sx(20),
                right: sx(20),
                top: sy(437),
                child: _LoginField(
                  controller: _usernameController,
                  hint: 'Username/Email',
                  prefixIcon: Icons.person_outline,
                  scale: screenW / 402,
                ),
              ),

              // ── Password field (Figma: left:20, top:496) ──
              Positioned(
                left: sx(20),
                right: sx(20),
                top: sy(496),
                child: _LoginField(
                  controller: _passwordController,
                  hint: 'Password',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  scale: screenW / 402,
                  suffixIcon: GestureDetector(
                    onTap: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    child: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: const Color(0xFF132440),
                      size: sx(18),
                    ),
                  ),
                ),
              ),

              // ── "Lupa Password?" (Figma: right-aligned, top:555) ──
              Positioned(
                right: sx(20),
                top: sy(555),
                child: Text(
                  'Lupa Password?',
                  style: TextStyle(
                    color: const Color(0xFF016178),
                    fontSize: sx(12),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),

              // ── Tombol Masuk — gradient (Figma: left:20, top:597) ──
              Positioned(
                left: sx(20),
                right: sx(20),
                top: sy(597),
                child: GestureDetector(
                  onTap: () {
                    final username =
                        _usernameController.text.trim().toLowerCase();
                    final destination =
                        username == 'admin'
                            ? const MentorDashboardScreen()
                            : const HomeScreen();
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => destination),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: sy(12)),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment(0.03, -0.06),
                        end: Alignment(0.95, 1.41),
                        colors: [Color(0xFF132440), Color(0xFF016178)],
                      ),
                      borderRadius: BorderRadius.circular(sx(16)),
                    ),
                    child: Text(
                      'Masuk',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: sx(16),
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              // ── Divider "Atau masuk dengan" (Figma: top:664) ──
              Positioned(
                left: sx(20),
                right: sx(20),
                top: sy(664),
                child: Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: const Color(0xFF016178),
                        thickness: 1,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: sx(10)),
                      child: Text(
                        'Atau masuk dengan',
                        style: TextStyle(
                          color: const Color(0xFF016178),
                          fontSize: sx(12),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: const Color(0xFF016178),
                        thickness: 1,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Tombol Google (Figma: left:20, top:698) ──
              Positioned(
                left: sx(20),
                right: sx(20),
                top: sy(698),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: sy(12)),
                      side: const BorderSide(
                          color: Color(0xFF132440), width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(sx(16)),
                      ),
                    ),
                    icon: _GoogleIcon(size: sx(16)),
                    label: Text(
                      'Google',
                      style: TextStyle(
                        color: const Color(0xFF132440),
                        fontSize: sx(12),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// Reusable Input Field — dark border style
// ═══════════════════════════════════════════════════
class _LoginField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final bool obscureText;
  final Widget? suffixIcon;
  final double scale;

  const _LoginField({
    required this.controller,
    required this.hint,
    required this.prefixIcon,
    this.obscureText = false,
    this.suffixIcon,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: TextStyle(
        color: const Color(0xFF132440),
        fontSize: 12 * scale,
        fontFamily: 'Poppins',
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: const Color(0x66016178), // 40% opacity
          fontSize: 12 * scale,
          fontFamily: 'Poppins',
        ),
        prefixIcon: Icon(
          prefixIcon,
          color: const Color(0xFF132440),
          size: 18 * scale,
        ),
        suffixIcon: suffixIcon,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16 * scale,
          vertical: 12 * scale,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16 * scale),
          borderSide:
              const BorderSide(color: Color(0xFF132440), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16 * scale),
          borderSide:
              const BorderSide(color: Color(0xFF016178), width: 1.5),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// Google "G" Icon (Custom Painter)
// ═══════════════════════════════════════════════════
class _GoogleIcon extends StatelessWidget {
  final double size;
  const _GoogleIcon({this.size = 16});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GooglePainter()),
    );
  }
}

class _GooglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    const blue = Color(0xFF4285F4);
    const red = Color(0xFFEA4335);
    const yellow = Color(0xFFFBBC05);
    const green = Color(0xFF34A853);

    canvas.drawArc(rect, -1.57, 1.57, true, Paint()..color = blue);
    canvas.drawArc(rect, 0, 1.57, true, Paint()..color = red);
    canvas.drawArc(rect, 1.57, 1.57, true, Paint()..color = yellow);
    canvas.drawArc(rect, 3.14, 1.57, true, Paint()..color = green);

    canvas.drawCircle(center, radius * 0.5, Paint()..color = Colors.white);

    canvas.drawLine(
      Offset(center.dx, center.dy),
      Offset(size.width * 0.92, center.dy),
      Paint()
        ..color = blue
        ..strokeWidth = radius * 0.35
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_GooglePainter _) => false;
}
