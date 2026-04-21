import 'package:flutter/material.dart';
import 'welcome_background.dart';
import 'welcome_bottom_sheet.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: WelcomeBackground(
        child: SafeArea(
          child: _WelcomeContent(),
        ),
      ),
    );
  }
}

class _WelcomeContent extends StatelessWidget {
  const _WelcomeContent();

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return Stack(
      children: [
        // Ilustrasi karakter (mengisi dari top ke ~65% layar)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: screenH * 0.65,
          child: Image.asset(
            'assets/images/nalarin_illustration.png',
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
          ),
        ),

        // Logo Nalarin — sama seperti login/register (Figma: left:122, top:76)
        Positioned(
          left: sx(122),
          top: sy(76),
          child: Image.asset(
            'assets/images/logoBaru.png',
            width: sx(157),
            height: sy(47),
            fit: BoxFit.contain,
          ),
        ),

        // White bottom sheet
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: WelcomeBottomSheet(),
        ),
      ],
    );
  }
}
