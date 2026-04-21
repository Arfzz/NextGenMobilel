import 'package:flutter/material.dart';
import '../login/login_screen.dart';
import '../register/register_screen.dart';

class WelcomeBottomSheet extends StatelessWidget {
  const WelcomeBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return Stack(
      children: [
        // Background bawah dari PNG asset (Figma: w:402 h:363)
        Positioned.fill(
          child: Image.asset(
            'assets/images/bg_bawah.png',
            width: sx(402),
            height: sy(363),
            fit: BoxFit.fill,
          ),
        ),

        // Konten di atas background
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 52, 20, 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Hello!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF016178),
                  fontSize: 32,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Grab Your Scholarship !',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF016178),
                  fontSize: 20,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),

              // Tombol Masuk
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFF016178),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Masuk',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Tombol Daftar
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RegisterScreen(),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: const Color(0xFF016178),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(
                        color: Color(0xFF016178),
                        width: 1,
                      ),
                    ),
                  ),
                  child: const Text(
                    'Daftar',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

