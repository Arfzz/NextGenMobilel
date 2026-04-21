import 'package:flutter/material.dart';

class WelcomeBackground extends StatelessWidget {
  final Widget child;

  const WelcomeBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background image utama
        Image.asset(
          'assets/images/backgroundBaru.png',
          fit: BoxFit.cover,
        ),
        // Content
        child,
      ],
    );
  }
}
