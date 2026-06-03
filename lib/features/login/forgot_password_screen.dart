import 'package:flutter/material.dart';
import '../../core/services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  
  // States: 0 = input email, 1 = input OTP & new password
  int _step = 0;
  
  final _authService = AuthService();

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSendOtp() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _errorMessage = 'Email tidak boleh kosong.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    final result = await _authService.forgotPassword(email);

    if (!mounted) return;

    if (result.success) {
      setState(() {
        _isLoading = false;
        _step = 1;
        _successMessage = result.error ?? 'Kode OTP telah dikirim ke email Anda.';
      });
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = result.error ?? 'Gagal mengirim OTP.';
      });
    }
  }

  Future<void> _handleResetPassword() async {
    final email = _emailController.text.trim();
    final otp = _otpController.text.trim();
    final password = _passwordController.text;

    if (otp.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = 'Kode OTP dan Password Baru tidak boleh kosong.');
      return;
    }

    if (password.length < 6) {
      setState(() => _errorMessage = 'Password minimal 6 karakter.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    final result = await _authService.resetPassword(email, otp, password);

    if (!mounted) return;

    if (result.success) {
      setState(() {
        _isLoading = false;
        _successMessage = result.error ?? 'Password berhasil diubah. Silakan login.';
        _step = 2; // Finished
      });
      // Delay then pop back to login
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) Navigator.pop(context);
      });
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = result.error ?? 'Gagal mereset password.';
      });
    }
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
              Positioned.fill(
                child: Image.asset(
                  'assets/images/backgroundBaru.png',
                  fit: BoxFit.cover,
                ),
              ),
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

              // Back arrow
              Positioned(
                left: sx(20),
                top: sy(84),
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Icon(Icons.arrow_back, color: Colors.white, size: sx(28)),
                ),
              ),

              // Heading
              Positioned(
                left: 0, right: 0, top: sy(350),
                child: Text(
                  _step == 0 ? 'Lupa Password' : 'Reset Password',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF016178),
                    fontSize: sx(24),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // Subtitle
              Positioned(
                left: 0, right: 0, top: sy(384),
                child: Text(
                  _step == 0 
                      ? 'Masukkan email untuk menerima kode OTP'
                      : 'Masukkan kode OTP dan password baru',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF016178),
                    fontSize: sx(12),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),

              // Messages
              if (_errorMessage != null)
                Positioned(
                  left: sx(20), right: sx(20), top: sy(420),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(8)),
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

              if (_successMessage != null)
                Positioned(
                  left: sx(20), right: sx(20), top: sy(420),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(8)),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(sx(8)),
                      border: Border.all(color: const Color(0xFF4CAF50)),
                    ),
                    child: Text(
                      _successMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFF2E7D32),
                        fontSize: sx(11),
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ),

              // Form fields
              if (_step == 0)
                Positioned(
                  left: sx(20), right: sx(20),
                  top: (_errorMessage != null || _successMessage != null) ? sy(470) : sy(447),
                  child: _buildField(
                    controller: _emailController,
                    hint: 'Email',
                    icon: Icons.email_outlined,
                    scale: screenW / 402,
                    keyboardType: TextInputType.emailAddress,
                  ),
                )
              else if (_step == 1) ...[
                Positioned(
                  left: sx(20), right: sx(20),
                  top: (_errorMessage != null || _successMessage != null) ? sy(470) : sy(447),
                  child: _buildField(
                    controller: _otpController,
                    hint: 'Kode OTP (6 digit)',
                    icon: Icons.password_outlined,
                    scale: screenW / 402,
                    keyboardType: TextInputType.number,
                  ),
                ),
                Positioned(
                  left: sx(20), right: sx(20),
                  top: (_errorMessage != null || _successMessage != null) ? sy(530) : sy(507),
                  child: _buildField(
                    controller: _passwordController,
                    hint: 'Password Baru',
                    icon: Icons.lock_outline,
                    scale: screenW / 402,
                    obscureText: true,
                  ),
                ),
              ],

              // Main button
              if (_step < 2)
                Positioned(
                  left: sx(20), right: sx(20),
                  top: (_errorMessage != null || _successMessage != null) 
                        ? (_step == 0 ? sy(530) : sy(590)) 
                        : (_step == 0 ? sy(507) : sy(567)),
                  child: GestureDetector(
                    onTap: _isLoading ? null : (_step == 0 ? _handleSendOtp : _handleResetPassword),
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
                                child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              ),
                            )
                          : Text(
                              _step == 0 ? 'Kirim OTP' : 'Reset Password',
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

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required double scale,
    bool obscureText = false,
    TextInputType? keyboardType,
  }) {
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
        prefixIcon: Icon(icon, color: const Color(0xFF132440), size: 18 * scale),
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
