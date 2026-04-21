import 'package:flutter/material.dart';
import '../home/home_screen.dart';

/// Figma canvas: 402 x 874
/// Halaman Daftar — revised design: dark navy colors, gradient button.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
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
              // LAYER 1 — Background image (full screen)
              // ═══════════════════════════════════════════
              Positioned.fill(
                child: Image.asset(
                  'assets/images/backgroundBaru.png',
                  fit: BoxFit.cover,
                ),
              ),

              // ═══════════════════════════════════════════
              // LAYER 2 — White bottom area
              // ═══════════════════════════════════════════
              Positioned(
                left: 0,
                bottom: 0,
                child: Image.asset(
                  'assets/images/bg_bawah_register.png',
                  width: sx(402),
                  height: sy(723.5),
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

              // ── "Daftar" heading (Figma: center, top:271) ──
              Positioned(
                left: 0,
                right: 0,
                top: sy(271),
                child: Text(
                  'Daftar',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF016178),
                    fontSize: sx(24),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // ── Subtitle (Figma: center, top:305) ──
              Positioned(
                left: 0,
                right: 0,
                top: sy(305),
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

              // ── Username field (Figma: left:20, top:347) ──
              Positioned(
                left: sx(20),
                right: sx(20),
                top: sy(347),
                child: _RegisterField(
                  controller: _usernameCtrl,
                  hint: 'Masukkan Username',
                  prefixIcon: Icons.person_outline,
                  scale: screenW / 402,
                ),
              ),

              // ── Email field (Figma: left:20, top:406) ──
              Positioned(
                left: sx(20),
                right: sx(20),
                top: sy(406),
                child: _RegisterField(
                  controller: _emailCtrl,
                  hint: 'Masukkan Email',
                  prefixIcon: Icons.email_outlined,
                  scale: screenW / 402,
                ),
              ),

              // ── Password field (Figma: left:20, top:465) ──
              Positioned(
                left: sx(20),
                right: sx(20),
                top: sy(465),
                child: _RegisterField(
                  controller: _passwordCtrl,
                  hint: 'Masukkan Password',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePass,
                  scale: screenW / 402,
                  suffixIcon: GestureDetector(
                    onTap: () => setState(() => _obscurePass = !_obscurePass),
                    child: Icon(
                      _obscurePass
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: const Color(0xFF132440),
                      size: sx(18),
                    ),
                  ),
                ),
              ),

              // ── Konfirmasi Password (Figma: left:20, top:524) ──
              Positioned(
                left: sx(20),
                right: sx(20),
                top: sy(524),
                child: _RegisterField(
                  controller: _confirmCtrl,
                  hint: 'Konfirmasi Password',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscureConfirm,
                  scale: screenW / 402,
                  suffixIcon: GestureDetector(
                    onTap: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                    child: Icon(
                      _obscureConfirm
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: const Color(0xFF132440),
                      size: sx(18),
                    ),
                  ),
                ),
              ),

              // ── Tombol Daftar — gradient (Figma: left:21, top:591) ──
              Positioned(
                left: sx(21),
                right: sx(19),
                top: sy(591),
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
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
                      'Daftar',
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

              // ── Divider "Atau daftar dengan" (Figma: top:664) ──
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
                        'Atau daftar dengan',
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
// Reusable Input Field — dark navy border style
// ═══════════════════════════════════════════════════
class _RegisterField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final bool obscureText;
  final Widget? suffixIcon;
  final double scale;

  const _RegisterField({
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
