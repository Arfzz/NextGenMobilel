import 'package:flutter/material.dart';
import '../home/home_screen.dart';
import '../mentor_dashboard/mentor_dashboard_screen.dart';
import '../../core/services/auth_service.dart';
import 'forgot_password_screen.dart';

/// Figma canvas: 402 x 874
/// Login screen — revised design: gradient background, new colors.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading       = false;
  String? _errorMessage;

  final _authService = AuthService();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email    = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = 'Email dan password tidak boleh kosong.');
      return;
    }

    setState(() {
      _isLoading    = true;
      _errorMessage = null;
    });

    final result = await _authService.login(email, password);

    if (!mounted) return;

    if (result.success && result.user != null) {
      final role = result.user!.role;
      final destination = (role == 'mentor' || role == 'admin')
          ? const MentorDashboardScreen()
          : const HomeScreen();

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => destination),
      );
    } else {
      setState(() {
        _isLoading    = false;
        _errorMessage = result.error ?? 'Login gagal.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq      = MediaQuery.of(context);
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
              // ═══ LAYER 1 — Gradient background ════
              Positioned.fill(
                child: Image.asset(
                  'assets/images/backgroundBaru.png',
                  fit: BoxFit.cover,
                ),
              ),

              // ═══ LAYER 2 — White bottom area ══════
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

              // ═══ LAYER 3 — Content ════════════════

              // ── Back arrow
              if (Navigator.of(context).canPop())
                Positioned(
                  left: sx(20),
                  top: sy(84),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(Icons.arrow_back, color: Colors.white, size: sx(28)),
                  ),
                ),

              // ── Logo
              Positioned(
                left: 0, right: 0, top: sy(76),
                child: Center(
                  child: Image.asset(
                    'assets/images/logoBaru.png',
                    width: sx(164), height: sy(55),
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              // ── "Masuk" heading
              Positioned(
                left: 0, right: 0, top: sy(350),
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

              // ── Subtitle
              Positioned(
                left: 0, right: 0, top: sy(384),
                child: Text(
                  'Masuk untuk melanjutkan perjalananmu',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF016178),
                    fontSize: sx(12),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),

              // ── Error message
              if (_errorMessage != null)
                Positioned(
                  left: sx(20), right: sx(20), top: sy(420),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: sx(12), vertical: sy(8)),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEB),
                      borderRadius: BorderRadius.circular(sx(8)),
                      border: Border.all(color: const Color(0xFFEF4444)),
                    ),
                    child: Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFFDC2626),
                        fontSize: sx(11),
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ),

              // ── Email field
              Positioned(
                left: sx(20), right: sx(20),
                top: _errorMessage != null ? sy(460) : sy(437),
                child: _LoginField(
                  controller: _emailController,
                  hint: 'Email',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  scale: screenW / 402,
                ),
              ),

              // ── Password field
              Positioned(
                left: sx(20), right: sx(20),
                top: _errorMessage != null ? sy(519) : sy(496),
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

              // ── "Lupa Password?"
              Positioned(
                right: sx(20), top: _errorMessage != null ? sy(578) : sy(555),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()));
                  },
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
              ),

              // ── Tombol Masuk
              Positioned(
                left: sx(20), right: sx(20), top: _errorMessage != null ? sy(620) : sy(597),
                child: GestureDetector(
                  onTap: _isLoading ? null : _handleLogin,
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
                    child: _isLoading
                        ? Center(
                            child: SizedBox(
                              width: sx(20), height: sx(20),
                              child: const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                          )
                        : Text(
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

            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// Reusable Input Field
// ═══════════════════════════════════════════════════
class _LoginField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final bool obscureText;
  final Widget? suffixIcon;
  final double scale;
  final TextInputType? keyboardType;

  const _LoginField({
    required this.controller,
    required this.hint,
    required this.prefixIcon,
    this.obscureText = false,
    this.suffixIcon,
    this.scale = 1.0,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: TextStyle(
        color: const Color(0xFF132440),
        fontSize: 12 * scale,
        fontFamily: 'Poppins',
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: const Color(0x66016178),
          fontSize: 12 * scale,
          fontFamily: 'Poppins',
        ),
        prefixIcon: Icon(prefixIcon, color: const Color(0xFF132440), size: 18 * scale),
        suffixIcon: suffixIcon,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16 * scale, vertical: 12 * scale),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16 * scale),
          borderSide: const BorderSide(color: Color(0xFF132440), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16 * scale),
          borderSide: const BorderSide(color: Color(0xFF016178), width: 1.5),
        ),
      ),
    );
  }
}
