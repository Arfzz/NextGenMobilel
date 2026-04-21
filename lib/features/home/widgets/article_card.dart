import 'package:flutter/material.dart';

/// Article card for the "Artikel Terkini" horizontal scroll.
/// Uses a placeholder gradient since actual images are external.
class ArticleCard extends StatelessWidget {
  final String title;
  final List<Color> gradientColors;

  const ArticleCard({
    super.key,
    required this.title,
    this.gradientColors = const [Color(0xFF132440), Color(0xFF016178)],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 245,
      height: 138,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF132440).withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Placeholder pattern
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.article_outlined,
              size: 100,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          // Title overlay
          Positioned(
            left: 16,
            bottom: 16,
            right: 16,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
