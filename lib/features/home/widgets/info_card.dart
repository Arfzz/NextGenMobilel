import 'package:flutter/material.dart';

/// Reusable info card for Penugasan, Mentoring, and Paket items.
/// Matches Figma: 173×51 (or custom width), white bg, rounded 8, shadow.
class InfoCard extends StatelessWidget {
  final String title;
  final String date;
  final IconData icon;
  final Color iconBgColor;
  final Color iconFgColor;
  final double width;

  const InfoCard({
    super.key,
    required this.title,
    required this.date,
    required this.icon,
    this.iconBgColor = const Color(0xFFF0FCFF),
    this.iconFgColor = const Color(0xFF016178),
    this.width = 173,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 51,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon circle
          Container(
            width: 27,
            height: 27,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconBgColor,
            ),
            child: Icon(icon, size: 14, color: iconFgColor),
          ),
          const SizedBox(width: 8),
          // Title + Date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF016178),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 8,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    color: Colors.black.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
