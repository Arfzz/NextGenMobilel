import 'package:flutter/material.dart';

class NalarinLogo extends StatelessWidget {
  const NalarinLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Image.asset(
      'assets/images/startlogo.png',
      width: screenWidth * 0.68, // ~274px pada layar 402px (sesuai Figma)
      fit: BoxFit.contain,
    );
  }
}
